import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/settings/settings_controller.dart';
import '../../../data/models/message_model.dart';
import '../../../data/models/personality_model.dart';
import '../../../data/providers.dart';

/// State untuk satu sesi chat
class ChatState {
  final List<MessageModel> messages;
  final PersonalityModel? personality;
  final bool isLoadingMessages;
  final bool isSending;
  final String? error;

  const ChatState({
    this.messages = const [],
    this.personality,
    this.isLoadingMessages = false,
    this.isSending = false,
    this.error,
  });

  ChatState copyWith({
    List<MessageModel>? messages,
    PersonalityModel? personality,
    bool? isLoadingMessages,
    bool? isSending,
    String? error,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      personality: personality ?? this.personality,
      isLoadingMessages: isLoadingMessages ?? this.isLoadingMessages,
      isSending: isSending ?? this.isSending,
      error: error,
    );
  }
}

/// Notifier untuk chat screen — satu instance per sessionId
class ChatNotifier extends StateNotifier<ChatState> {
  final Ref _ref;
  final String sessionId;
  final String personalityId;

  ChatNotifier(this._ref, this.sessionId, this.personalityId)
      : super(const ChatState(isLoadingMessages: true)) {
    _init();
  }

  Future<void> _init() async {
    await Future.wait([
      _loadPersonality(),
      loadMessages(),
    ]);
  }

  Future<void> _loadPersonality() async {
    try {
      final repo = _ref.read(chatRepositoryProvider);
      final personality = await repo.getPersonality(personalityId);
      state = state.copyWith(personality: personality);
    } catch (_) {}
  }

  Future<void> loadMessages() async {
    state = state.copyWith(isLoadingMessages: true, error: null);
    try {
      final repo = _ref.read(chatRepositoryProvider);
      final messages = await repo.getMessages(sessionId);
      state = state.copyWith(messages: messages, isLoadingMessages: false);
    } catch (e) {
      state = state.copyWith(
        isLoadingMessages: false,
        error: e.toString(),
      );
    }
  }

  Future<void> sendMessage(String content) async {
    if (content.trim().isEmpty || state.isSending) return;

    state = state.copyWith(isSending: true, error: null);

    try {
      final repo = _ref.read(chatRepositoryProvider);

      // 1. Simpan pesan user ke DB & update streak
      final userMsg = await repo.sendMessage(
        sessionId: sessionId,
        content: content.trim(),
      );

      // Tambahkan ke list langsung agar terasa responsif
      state = state.copyWith(
        messages: [...state.messages, userMsg],
      );

      // 2. Siapkan history untuk konteks AI (max 10 pesan terakhir)
      final history = state.messages
          .take(state.messages.length - 1) // exclude pesan baru
          .take(10)
          .map((m) => {'role': m.role.name, 'content': m.content})
          .toList();

      if (state.personality == null) {
        await _loadPersonality();
      }

      // 3. Panggil Edge Function /chat
      final settings = _ref.read(settingsProvider);
      final aiResponse = await repo.sendToAI(
        message: content.trim(),
        personalityId: personalityId,
        systemPrompt: state.personality?.systemPrompt ?? '',
        history: history,
        customApiKey: settings.customApiKey,
        customEndpoint: settings.customEndpoint,
      );

      // 4. Parse balasan AI
      final replyText = aiResponse['reply'] as String? ?? '';
      Map<String, dynamic>? correctionData;

      // Edge function mengembalikan corrections sebagai list, ambil yang pertama
      final corrections = aiResponse['corrections'];
      if (corrections is List && corrections.isNotEmpty) {
        correctionData = Map<String, dynamic>.from(corrections.first as Map);
      }

      // 5. Simpan balasan AI ke DB
      final assistantMsg = await repo.saveAssistantMessage(
        sessionId: sessionId,
        content: replyText,
        correction: correctionData,
      );

      state = state.copyWith(
        messages: [...state.messages, assistantMsg],
        isSending: false,
      );
    } catch (e) {
      state = state.copyWith(
        isSending: false,
        error: e.toString(),
      );
    }
  }
}

/// Family provider — satu notifier per (sessionId, personalityId)
final chatProvider = StateNotifierProvider.family<ChatNotifier, ChatState,
    ({String sessionId, String personalityId})>(
  (ref, params) => ChatNotifier(ref, params.sessionId, params.personalityId),
);
