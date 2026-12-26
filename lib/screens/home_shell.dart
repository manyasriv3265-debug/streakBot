import 'package:flutter/material.dart';
import '../models/goal_plan.dart';
import '../models/goal_profile.dart';
import '../models/smart_notification.dart';
import '../models/task_item.dart';
import '../services/notification_service.dart';
import '../services/routine_generator.dart';
import '../services/storage_service.dart';
import '../services/streak_service.dart';
import '../widgets/add_edit_task_sheet.dart';
import 'analytics_screen.dart';
import 'notifications_screen.dart';
import 'onboarding_screen.dart';
import 'roadmap_screen.dart';
import 'today_screen.dart';

class HomeShell extends StatefulWidget {
  final List<GoalPlan> initialPlans;
  final String initialActivePlanId;
  final Map<String, int> initialHistory;
  final List<SmartNotification> initialNotifications;
  final int initialStreak;
  final int initialBestStreak;
  final int initialFreezes;
  final String initialLastDate;
  final int initialTotalDone;
  final StorageService storage;
  final ValueChanged<GoalProfile> onProfileChanged;

  const HomeShell({
    super.key,
    required this.initialPlans,
    required this.initialActivePlanId,
    required this.initialHistory,
    required this.initialNotifications,
    required this.initialStreak,
    required this.initialBestStreak,
    required this.initialFreezes,
    required this.initialLastDate,
    required this.initialTotalDone,
    required this.storage,
    required this.onProfileChanged,
  });

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tabIndex = 0;

  late List<GoalPlan> _plans;
  late String _activePlanId;
  late Map<String, int> _history;
  late List<SmartNotification> _notifications;
  late int _streak;
  late int _bestStreak;
  late int _freezes;
  late String _lastDate;
  late int _totalDone;

  GoalPlan get _activePlan {
    return _plans.firstWhere(
      (p) => p.id == _activePlanId,
      orElse: () => _plans.first,
    );
  }

  GoalProfile get _profile => _activePlan.profile;
  List<TaskItem> get _tasks => _activePlan.tasks;

  @override
  void initState() {
    super.initState();
    _plans = List<GoalPlan>.from(widget.initialPlans);
    _activePlanId = widget.initialActivePlanId;
    _history = Map<String, int>.from(widget.initialHistory);
    _notifications = List<SmartNotification>.from(widget.initialNotifications);
    _streak = widget.initialStreak;
    _bestStreak = widget.initialBestStreak;
    _freezes = widget.initialFreezes;
    _lastDate = widget.initialLastDate;
    _totalDone = widget.initialTotalDone;

    if (_notifications.isEmpty && _profile.morningBriefEnabled) {
      _notifications.insert(
        0,
        NotificationService.morningBrief(_profile, _tasks),
      );
      widget.storage.saveNotifications(_notifications);
    }
  }

  void _persistPlans() {
    widget.storage.savePlans(_plans);
    widget.storage.saveActivePlanId(_activePlanId);
    widget.storage.saveProfile(_profile);
    widget.storage.saveTasks(_tasks);
  }

  void _replaceActivePlan(GoalPlan updated) {
    final idx = _plans.indexWhere((p) => p.id == updated.id);
    if (idx == -1) return;
    _plans[idx] = updated;
    _persistPlans();
  }

