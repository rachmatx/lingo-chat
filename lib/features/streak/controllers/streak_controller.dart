import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../data/models/streak_model.dart';
import '../../../data/providers.dart';

/// State untuk streak
class StreakState {
  final StreakModel? streak;
  final bool isLoading;
  final String? error;

  const StreakState({
    this.streak,
    this.isLoading = false,
    this.error,
  });

  StreakState copyWith({
    StreakModel? streak,
    bool? isLoading,
    String? error,
  }) {
    return StreakState(
      streak: streak ?? this.streak,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

/// Notifier yang mengambil dan mengupdate streak dari Supabase
class StreakNotifier extends StateNotifier<StreakState> {
  final Ref _ref;

  StreakNotifier(this._ref) : super(const StreakState(isLoading: true)) {
    loadStreak();
  }

  Future<void> loadStreak() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final repo = _ref.read(chatRepositoryProvider);
      final streak = await repo.getStreak();
      state = state.copyWith(streak: streak, isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> refreshStreak() async {
    try {
      final repo = _ref.read(chatRepositoryProvider);
      final streak = await repo.getStreak();
      state = state.copyWith(streak: streak);
    } catch (_) {
      // Gagal refresh tidak perlu tampilkan error, nilai lama tetap tampil
    }
  }
}

/// Provider untuk StreakNotifier
final streakProvider =
    StateNotifierProvider<StreakNotifier, StreakState>((ref) {
  return StreakNotifier(ref);
});

class DailyStats {
  final int messagesToday;
  final int flashcardsToday;

  DailyStats({this.messagesToday = 0, this.flashcardsToday = 0});
}

final dailyStatsProvider = FutureProvider<DailyStats>((ref) async {
  final client = Supabase.instance.client;
  final userId = client.auth.currentUser?.id;
  if (userId == null) return DailyStats();

  final today = DateTime.now();
  final startOfDay = DateTime(today.year, today.month, today.day).toUtc().toIso8601String();

  // Get messages count today
  final messagesRes = await client
      .from('messages')
      .select('id')
      .eq('role', 'user')
      .gte('created_at', startOfDay);
  
  // Get flashcards count today
  final flashcardsRes = await client
      .from('flashcards')
      .select('id')
      .eq('user_id', userId)
      .gte('created_at', startOfDay);

  return DailyStats(
    messagesToday: (messagesRes as List).length,
    flashcardsToday: (flashcardsRes as List).length,
  );
});
