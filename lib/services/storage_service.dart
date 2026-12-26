import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/goal_plan.dart';
import '../models/goal_profile.dart';
import '../models/smart_notification.dart';
import '../models/task_item.dart';

/// Repository-style wrapper around SharedPreferences so UI widgets
/// never touch raw storage keys or JSON parsing directly.
class StorageService {
  static const String _kProfile = 'v2_profile';
  static const String _kTasks = 'v2_tasks';
  static const String _kPlans = 'v3_goal_plans';
  static const String _kActivePlanId = 'v3_active_plan_id';
  static const String _kHistory = 'v2_history';
  static const String _kNotifications = 'v2_notifications';
  static const String _kStreak = 'streak';
  static const String _kBestStreak = 'v2_best_streak';
  static const String _kFreezes = 'v2_streak_freezes';
  static const String _kLastDate = 'lastDate';
  static const String _kTotalDone = 'v2_total_completed';

  Future<GoalProfile> loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kProfile);
    if (raw == null || raw.isEmpty) return const GoalProfile();
    try {
      return GoalProfile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return const GoalProfile();
    }
  }

  Future<void> saveProfile(GoalProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kProfile, jsonEncode(profile.toJson()));
  }

  Future<List<GoalPlan>> loadPlans() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kPlans);
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw) as List<dynamic>;
        return decoded
            .map((e) => GoalPlan.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {}
    }

    // Seamless migration from v2 single-goal storage
    final profile = await loadProfile();
    final tasks = await loadTasks();
    if (profile.hasCompletedOnboarding) {
      return [
        GoalPlan(
          id: 'plan_migrated_1',
          profile: profile,
          tasks: tasks,
        ),
      ];
    }
    return [];
  }

  Future<void> savePlans(List<GoalPlan> plans) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(plans.map((p) => p.toJson()).toList());
    await prefs.setString(_kPlans, encoded);
  }

  Future<String?> loadActivePlanId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kActivePlanId);
  }

  Future<void> saveActivePlanId(String id) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kActivePlanId, id);
  }

  Future<List<TaskItem>> loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kTasks);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((e) => TaskItem.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveTasks(List<TaskItem> tasks) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(tasks.map((t) => t.toJson()).toList());
    await prefs.setString(_kTasks, encoded);
  }

  Future<Map<String, int>> loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kHistory);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded.map((k, v) => MapEntry(k, (v as num).toInt()));
    } catch (_) {
      return {};
    }
  }

  Future<void> saveHistory(Map<String, int> history) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kHistory, jsonEncode(history));
  }

  Future<List<SmartNotification>> loadNotifications() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kNotifications);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((e) => SmartNotification.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveNotifications(List<SmartNotification> items) async {
    final prefs = await SharedPreferences.getInstance();
    final capped = items.take(30).toList();
    final encoded = jsonEncode(capped.map((n) => n.toJson()).toList());
    await prefs.setString(_kNotifications, encoded);
  }

  Future<Map<String, dynamic>> loadStreakData() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'streak': prefs.getInt(_kStreak) ?? 0,
      'bestStreak': prefs.getInt(_kBestStreak) ?? 0,
      'freezes': prefs.getInt(_kFreezes) ?? 1,
      'lastDate': prefs.getString(_kLastDate) ?? '',
      'totalDone': prefs.getInt(_kTotalDone) ?? 0,
    };
  }

  Future<void> saveStreakData({
    required int streak,
    required int bestStreak,
    required int freezes,
    required String lastDate,
    required int totalDone,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kStreak, streak);
    await prefs.setInt(_kBestStreak, bestStreak);
    await prefs.setInt(_kFreezes, freezes);
    await prefs.setString(_kLastDate, lastDate);
    await prefs.setInt(_kTotalDone, totalDone);
  }
}
