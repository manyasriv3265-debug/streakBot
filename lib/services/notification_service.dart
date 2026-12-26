import '../models/goal_profile.dart';
import '../models/smart_notification.dart';
import '../models/task_item.dart';

/// Builds context-aware smart notifications (Daily Routine Brief, Streak Guard,
/// Milestone Celebration, Adaptive Level-Up, Mini-Project Unlocked).
///
/// Works cross-platform (Web & Mobile) as an in-app Consistency Engine.
/// On mobile builds, its triggers map cleanly to `flutter_local_notifications`
/// or Firebase Cloud Messaging (FCM) for background push delivery.
class NotificationService {
  static String _id(String tag) =>
      '${tag}_${DateTime.now().microsecondsSinceEpoch}';

  static SmartNotification morningBrief(
    GoalProfile profile,
    List<TaskItem> todayTasks,
  ) {
    final pending = todayTasks.where((t) => !t.isCompleted).toList();
    final firstTask =
        pending.isNotEmpty ? pending.first.title : 'review your plan';
    return SmartNotification(
      id: _id('brief'),
      title: '${profile.briefTitle} • ${profile.formattedReminderTime}',
      body:
          '${profile.dailyMinutes}-min ${profile.focusTrack} plan ready (${pending.length} tasks). Start with: "$firstTask".',
      kind: NotificationKind.morningBrief,
      timestamp: DateTime.now(),
    );
  }

  static SmartNotification streakAtRisk(int streak, int remainingTasks) {
    final dayWord = streak == 1 ? 'day' : 'days';
    return SmartNotification(
      id: _id('risk'),
      title: 'Streak Guard • $streak $dayWord on the line',
      body: remainingTasks > 0
          ? 'Just $remainingTasks task${remainingTasks == 1 ? "" : "s"} left today—even 10 minutes protects your momentum!'
          : 'All tasks done! Tap "Lock In Today" to claim your streak.',
      kind: NotificationKind.streakRisk,
      timestamp: DateTime.now(),
    );
  }

  static SmartNotification milestone(int streak) {
    final message = streak == 1
        ? 'Day 1 complete! Starting is the hardest part of the Goal-Action Gap.'
        : streak == 3
            ? '3 days straight! You are building real daily momentum.'
            : streak == 7
                ? '1 full week! You earned +1 Streak Freeze & unlocked adaptive difficulty.'
                : 'Incredible consistency—$streak days in a row!';
    return SmartNotification(
      id: _id('mile'),
      title: '🔥 $streak-Day Streak Milestone!',
      body: message,
      kind: NotificationKind.milestone,
      timestamp: DateTime.now(),
    );
  }

  static SmartNotification levelUp({
    required int newWeek,
    required String focusTrack,
    String? miniProjectTitle,
  }) {
    final extra = miniProjectTitle != null
        ? ' New Mini-Project unlocked: $miniProjectTitle!'
        : '';
    return SmartNotification(
      id: _id('lvl'),
      title: 'Adaptive Upgrade • Week $newWeek Unlocked',
      body: 'Your $focusTrack routine just leveled up in difficulty.$extra',
      kind: miniProjectTitle != null
          ? NotificationKind.miniProjectUnlocked
          : NotificationKind.adaptiveLevelUp,
      timestamp: DateTime.now(),
    );
  }

  static SmartNotification streakFreezeUsed(int remainingFreezes) {
    return SmartNotification(
      id: _id('freeze'),
      title: '🛡️ Streak Freeze Activated',
      body:
          'You missed yesterday, so 1 Streak Freeze saved your streak ($remainingFreezes left). Jump back in today!',
      kind: NotificationKind.smartNudge,
      timestamp: DateTime.now(),
    );
  }

  static SmartNotification smartNudge(GoalProfile profile) {
    return SmartNotification(
      id: _id('nudge'),
      title: 'Quick 10-Min Focus Nudge',
      body:
          'Don’t wait for a free hour—tackle one ${profile.focusTrack} micro-task right now to keep your streak alive.',
      kind: NotificationKind.smartNudge,
      timestamp: DateTime.now(),
    );
  }
}
