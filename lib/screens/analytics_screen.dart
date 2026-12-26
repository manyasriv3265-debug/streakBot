import 'package:flutter/material.dart';
import '../models/task_item.dart';
import '../widgets/activity_heatmap.dart';

class AnalyticsScreen extends StatelessWidget {
  final int streak;
  final int bestStreak;
  final int totalDone;
  final int streakFreezes;
  final Map<String, int> history;
  final List<TaskItem> tasks;

  const AnalyticsScreen({
    super.key,
    required this.streak,
    required this.bestStreak,
    required this.totalDone,
    required this.streakFreezes,
    required this.history,
    required this.tasks,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final completedToday = tasks.where((t) => t.isCompleted).length;
    final todayRate = tasks.isEmpty ? 0 : ((completedToday / tasks.length) * 100).round();

    // Category breakdown
    final Map<String, int> catTotal = {};
    final Map<String, int> catDone = {};
    for (final t in tasks) {
      catTotal[t.category] = (catTotal[t.category] ?? 0) + 1;
      if (t.isCompleted) {
        catDone[t.category] = (catDone[t.category] ?? 0) + 1;
      }
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.55,
          children: [
            _StatCard(
              label: 'Current Streak',
              value: '$streak d',
              icon: Icons.local_fire_department_rounded,
              color: scheme.primary,
            ),
            _StatCard(
              label: 'Best Streak',
              value: '$bestStreak d',
              icon: Icons.emoji_events_rounded,
              color: scheme.secondary,
            ),
            _StatCard(
              label: 'Tasks Completed',
              value: '$totalDone',
              icon: Icons.check_circle_rounded,
              color: const Color(0xFF0D9488),
            ),
            _StatCard(
              label: 'Streak Freezes',
              value: '$streakFreezes / 3',
              icon: Icons.shield_rounded,
              color: const Color(0xFF2563EB),
            ),
          ],
        ),
        const SizedBox(height: 16),

        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '70-Day Consistency Heatmap',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    Text(
                      '$todayRate% today',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: scheme.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                ActivityHeatmap(history: history, days: 70),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Category Breakdown (Today)',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 12),
                if (catTotal.isEmpty)
                  Text(
                    'Add tasks to see your category breakdown.',
                    style: TextStyle(
                      color: scheme.onSurface.withValues(alpha: 0.65),
                    ),
                  )
                else
                  ...catTotal.entries.map((entry) {
                    final doneCount = catDone[entry.key] ?? 0;
                    final ratio = doneCount / entry.value;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                entry.key,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13.5,
                                ),
                              ),
                              Text(
                                '$doneCount / ${entry.value}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: scheme.onSurface.withValues(alpha: 0.7),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: ratio,
                              minHeight: 8,
                              backgroundColor:
                                  scheme.primary.withValues(alpha: 0.12),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, color: color, size: 22),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: scheme.onSurface.withValues(alpha: 0.65),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
