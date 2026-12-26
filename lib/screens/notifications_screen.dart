import 'package:flutter/material.dart';
import '../models/goal_profile.dart';
import '../models/smart_notification.dart';

class NotificationsScreen extends StatelessWidget {
  final GoalProfile profile;
  final List<SmartNotification> notifications;
  final ValueChanged<GoalProfile> onUpdateProfile;
  final VoidCallback onMarkAllRead;
  final ValueChanged<NotificationKind> onSendDemoNudge;

  const NotificationsScreen({
    super.key,
    required this.profile,
    required this.notifications,
    required this.onUpdateProfile,
    required this.onMarkAllRead,
    required this.onSendDemoNudge,
  });

  IconData _iconFor(NotificationKind kind) {
    switch (kind) {
      case NotificationKind.morningBrief:
        return Icons.wb_sunny_rounded;
      case NotificationKind.streakRisk:
        return Icons.local_fire_department_rounded;
      case NotificationKind.milestone:
        return Icons.celebration_rounded;
      case NotificationKind.adaptiveLevelUp:
        return Icons.trending_up_rounded;
      case NotificationKind.miniProjectUnlocked:
        return Icons.rocket_launch_rounded;
      case NotificationKind.smartNudge:
        return Icons.psychology_rounded;
    }
  }

  String _timeLabel(DateTime dt) {
    final h = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final m = dt.minute.toString().padLeft(2, '0');
    final p = dt.hour >= 12 ? 'PM' : 'AM';
    return '$h:$m $p';
  }

  Future<void> _pickReminderTime(BuildContext context) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: profile.reminderHour,
        minute: profile.reminderMinute,
      ),
    );
    if (picked != null) {
      onUpdateProfile(profile.copyWith(
        reminderHour: picked.hour,
        reminderMinute: picked.minute,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final unreadCount = notifications.where((n) => !n.isRead).length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Smart Consistency Engine',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Context-aware reminders tailored to your active goal.',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: scheme.onSurface.withValues(alpha: 0.65),
                  ),
                ),
                const SizedBox(height: 10),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(profile.briefTitle),
                  subtitle: Text(
                    'Daily summary at ${profile.formattedReminderTime}',
                  ),
                  value: profile.morningBriefEnabled,
                  onChanged: (v) =>
                      onUpdateProfile(profile.copyWith(morningBriefEnabled: v)),
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: () => _pickReminderTime(context),
                    icon: const Icon(Icons.schedule_rounded, size: 18),
                    label: const Text('Change brief time'),
                  ),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Streak-at-Risk Guard'),
                  subtitle:
                      const Text('Alerts when your streak is close to breaking'),
                  value: profile.streakAlertsEnabled,
                  onChanged: (v) =>
                      onUpdateProfile(profile.copyWith(streakAlertsEnabled: v)),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Adaptive Difficulty Nudges'),
                  subtitle:
                      const Text('Celebrates milestones & unlocked mini-projects'),
                  value: profile.adaptiveNudgeEnabled,
                  onChanged: (v) =>
                      onUpdateProfile(profile.copyWith(adaptiveNudgeEnabled: v)),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Trigger Live Demo Alert',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Preview how StreakBot delivers smart alerts in real time.',
                  style: TextStyle(
                    fontSize: 12,
                    color: scheme.onSurface.withValues(alpha: 0.65),
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton.tonalIcon(
                      onPressed: () =>
                          onSendDemoNudge(NotificationKind.morningBrief),
                      icon: const Icon(Icons.wb_sunny_rounded, size: 16),
                      label: Text(profile.briefTitle.split(' ').first + ' Brief'),
                    ),
                    FilledButton.tonalIcon(
                      onPressed: () =>
                          onSendDemoNudge(NotificationKind.streakRisk),
                      icon: const Icon(Icons.local_fire_department_rounded,
                          size: 16),
                      label: const Text('Streak Guard'),
                    ),
                    FilledButton.tonalIcon(
                      onPressed: () =>
                          onSendDemoNudge(NotificationKind.smartNudge),
                      icon: const Icon(Icons.psychology_rounded, size: 16),
                      label: const Text('10-Min Nudge'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Smart Alerts Feed ($unreadCount unread)',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            if (unreadCount > 0)
              TextButton(
                onPressed: onMarkAllRead,
                child: const Text('Mark all read'),
              ),
          ],
        ),
        const SizedBox(height: 6),

        if (notifications.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: Text(
                  'No alerts yet. Complete a task or tap a demo trigger above!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: scheme.onSurface.withValues(alpha: 0.65),
                  ),
                ),
              ),
            ),
          )
        else
          ...notifications.map((n) {
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: n.isRead
                      ? scheme.primary.withValues(alpha: 0.08)
                      : scheme.primary.withValues(alpha: 0.18),
                  child: Icon(
                    _iconFor(n.kind),
                    size: 20,
                    color: scheme.primary,
                  ),
                ),
                title: Row(
                  children: [
                    Expanded(
                      child: Text(
                        n.title,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight:
                              n.isRead ? FontWeight.w600 : FontWeight.w800,
                        ),
                      ),
                    ),
                    Text(
                      _timeLabel(n.timestamp),
                      style: TextStyle(
                        fontSize: 11,
                        color: scheme.onSurface.withValues(alpha: 0.55),
                      ),
                    ),
                  ],
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    n.body,
                    style: const TextStyle(fontSize: 12.5),
                  ),
                ),
              ),
            );
          }),
      ],
    );
  }
}
