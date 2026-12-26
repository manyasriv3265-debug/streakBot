import 'package:flutter/material.dart';
import '../services/streak_service.dart';

/// GitHub-style 10-week (70-day) activity heatmap showing daily task completions.
class ActivityHeatmap extends StatelessWidget {
  final Map<String, int> history;
  final int days;

  const ActivityHeatmap({
    super.key,
    required this.history,
    this.days = 70,
  });

  Color _cellColor(BuildContext context, int count) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).colorScheme.primary;
    if (count <= 0) {
      return isDark
          ? Colors.white.withValues(alpha: 0.07)
          : primary.withValues(alpha: 0.08);
    }
    if (count == 1) return primary.withValues(alpha: 0.35);
    if (count == 2) return primary.withValues(alpha: 0.58);
    if (count == 3) return primary.withValues(alpha: 0.78);
    return primary;
  }

  @override
  Widget build(BuildContext context) {
    final today = StreakService.normalize(DateTime.now());
    final weeks = (days / 7).ceil();
    final start = today.subtract(Duration(days: weeks * 7 - 1));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: List.generate(weeks, (w) {
              return Padding(
                padding: const EdgeInsets.only(right: 5),
                child: Column(
                  children: List.generate(7, (d) {
                    final day = start.add(Duration(days: w * 7 + d));
                    final isFuture = day.isAfter(today);
                    final key = StreakService.formatDayKey(day);
                    final count = isFuture ? 0 : (history[key] ?? 0);
                    final isToday = key == StreakService.formatDayKey(today);

                    return Tooltip(
                      message: isFuture
                          ? ''
                          : '$key • $count task${count == 1 ? "" : "s"} done',
                      child: Container(
                        width: 18,
                        height: 18,
                        margin: const EdgeInsets.only(bottom: 5),
                        decoration: BoxDecoration(
                          color: isFuture
                              ? Colors.transparent
                              : _cellColor(context, count),
                          borderRadius: BorderRadius.circular(4),
                          border: isToday
                              ? Border.all(
                                  color: Theme.of(context).colorScheme.secondary,
                                  width: 1.8,
                                )
                              : null,
                        ),
                      ),
                    );
                  }),
                ),
              );
            }),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              'Less',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.6),
                  ),
            ),
            const SizedBox(width: 6),
            for (final lvl in [0, 1, 2, 3, 4])
              Container(
                width: 12,
                height: 12,
                margin: const EdgeInsets.symmetric(horizontal: 2),
                decoration: BoxDecoration(
                  color: _cellColor(context, lvl),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            const SizedBox(width: 6),
            Text(
              'More',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.6),
                  ),
            ),
          ],
        ),
      ],
    );
  }
}
