import 'goal_profile.dart';
import 'task_item.dart';

/// Represents a single saved goal track (e.g., German, Python Coding, Fitness)
/// so users can maintain and switch between multiple goals without losing progress.
class GoalPlan {
  final String id;
  final GoalProfile profile;
  final List<TaskItem> tasks;

  const GoalPlan({
    required this.id,
    required this.profile,
    required this.tasks,
  });

  GoalPlan copyWith({
    String? id,
    GoalProfile? profile,
    List<TaskItem>? tasks,
  }) {
    return GoalPlan(
      id: id ?? this.id,
      profile: profile ?? this.profile,
      tasks: tasks ?? this.tasks,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'profile': profile.toJson(),
        'tasks': tasks.map((t) => t.toJson()).toList(),
      };

  factory GoalPlan.fromJson(Map<String, dynamic> json) {
    final profileJson = json['profile'] as Map<String, dynamic>? ?? {};
    final tasksJson = json['tasks'] as List<dynamic>? ?? [];
    return GoalPlan(
      id: json['id'] as String? ??
          'plan_${DateTime.now().microsecondsSinceEpoch}',
      profile: GoalProfile.fromJson(profileJson),
      tasks: tasksJson
          .map((e) => TaskItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
