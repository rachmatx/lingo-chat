import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/chat_session_model.dart';
import '../../../data/models/personality_model.dart';
import '../../../data/providers.dart';

/// State untuk home screen
class HomeState {
  final List<ChatSessionModel> sessions;
  final List<PersonalityModel> personalities;
  final bool isLoadingSessions;
  final bool isLoadingPersonalities;
  final String? error;

  const HomeState({
    this.sessions = const [],
    this.personalities = const [],
    this.isLoadingSessions = false,
    this.isLoadingPersonalities = false,
    this.error,
  });

  HomeState copyWith({
    List<ChatSessionModel>? sessions,
    List<PersonalityModel>? personalities,
    bool? isLoadingSessions,
    bool? isLoadingPersonalities,
    String? error,
  }) {
    return HomeState(
      sessions: sessions ?? this.sessions,
      personalities: personalities ?? this.personalities,
      isLoadingSessions: isLoadingSessions ?? this.isLoadingSessions,
      isLoadingPersonalities:
          isLoadingPersonalities ?? this.isLoadingPersonalities,
      error: error,
    );
  }
}

/// Notifier untuk home screen
class HomeNotifier extends StateNotifier<HomeState> {
  final Ref _ref;

  HomeNotifier(this._ref) : super(const HomeState()) {
    loadSessions();
    loadPersonalities();
  }

  Future<void> loadSessions() async {
    state = state.copyWith(isLoadingSessions: true, error: null);
    try {
      final repo = _ref.read(chatRepositoryProvider);
      final sessions = await repo.getChatSessions();
      state = state.copyWith(sessions: sessions, isLoadingSessions: false);
    } catch (e) {
      state = state.copyWith(
        isLoadingSessions: false,
        error: e.toString(),
      );
    }
  }

  Future<void> loadPersonalities() async {
    state = state.copyWith(isLoadingPersonalities: true);
    try {
      final repo = _ref.read(chatRepositoryProvider);
      final personalities = await repo.getPersonalities();
      state =
          state.copyWith(personalities: personalities, isLoadingPersonalities: false);
    } catch (e) {
      state = state.copyWith(isLoadingPersonalities: false);
    }
  }

  /// Buat session baru, kembalikan sessionId-nya
  Future<String?> createSession(String personalityId) async {
    try {
      final repo = _ref.read(chatRepositoryProvider);
      final session = await repo.createChatSession(personalityId: personalityId);
      // Tambahkan ke list tanpa reload penuh
      state = state.copyWith(sessions: [session, ...state.sessions]);
      return session.id;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return null;
    }
  }

  /// Hapus session
  Future<void> deleteSession(String sessionId) async {
    try {
      final repo = _ref.read(chatRepositoryProvider);
      await repo.deleteChatSession(sessionId);
      state = state.copyWith(
        sessions: state.sessions.where((s) => s.id != sessionId).toList(),
      );
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  /// Buat Karakter Kustom
  Future<void> createCustomPersonality({
    required String name,
    required String emoji,
    required String description,
    required String systemPrompt,
  }) async {
    try {
      final repo = _ref.read(chatRepositoryProvider);
      final newPersonality = await repo.createCustomPersonality(
        name: name,
        emoji: emoji,
        description: description,
        systemPrompt: systemPrompt,
      );
      // Tambahkan ke daftar
      state = state.copyWith(
        personalities: [...state.personalities, newPersonality],
      );
    } catch (e) {
      state = state.copyWith(error: e.toString());
      rethrow;
    }
  }
}

/// Provider untuk HomeNotifier
final homeProvider =
    StateNotifierProvider<HomeNotifier, HomeState>((ref) {
  return HomeNotifier(ref);
});
