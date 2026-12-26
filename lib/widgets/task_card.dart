import 'package:flutter/material.dart';
import '../models/goal_profile.dart';
import '../models/task_item.dart';

class TaskCard extends StatelessWidget {
  final GoalCategory goalType;
  final TaskItem task;
  final VoidCallback onToggle;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const TaskCard({
    super.key,
    required this.goalType,
    required this.task,
    required this.onToggle,
    required this.onTap,
    required this.onDelete,
  });

  Color _priorityColor(TaskPriority p) {
    switch (p) {
      case TaskPriority.high:
        return const Color(0xFFE11D48);
      case TaskPriority.medium:
        return const Color(0xFFD97706);
      case TaskPriority.low:
        return const Color(0xFF0D9488);
    }
  }

  IconData _typeIcon(TaskType t) {
    switch (goalType) {
      case GoalCategory.fitness:
        switch (t) {
          case TaskType.revise:
            return Icons.self_improvement_rounded;
          case TaskType.learn:
            return Icons.spa_rounded;
          case TaskType.practice:
            return Icons.fitness_center_rounded;
          case TaskType.build:
            return Icons.directions_run_rounded;
          case TaskType.github:
            return Icons.note_alt_outlined;
          case TaskType.custom:
            return Icons.task_alt_rounded;
        }
      case GoalCategory.language:
        switch (t) {
          case TaskType.revise:
            return Icons.style_rounded;
          case TaskType.learn:
            return Icons.headphones_rounded;
          case TaskType.practice:
            return Icons.record_voice_over_rounded;
          case TaskType.build:
            return Icons.edit_note_rounded;
          case TaskType.github:
            return Icons.menu_book_rounded;
          case TaskType.custom:
            return Icons.task_alt_rounded;
        }
      case GoalCategory.communication:
        switch (t) {
          case TaskType.revise:
            return Icons.graphic_eq_rounded;
          case TaskType.learn:
            return Icons.lightbulb_outline_rounded;
          case TaskType.practice:
            return Icons.mic_rounded;
          case TaskType.build:
            return Icons.edit_note_rounded;
          case TaskType.github:
            return Icons.videocam_outlined;
          case TaskType.custom:
            return Icons.task_alt_rounded;
        }
      case GoalCategory.coding:
        switch (t) {
          case TaskType.revise:
            return Icons.replay_rounded;
          case TaskType.learn:
            return Icons.menu_book_rounded;
          case TaskType.practice:
            return Icons.code_rounded;
          case TaskType.build:
            return Icons.rocket_launch_rounded;
          case TaskType.github:
            return Icons.cloud_upload_outlined;
          case TaskType.custom:
            return Icons.task_alt_rounded;
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final pColor = _priorityColor(task.priority);

    return Dismissible(
      key: ValueKey(task.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: Colors.redAccent.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.delete_outline, color: Colors.white),
            SizedBox(width: 6),
            Text(
              'Delete',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
      onDismissed: (_) => onDelete(),
      child: Card(
        margin: const EdgeInsets.only(bottom: 10),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Checkbox(
                  value: task.isCompleted,
                  onChanged: (_) => onToggle(),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            _typeIcon(task.type),
                            size: 15,
                            color: task.isMiniProject
                                ? scheme.secondary
                                : scheme.primary,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              task.title,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                decoration: task.isCompleted
                                    ? TextDecoration.lineThrough
                                    : null,
                                color: task.isCompleted
                                    ? scheme.onSurface.withValues(alpha: 0.5)
                                    : scheme.onSurface,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (task.description.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          task.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: scheme.onSurface.withValues(alpha: 0.65),
                          ),
                        ),
                      ],
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          _Badge(
                            label: '${task.durationMinutes} min',
                            color: scheme.primary,
                            icon: Icons.schedule_rounded,
                          ),
                          _Badge(
                            label: task.category,
                            color: scheme.primary.withValues(alpha: 0.85),
                          ),
                          _Badge(
                            label: task.priority.label,
                            color: pColor,
                          ),
                          if (task.isMiniProject)
                            _Badge(
                              label: 'Mini-Project',
                              color: scheme.secondary,
                              icon: Icons.star_rounded,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color color;
  final IconData? icon;

  const _Badge({required this.label, required this.color, this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