  void _showToast(String title, String body) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        duration: const Duration(seconds: 4),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 2),
            Text(body, style: const TextStyle(fontSize: 12.5)),
          ],
        ),
      ),
    );
  }

  void _pushNotification(SmartNotification alert, {bool toast = true}) {
    setState(() {
      _notifications.insert(0, alert);
    });
    widget.storage.saveNotifications(_notifications);
    if (toast) {
      _showToast(alert.title, alert.body);
    }
  }

  void _updateProfile(GoalProfile updated) {
    setState(() {
      _replaceActivePlan(_activePlan.copyWith(profile: updated));
    });
    widget.onProfileChanged(updated);
  }

  void _selectPlan(String planId) {
    if (planId == _activePlanId) return;
    setState(() {
      _activePlanId = planId;
    });
    _persistPlans();
    widget.onProfileChanged(_profile);
  }

  void _saveStreak() {
    widget.storage.saveStreakData(
      streak: _streak,
      bestStreak: _bestStreak,
      freezes: _freezes,
      lastDate: _lastDate,
      totalDone: _totalDone,
    );
  }

  void _toggleTask(TaskItem task) {
    final tasks = List<TaskItem>.from(_tasks);
    final idx = tasks.indexWhere((t) => t.id == task.id);
    if (idx == -1) return;

    final nextCompleted = !task.isCompleted;
    final todayKey = StreakService.formatDayKey(DateTime.now());

    tasks[idx] = task.copyWith(isCompleted: nextCompleted);
    setState(() {
      _replaceActivePlan(_activePlan.copyWith(tasks: tasks));
      final currentCount = _history[todayKey] ?? 0;
      if (nextCompleted) {
        _history[todayKey] = currentCount + 1;
        _totalDone += 1;
      } else {
        _history[todayKey] = (currentCount - 1).clamp(0, 999);
        _totalDone = (_totalDone - 1).clamp(0, 999999);
      }
    });

    widget.storage.saveHistory(_history);
    _saveStreak();

    final allDone = tasks.isNotEmpty && tasks.every((t) => t.isCompleted);
    if (nextCompleted && allDone && _lastDate != todayKey) {
      _lockInStreak();
    }
  }

  Future<void> _openAddEditSheet({TaskItem? existing}) async {
    final result = await showModalBottomSheet<TaskItem>(
      context: context,
      isScrollControlled: true,
      showDragHandle: false,
      builder: (_) => AddEditTaskSheet(
        profile: _profile,
        existing: existing,
      ),
    );
    if (result == null) return;

    final tasks = List<TaskItem>.from(_tasks);
    if (existing == null) {
      tasks.add(result);
    } else {
      final idx = tasks.indexWhere((t) => t.id == existing.id);
      if (idx != -1) tasks[idx] = result;
    }

    setState(() {
      _replaceActivePlan(_activePlan.copyWith(tasks: tasks));
    });
  }

  void _deleteTask(TaskItem task) {
    final tasks = List<TaskItem>.from(_tasks);
    final removedIndex = tasks.indexWhere((t) => t.id == task.id);
    if (removedIndex == -1) return;

    tasks.removeAt(removedIndex);
    setState(() {
      _replaceActivePlan(_activePlan.copyWith(tasks: tasks));
    });

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 8),
        showCloseIcon: true,
        content: Text('Removed "${task.title}"'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            final restored = List<TaskItem>.from(_tasks);
            restored.insert(removedIndex.clamp(0, restored.length), task);
            setState(() {
              _replaceActivePlan(_activePlan.copyWith(tasks: restored));
            });
          },
        ),
      ),
    );
  }

  void _lockInStreak() {
    final result = StreakService.incrementToday(
      currentStreak: _streak,
      bestStreak: _bestStreak,
      streakFreezes: _freezes,
      lastDate: _lastDate,
    );

    if (result == null) {
      _showToast(
        'Already Logged Today',
        'Come back tomorrow to grow your $_streak-day streak!',
      );
      return;
    }

    setState(() {
      _streak = result.currentStreak;
      _bestStreak = result.bestStreak;
      _freezes = result.streakFreezes;
      _lastDate = result.lastDate;
    });
    _saveStreak();

    if (_profile.adaptiveNudgeEnabled && StreakService.isMilestone(_streak)) {
      _pushNotification(NotificationService.milestone(_streak));
    } else {
      _showToast(
        '🔥 Day $_streak Locked In!',
        'Consistency beats intensity. See you tomorrow!',
      );
    }
  }

  Future<void> _confirmRegenerateRoutine() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Rebuild daily routine?'),
        content: Text(
          'This will replace today\'s task list for ${_profile.focusTrack} with a fresh Week ${_profile.currentWeek} routine (${_profile.dailyMinutes} min).',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Rebuild'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    final fresh = RoutineGenerator.generateDailyRoutine(_profile);
    setState(() {
      _replaceActivePlan(_activePlan.copyWith(tasks: fresh));
    });
    if (_profile.morningBriefEnabled) {
      _pushNotification(NotificationService.morningBrief(_profile, fresh));
    }
  }

  void _setWeek(int week) {
    final clamped = week.clamp(1, 4);
    final updated = _profile.copyWith(currentWeek: clamped);
    final fresh = RoutineGenerator.generateDailyRoutine(updated);
    setState(() {
      _replaceActivePlan(
        _activePlan.copyWith(profile: updated, tasks: fresh),
      );
      _tabIndex = 0;
    });
    widget.onProfileChanged(updated);

    final milestone = RoutineGenerator.roadmapFor(updated)[clamped - 1];
    _pushNotification(
      NotificationService.levelUp(
        newWeek: clamped,
        focusTrack: updated.focusTrack,
        miniProjectTitle: milestone.miniProjectTitle,
      ),
    );
  }

  void _openEditActiveGoal() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (ctx) => OnboardingScreen(
          initialProfile: _profile,
          title: 'Edit ${_profile.focusTrack} Goal',
          submitLabel: 'Save & Rebuild Routine',
          onComplete: (updated) {
            final fresh = RoutineGenerator.generateDailyRoutine(updated);
            setState(() {
              _replaceActivePlan(
                _activePlan.copyWith(profile: updated, tasks: fresh),
              );
              _tabIndex = 0;
            });
            widget.onProfileChanged(updated);
            _pushNotification(NotificationService.morningBrief(updated, fresh));
            Navigator.of(ctx).pop();
          },
        ),
      ),
    );
  }

  void _openAddNewGoal() {
    final starter = _profile.copyWith(
      goalType: _profile.goalType == GoalCategory.coding
          ? GoalCategory.language
          : GoalCategory.coding,
      focusTrack: _profile.goalType == GoalCategory.coding
          ? 'German'
          : 'Python',
      currentWeek: 1,
    );

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (ctx) => OnboardingScreen(
          initialProfile: starter,
          title: 'Add Another Goal',
          submitLabel: 'Add Goal to StreakBot',
          onComplete: (createdProfile) {
            final freshTasks =
                RoutineGenerator.generateDailyRoutine(createdProfile);
            final newPlan = GoalPlan(
              id: 'plan_${DateTime.now().microsecondsSinceEpoch}',
              profile: createdProfile,
              tasks: freshTasks,
            );
            setState(() {
              _plans.add(newPlan);
              _activePlanId = newPlan.id;
              _tabIndex = 0;
            });
            _persistPlans();
            widget.onProfileChanged(createdProfile);
            _pushNotification(
              NotificationService.morningBrief(createdProfile, freshTasks),
            );
            Navigator.of(ctx).pop();
          },
        ),
      ),
    );
  }

  void _sendDemoNudge(NotificationKind kind) {
    final pending = _tasks.where((t) => !t.isCompleted).length;
    switch (kind) {
      case NotificationKind.morningBrief:
        _pushNotification(NotificationService.morningBrief(_profile, _tasks));
        break;
      case NotificationKind.streakRisk:
        _pushNotification(NotificationService.streakAtRisk(_streak, pending));
        break;
      default:
        _pushNotification(NotificationService.smartNudge(_profile));
    }
  }

  void _markAllRead() {
    setState(() {
      _notifications =
          _notifications.map((n) => n.copyWith(isRead: true)).toList();
    });
    widget.storage.saveNotifications(_notifications);
  }

  @override
  Widget build(BuildContext context) {
    final todayKey = StreakService.formatDayKey(DateTime.now());
    final completedToday = _lastDate == todayKey;
    final unreadCount = _notifications.where((n) => !n.isRead).length;

    final titles = [
      'StreakBot',
      'Roadmap',
      'Analytics',
      'Smart Alerts',
    ];

    final pages = [
      TodayScreen(
        plans: _plans,
        activePlanId: _activePlanId,
        profile: _profile,
        tasks: _tasks,
        streak: _streak,
        streakFreezes: _freezes,
        completedToday: completedToday,
        onSelectPlan: _selectPlan,
        onAddNewGoal: _openAddNewGoal,
        onToggleTask: _toggleTask,
        onEditTask: (t) => _openAddEditSheet(existing: t),
        onDeleteTask: _deleteTask,
        onAddTask: () => _openAddEditSheet(),
        onLockInStreak: _lockInStreak,
        onRegenerateRoutine: _confirmRegenerateRoutine,
        onEditActiveGoal: _openEditActiveGoal,
      ),
      RoadmapScreen(
        profile: _profile,
        onAdvanceWeek: () => _setWeek(_profile.currentWeek + 1),
        onJumpToWeek: _setWeek,
      ),
      AnalyticsScreen(
        streak: _streak,
        bestStreak: _bestStreak,
        totalDone: _totalDone,
        streakFreezes: _freezes,
        history: _history,
        tasks: _tasks,
      ),
      NotificationsScreen(
        profile: _profile,
        notifications: _notifications,
        onUpdateProfile: _updateProfile,
        onMarkAllRead: _markAllRead,
        onSendDemoNudge: _sendDemoNudge,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          titles[_tabIndex],
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            tooltip: _profile.isDarkMode
                ? 'Switch to Mint Light mode'
                : 'Switch to Emerald Dark mode',
            onPressed: () => _updateProfile(
              _profile.copyWith(isDarkMode: !_profile.isDarkMode),
            ),
            icon: Icon(
              _profile.isDarkMode
                  ? Icons.light_mode_rounded
                  : Icons.dark_mode_rounded,
            ),
          ),
          IconButton(
            tooltip: 'Smart Alerts',
            onPressed: () => setState(() => _tabIndex = 3),
            icon: Badge(
              isLabelVisible: unreadCount > 0,
              label: Text('$unreadCount'),
              child: const Icon(Icons.notifications_outlined),
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: IndexedStack(
        index: _tabIndex,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.today_outlined),
            selectedIcon: Icon(Icons.today_rounded),
            label: 'Today',
          ),
          const NavigationDestination(
            icon: Icon(Icons.route_outlined),
            selectedIcon: Icon(Icons.route_rounded),
            label: 'Roadmap',
          ),
          const NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart_rounded),
            label: 'Analytics',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: unreadCount > 0,
              label: Text('$unreadCount'),
              child: const Icon(Icons.notifications_outlined),
            ),
            selectedIcon: const Icon(Icons.notifications_rounded),
            label: 'Alerts',
          ),
        ],
      ),
    );
  }
}
