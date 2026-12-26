class StreakResult {
  final int currentStreak;
  final int bestStreak;
  final int streakFreezes;
  final String lastDate;
  final bool usedFreeze;
  final bool wasReset;

  const StreakResult({
    required this.currentStreak,
    required this.bestStreak,
    required this.streakFreezes,
    required this.lastDate,
    this.usedFreeze = false,
    this.wasReset = false,
  });
}

/// Pure Dart calendar-day streak calculator.
/// Uses normalized midnight DateTime(y, m, d) to avoid 24-hour DST/clock bugs.
class StreakService {
  static String formatDayKey(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static DateTime normalize(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  static DateTime? parseDayKey(String key) {
    if (key.isEmpty) return null;
    final parts = key.split('-');
    if (parts.length != 3) return null;
    final y = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    final d = int.tryParse(parts[2]);
    if (y == null || m == null || d == null) return null;
    return DateTime(y, m, d);
  }

  /// Checks whether the user missed days on app startup.
  static StreakResult evaluateOnLoad({
    required int currentStreak,
    required int bestStreak,
    required int streakFreezes,
    required String lastDate,
    DateTime? now,
  }) {
    final today = normalize(now ?? DateTime.now());
    final last = parseDayKey(lastDate);
    if (last == null || currentStreak == 0) {
      return StreakResult(
        currentStreak: currentStreak,
        bestStreak: bestStreak,
        streakFreezes: streakFreezes,
        lastDate: lastDate,
      );
    }

    final gapDays = today.difference(last).inDays;
    if (gapDays <= 1) {
      return StreakResult(
        currentStreak: currentStreak,
        bestStreak: bestStreak,
        streakFreezes: streakFreezes,
        lastDate: lastDate,
      );
    }

    // Missed exactly 1 day and has a Streak Freeze available
    if (gapDays == 2 && streakFreezes > 0) {
      return StreakResult(
        currentStreak: currentStreak,
        bestStreak: bestStreak,
        streakFreezes: streakFreezes - 1,
        lastDate: formatDayKey(today.subtract(const Duration(days: 1))),
        usedFreeze: true,
      );
    }

    return StreakResult(
      currentStreak: 0,
      bestStreak: bestStreak,
      streakFreezes: streakFreezes,
      lastDate: lastDate,
      wasReset: true,
    );
  }

  /// Increments streak if today has not already been logged.
  static StreakResult? incrementToday({
    required int currentStreak,
    required int bestStreak,
    required int streakFreezes,
    required String lastDate,
    DateTime? now,
  }) {
    final today = normalize(now ?? DateTime.now());
    final todayKey = formatDayKey(today);
    if (lastDate == todayKey) return null;

    final nextStreak = currentStreak + 1;
    final nextBest = nextStreak > bestStreak ? nextStreak : bestStreak;
    // Reward an extra Streak Freeze every 7 days (capped at 3)
    final earnedFreeze = nextStreak % 7 == 0 && streakFreezes < 3;

    return StreakResult(
      currentStreak: nextStreak,
      bestStreak: nextBest,
      streakFreezes: earnedFreeze ? streakFreezes + 1 : streakFreezes,
      lastDate: todayKey,
    );
  }

  static bool isMilestone(int streak) {
    return streak == 1 ||
        streak == 3 ||
        streak == 7 ||
        streak == 14 ||
        streak == 21 ||
        streak == 30 ||
        (streak > 30 && streak % 30 == 0);
  }
}
