class StreakModel {
  final String id;
  final int currentStreak;
  final int longestStreak;
  final DateTime lastActiveDate;
  final int totalDays;
  final int totalMessages;
  final int xp;
  final int level;

  const StreakModel({
    required this.id,
    this.currentStreak = 0,
    this.longestStreak = 0,
    required this.lastActiveDate,
    this.totalDays = 0,
    this.totalMessages = 0,
    this.xp = 0,
    this.level = 1,
  });

  factory StreakModel.fromMap(Map<String, dynamic> map) {
    return StreakModel(
      id: map['id'] as String,
      currentStreak: (map['current_streak'] as int?) ?? 0,
      longestStreak: (map['longest_streak'] as int?) ?? 0,
      lastActiveDate: DateTime.parse(map['last_active_date'] as String),
      totalDays: (map['total_days'] as int?) ?? 0,
      totalMessages: (map['total_messages'] as int?) ?? 0,
      xp: (map['xp'] as int?) ?? 0,
      level: (map['level'] as int?) ?? 1,
    );
  }

  factory StreakModel.fromJson(Map<String, dynamic> json) =>
      StreakModel.fromMap(json);

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'current_streak': currentStreak,
      'longest_streak': longestStreak,
      'last_active_date': lastActiveDate.toUtc().toIso8601String(),
      'total_days': totalDays,
      'total_messages': totalMessages,
      'xp': xp,
      'level': level,
    };
  }

  /// Cek apakah user sudah aktif hari ini
  bool get isActiveToday {
    final now = DateTime.now();
    final lastActive = lastActiveDate.toLocal();
    return now.year == lastActive.year &&
        now.month == lastActive.month &&
        now.day == lastActive.day;
  }

  /// Cek apakah streak masih bisa dilanjutkan (aktif kemarin atau hari ini)
  bool get canContinueStreak {
    if (isActiveToday) return true;
    final now = DateTime.now();
    final yesterday = now.subtract(const Duration(days: 1));
    final lastActive = lastActiveDate.toLocal();
    return yesterday.year == lastActive.year &&
        yesterday.month == lastActive.month &&
        yesterday.day == lastActive.day;
  }

  /// Cek apakah streak sudah putus (tidak aktif kemarin DAN bukan hari ini)
  bool get isStreakBroken {
    if (isActiveToday) return false;
    return !canContinueStreak;
  }

  /// Buat entry default baru untuk user
  factory StreakModel.defaultForUser(String userId) {
    return StreakModel(
      id: userId,
      lastActiveDate: DateTime.now().toUtc(),
    );
  }
}
