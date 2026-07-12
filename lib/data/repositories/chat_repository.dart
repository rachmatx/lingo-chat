import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/chat_session_model.dart';
import '../models/message_model.dart';
import '../models/personality_model.dart';
import '../models/streak_model.dart';

/// Repository untuk semua operasi chat terkait Supabase
class ChatRepository {
  final SupabaseClient _client;

  ChatRepository() : _client = Supabase.instance.client;

  // =============================================
  // Personalities
  // =============================================

  /// Ambil daftar personality aktif
  Future<List<PersonalityModel>> getPersonalities() async {
    final response = await _client
        .from('personalities')
        .select()
        .eq('is_active', true)
        .order('sort_order');

    return response.map((e) => PersonalityModel.fromMap(e)).toList();
  }

  /// Ambil satu personality berdasarkan ID
  Future<PersonalityModel> getPersonality(String id) async {
    final response = await _client
        .from('personalities')
        .select()
        .eq('id', id)
        .single();

    return PersonalityModel.fromMap(response);
  }

  // =============================================
  // Custom Personalities
  // =============================================
  Future<PersonalityModel> createCustomPersonality({
    required String name,
    required String emoji,
    required String description,
    required String systemPrompt,
  }) async {
    final userId = _client.auth.currentUser!.id;
    final response = await _client.from('personalities').insert({
      'name': name,
      'emoji': emoji,
      'description': description,
      'system_prompt': systemPrompt,
      'category': 'custom',
      'user_id': userId,
    }).select().single();

    return PersonalityModel.fromMap(response);
  }

  // =============================================
  // Chat Sessions
  // =============================================

  /// Ambil semua session user, diurutkan terbaru
  Future<List<ChatSessionModel>> getChatSessions() async {
    final userId = _client.auth.currentUser!.id;
    final response = await _client
        .from('chat_sessions')
        .select('*, personalities(name, emoji)')
        .eq('user_id', userId)
        .order('updated_at', ascending: false);

    return response.map((e) => ChatSessionModel.fromMap(e)).toList();
  }

  /// Buat chat session baru
  Future<ChatSessionModel> createChatSession({
    required String personalityId,
    String? title,
  }) async {
    final userId = _client.auth.currentUser!.id;
    final response = await _client.from('chat_sessions').insert({
      'user_id': userId,
      'personality_id': personalityId,
      'title': title,
    }).select('*, personalities(name, emoji)').single();

    return ChatSessionModel.fromMap(response);
  }

  /// Hapus chat session
  Future<void> deleteChatSession(String sessionId) async {
    await _client.from('chat_sessions').delete().eq('id', sessionId);
  }

  // =============================================
  // Messages
  // =============================================

  /// Ambil semua pesan dalam session
  Future<List<MessageModel>> getMessages(String sessionId) async {
    final response = await _client
        .from('messages')
        .select()
        .eq('session_id', sessionId)
        .order('created_at', ascending: true);

    return response.map((e) => MessageModel.fromMap(e)).toList();
  }

  /// Kirim pesan user
  Future<MessageModel> sendMessage({
    required String sessionId,
    required String content,
    String? audioUrl,
  }) async {
    final response = await _client.from('messages').insert({
      'session_id': sessionId,
      'role': 'user',
      'content': content,
      'audio_url': audioUrl,
    }).select().single();

    // Update streak
    await updateStreak();

    return MessageModel.fromMap(response);
  }

  /// Simpan balasan AI
  Future<MessageModel> saveAssistantMessage({
    required String sessionId,
    required String content,
    Map<String, dynamic>? correction,
  }) async {
    final response = await _client.from('messages').insert({
      'session_id': sessionId,
      'role': 'assistant',
      'content': content,
      'correction': correction,
    }).select().single();

    return MessageModel.fromMap(response);
  }

  // =============================================
  // AI Chat via Edge Function
  // =============================================

  /// Kirim pesan ke Edge Function /chat (Gemini proxy)
  /// Returns { reply: String, corrections: List? | null }
  Future<Map<String, dynamic>> sendToAI({
    required String message,
    required String personalityId,
    required String systemPrompt,
    List<Map<String, String>>? history,
    String? customApiKey,
    String? customEndpoint,
  }) async {
    final response = await _client.functions.invoke(
      'chat',
      body: {
        'message': message,
        'personality_id': personalityId,
        'system_prompt': systemPrompt,
        'history': history,
        if (customApiKey != null) 'custom_api_key': customApiKey,
        if (customEndpoint != null) 'custom_endpoint': customEndpoint,
      },
    );

    if (response.status != 200) {
      throw Exception('AI service error: ${response.status}');
    }

    return Map<String, dynamic>.from(response.data);
  }

  // =============================================
  // Streak
  // =============================================

  /// Ambil streak user
  Future<StreakModel> getStreak() async {
    final userId = _client.auth.currentUser!.id;
    try {
      final response = await _client
          .from('user_streaks')
          .select()
          .eq('id', userId)
          .single();
      return StreakModel.fromMap(response);
    } catch (_) {
      // Jika belum ada, buat default
      final defaultStreak = StreakModel.defaultForUser(userId);
      await _client.from('user_streaks').insert(defaultStreak.toMap());
      return defaultStreak;
    }
  }

  /// Update streak (panggil fungsi database)
  Future<void> updateStreak() async {
    final userId = _client.auth.currentUser!.id;
    // Gunakan RPC untuk memanggil fungsi PostgreSQL
    await _client.rpc('update_user_streak', params: {'p_user_id': userId});
  }
}
