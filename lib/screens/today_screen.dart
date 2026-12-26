import 'package:flutter/material.dart';
import '../models/goal_plan.dart';
import '../models/goal_profile.dart';
import '../models/task_item.dart';
import '../theme/app_theme.dart';
import '../widgets/progress_ring.dart';
import '../widgets/task_card.dart';

class TodayScreen extends StatefulWidget {
  final List<GoalPlan> plans;
  final String activePlanId;
  final GoalProfile profile;
  final List<TaskItem> tasks;
  final int streak;
  final int streakFreezes;
  final bool completedToday;
  final ValueChanged<String> onSelectPlan;
  final VoidCallback onAddNewGoal;
  final ValueChanged<TaskItem> onToggleTask;
  final ValueChanged<TaskItem> onEditTask;
  final ValueChanged<TaskItem> onDeleteTask;
  final VoidCallback onAddTask;
  final VoidCallback onLockInStreak;
  final VoidCallback onRegenerateRoutine;
  final VoidCallback onEditActiveGoal;

  const TodayScreen({
    super.key,
    required this.plans,
    required this.activePlanId,
    required this.profile,
    required this.tasks,
    required this.streak,
    required this.streakFreezes,
    required this.completedToday,
    required this.onSelectPlan,
    required this.onAddNewGoal,
    required this.onToggleTask,
    required this.onEditTask,
    required this.onDeleteTask,
    required this.onAddTask,
    required this.onLockInStreak,
    required this.onRegenerateRoutine,
    required this.onEditActiveGoal,
  });

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  String _selectedCategory = 'All';
  String _selectedStatus = 'All';

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final total = widget.tasks.length;
    final done = widget.tasks.where((t) => t.isCompleted).length;
    final progress = total == 0 ? 0.0 : done / total;
    final pct = (progress * 100).round();

    final categories = <String>{
      'All',
      ...widget.tasks.map((t) => t.category),
    }.toList();
    if (!categories.contains(_selectedCategory)) {
      _selectedCategory = 'All';
    }

    final filtered = widget.tasks.where((t) {
      final catOk =
          _selectedCategory == 'All' || t.category == _selectedCategory;
      final statusOk = _selectedStatus == 'All' ||
          (_selectedStatus == 'Pending' && !t.isCompleted) ||
          (_selectedStatus == 'Done' && t.isCompleted);
      return catOk && statusOk;
    }).toList();

    final remainingMins = widget.tasks
        .where((t) => !t.isCompleted)
        .fold<int>(0, (sum, t) => sum + t.durationMinutes);

    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        children: [
          // Multi-Goal Switcher Row
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                ...widget.plans.map((p) {
                  final selected = p.id == widget.activePlanId;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text('${p.profile.focusTrack}'),
                      selected: selected,
                      onSelected: (_) => widget.onSelectPlan(p.id),
                    ),
                  );
                }),
                ActionChip(
                  avatar: const Icon(Icons.add_rounded, size: 16),
                  label: const Text('Add Goal'),
                  onPressed: widget.onAddNewGoal,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Hero Consistency Card with Segmented Ring
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.forestEmerald, AppTheme.brightEmerald],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              'Week ${widget.profile.currentWeek} • ${widget.profile.focusTrack} (${widget.profile.level.label})',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            '🔥 ${widget.streak} Day Streak',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 25,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            remainingMins == 0 && total > 0
                                ? 'All daily tasks completed!'
                                : '$remainingMins min left • ${widget.streakFreezes} Freeze${widget.streakFreezes == 1 ? "" : "s"} ready',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.86),
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    ProgressRing(
                      progress: progress,
                      label: '$pct%',
                      sublabel: '$done/$total done',
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: widget.completedToday
                              ? Colors.white.withValues(alpha: 0.22)
                              : AppTheme.limeAccent,
                          foregroundColor: widget.completedToday
                              ? Colors.white
                              : AppTheme.inkDark,
                        ),
                        onPressed: widget.onLockInStreak,
                        icon: Icon(
                          widget.completedToday
                              ? Icons.verified_rounded
                              : Icons.local_fire_department_rounded,
                          size: 18,
                        ),
                        label: Text(
                          widget.completedToday
                              ? 'Streak Logged Today'
                              : 'Lock In Today',
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    IconButton.filledTonal(
                      tooltip: 'Rebuild daily routine',
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.white.withValues(alpha: 0.16),
                        foregroundColor: Colors.white,
                      ),
                      onPressed: widget.onRegenerateRoutine,
                      icon: const Icon(Icons.auto_awesome_rounded),
                    ),
                    const SizedBox(width: 6),
                    IconButton.filledTonal(
                      tooltip: 'Edit this goal',
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.white.withValues(alpha: 0.16),
                        foregroundColor: Colors.white,
                      ),
                      onPressed: widget.onEditActiveGoal,
                      icon: const Icon(Icons.tune_rounded),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Filter row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Daily Action Plan',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              SegmentedButton<String>(
                showSelectedIcon: false,
                style: const ButtonStyle(
                  visualDensity: VisualDensity.compact,
                ),
                segments: const [
                  ButtonSegment(value: 'All', label: Text('All')),
                  ButtonSegment(value: 'Pending', label: Text('Todo')),
                  ButtonSegment(value: 'Done', label: Text('Done')),
                ],
                selected: {_selectedStatus},
                onSelectionChanged: (s) =>
                    setState(() => _selectedStatus = s.first),
              ),
            ],
          ),
          const SizedBox(height: 10),

          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: categories.map((cat) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(cat),
                    selected: _selectedCategory == cat,
                    onSelected: (_) => setState(() => _selectedCategory = cat),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 12),

          if (filtered.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  children: [
                    Icon(
                      Icons.check_circle_outline_rounded,
                      size: 42,
                      color: scheme.primary.withValues(alpha: 0.6),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'No tasks in this view',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Tap + Add Task or reset your filters.',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: scheme.onSurface.withValues(alpha: 0.65),
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            ...filtered.map(
              (task) => TaskCard(
                goalType: widget.profile.goalType,
                task: task,
                onToggle: () => widget.onToggleTask(task),
                onTap: () => widget.onEditTask(task),
                onDelete: () => widget.onDeleteTask(task),
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: widget.onAddTask,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Task'),
      ),
    );
  }
}
