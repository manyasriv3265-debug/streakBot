import 'package:flutter/material.dart';
import '../models/goal_profile.dart';
import '../services/routine_generator.dart';

class RoadmapScreen extends StatelessWidget {
  final GoalProfile profile;
  final VoidCallback onAdvanceWeek;
  final ValueChanged<int> onJumpToWeek;

  const RoadmapScreen({
    super.key,
    required this.profile,
    required this.onAdvanceWeek,
    required this.onJumpToWeek,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final milestones = RoutineGenerator.roadmapFor(profile);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: scheme.primary.withValues(alpha: 0.14),
                  child: Icon(Icons.trending_up_rounded, color: scheme.primary),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Adaptive Growth Roadmap',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${profile.focusTrack} • Currently on Week ${profile.currentWeek} of 4',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: scheme.onSurface.withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        ...milestones.map((m) {
          final isCurrent = m.week == profile.currentWeek;
          final isUnlocked = m.week <= profile.currentWeek;
          final isCompleted = m.week < profile.currentWeek;

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(
                color: isCurrent
                    ? scheme.primary
                    : scheme.primary.withValues(alpha: 0.10),
                width: isCurrent ? 1.8 : 1,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 16,
                        backgroundColor: isUnlocked
                            ? scheme.primary
                            : scheme.onSurface.withValues(alpha: 0.12),
                        child: isCompleted
                            ? const Icon(Icons.check_rounded,
                                size: 18, color: Colors.white)
                            : Text(
                                '${m.week}',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: isUnlocked
                                      ? Colors.white
                                      : scheme.onSurface.withValues(alpha: 0.5),
                                ),
                              ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Week ${m.week}: ${m.title}',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              'Difficulty: ${m.difficulty}',
                              style: TextStyle(
                                fontSize: 12,
                                color: scheme.onSurface.withValues(alpha: 0.65),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (isCurrent)
                        Chip(
                          label: const Text('Active'),
                          visualDensity: VisualDensity.compact,
                          side: BorderSide.none,
                          backgroundColor:
                              scheme.primary.withValues(alpha: 0.14),
                        )
                      else if (!isUnlocked)
                        TextButton(
                          onPressed: () => onJumpToWeek(m.week),
                          child: const Text('Unlock'),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    m.focus,
                    style: TextStyle(
                      fontSize: 13,
                      color: scheme.onSurface.withValues(alpha: 0.8),
                    ),
                  ),
                  if (m.miniProjectTitle != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: scheme.secondary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            isUnlocked
                                ? Icons.rocket_launch_rounded
                                : Icons.lock_outline_rounded,
                            size: 18,
                            color: scheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Mini-Project: ${m.miniProjectTitle}',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  m.miniProjectSummary ?? '',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: scheme.onSurface
                                        .withValues(alpha: 0.72),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        }),

        const SizedBox(height: 8),
        if (profile.currentWeek < 4)
          SizedBox(
            height: 48,
            child: FilledButton.icon(
              onPressed: onAdvanceWeek,
              icon: const Icon(Icons.upgrade_rounded),
              label: Text(
                'Level Up to Week ${profile.currentWeek + 1} (Demo Adaptive Growth)',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          )
        else
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(Icons.emoji_events_rounded, color: scheme.secondary),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'All 4 weeks unlocked! You can jump to any week above to practice.',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
