import 'goal_profile.dart';

enum TaskPriority { low, medium, high }

enum TaskType { revise, learn, practice, build, github, custom }

extension TaskPriorityExt on TaskPriority {
  String get label {
    switch (this) {
      case TaskPriority.low:
        return 'Low';
      case TaskPriority.medium:
        return 'Medium';
      case TaskPriority.high:
        return 'High';
    }
  }
}

extension TaskTypeExt on TaskType {
  String get label {
    switch (this) {
      case TaskType.revise:
        return 'Revise';
      case TaskType.learn:
        return 'Learn';
      case TaskType.practice:
        return 'Practice';
      case TaskType.build:
        return 'Build';
      case TaskType.github:
        return 'GitHub';
      case TaskType.custom:
        return 'Custom';
    }
  }

  /// Domain-specific label so Fitness never shows "GitHub" or "Build".
  String labelForGoal(GoalCategory goal) {
    switch (goal) {
      case GoalCategory.coding:
        return label;
      case GoalCategory.language:
        switch (this) {
          case TaskType.revise:
            return 'Vocab';
          case TaskType.learn:
            return 'Listen';
          case TaskType.practice:
            return 'Speak';
          case TaskType.build:
            return 'Write';
          case TaskType.github:
            return 'Notes';
          case TaskType.custom:
            return 'Custom';
        }
      case GoalCategory.fitness:
        switch (this) {
          case TaskType.revise:
            return 'Warmup';
          case TaskType.learn:
            return 'Recovery';
          case TaskType.practice:
            return 'Workout';
          case TaskType.build:
            return 'Cardio';
          case TaskType.github:
            return 'Log';
          case TaskType.custom:
            return 'Custom';
        }
      case GoalCategory.communication:
        switch (this) {
          case TaskType.revise:
            return 'Warmup';
          case TaskType.learn:
            return 'Framework';
          case TaskType.practice:
            return 'Drill';
          case TaskType.build:
            return 'Draft';
          case TaskType.github:
            return 'Record';
          case TaskType.custom:
            return 'Custom';
        }
    }
  }

  static List<TaskType> availableForGoal(GoalCategory goal) {
    switch (goal) {
      case GoalCategory.coding:
        return [
          TaskType.revise,
          TaskType.learn,
          TaskType.practice,
          TaskType.build,
          TaskType.github,
          TaskType.custom,
        ];
      case GoalCategory.language:
        return [
          TaskType.revise,
          TaskType.learn,
          TaskType.practice,
          TaskType.build,
          TaskType.custom,
        ];
      case GoalCategory.fitness:
        return [
          TaskType.revise,
          TaskType.practice,
          TaskType.build,
          TaskType.learn,
          TaskType.custom,
        ];
      case GoalCategory.communication:
        return [
          TaskType.revise,
          TaskType.learn,
          TaskType.practice,
          TaskType.build,
          TaskType.custom,
        ];
    }
  }
}

class TaskItem {
  final String id;
  final String title;
  final String description;
  final String category;
  final int durationMinutes;
  final TaskPriority priority;
  final TaskType type;
  final bool isCompleted;
  final bool isFromRoutine;
  final bool isMiniProject;
  final int weekNumber;

  const TaskItem({
    required this.id,
    required this.title,
    this.description = '',
    required this.category,
    this.durationMinutes = 15,
    this.priority = TaskPriority.medium,
    this.type = TaskType.custom,
    this.isCompleted = false,
    this.isFromRoutine = false,
    this.isMiniProject = false,
    this.weekNumber = 1,
  });

  TaskItem copyWith({
    String? id,
    String? title,
    String? description,
    String? category,
    int? durationMinutes,
    TaskPriority? priority,
    TaskType? type,
    bool? isCompleted,
    bool? isFromRoutine,
    bool? isMiniProject,
    int? weekNumber,
  }) {
    return TaskItem(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      priority: priority ?? this.priority,
      type: type ?? this.type,
      isCompleted: isCompleted ?? this.isCompleted,
      isFromRoutine: isFromRoutine ?? this.isFromRoutine,
      isMiniProject: isMiniProject ?? this.isMiniProject,
      weekNumber: weekNumber ?? this.weekNumber,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'category': category,
        'durationMinutes': durationMinutes,
        'priority': priority.name,
        'type': type.name,
        'isCompleted': isCompleted,
        'isFromRoutine': isFromRoutine,
        'isMiniProject': isMiniProject,
        'weekNumber': weekNumber,
      };

  factory TaskItem.fromJson(Map<String, dynamic> json) {
    final pName = json['priority'] as String? ?? 'medium';
    final tName = json['type'] as String? ?? 'custom';
    return TaskItem(
      id: json['id'] as String? ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      category: json['category'] as String? ?? 'Coding',
      durationMinutes: json['durationMinutes'] as int? ?? 15,
      priority: TaskPriority.values.firstWhere(
        (e) => e.name == pName,
        orElse: () => TaskPriority.medium,
      ),
      type: TaskType.values.firstWhere(
        (e) => e.name == tName,
        orElse: () => TaskType.custom,
      ),
      isCompleted: json['isCompleted'] as bool? ?? false,
      isFromRoutine: json['isFromRoutine'] as bool? ?? false,
      isMiniProject: json['isMiniProject'] as bool? ?? false,
      weekNumber: json['weekNumber'] as int? ?? 1,
    );
  }
}
