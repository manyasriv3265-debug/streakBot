import 'package:flutter/material.dart';
import 'models/goal_plan.dart';
import 'models/goal_profile.dart';
import 'models/smart_notification.dart';
import 'screens/home_shell.dart';
import 'screens/onboarding_screen.dart';
import 'services/notification_service.dart';
import 'services/routine_generator.dart';
import 'services/storage_service.dart';
import 'services/streak_service.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const StreakBotApp());
}

class StreakBotApp extends StatefulWidget {
  const StreakBotApp({super.key});

  @override
  State<StreakBotApp> createState() => _StreakBotAppState();
}

class _StreakBotAppState extends State<StreakBotApp> {
  final StorageService _storage = StorageService();
  bool _loading = true;

  List<GoalPlan> _plans = [];
  String _activePlanId = '';
  GoalProfile _profile = const GoalProfile();
  Map<String, int> _history = {};
  List<SmartNotification> _notifications = [];
  int _streak = 0;
  int _bestStreak = 0;
  int _freezes = 1;
  String _lastDate = '';
  int _totalDone = 0;

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    final plans = await _storage.loadPlans();
    final savedActiveId = await _storage.loadActivePlanId();
    final history = await _storage.loadHistory();
    final notifications = await _storage.loadNotifications();
    final streakData = await _storage.loadStreakData();

    final evaluated = StreakService.evaluateOnLoad(
      currentStreak: streakData['streak'] as int,
      bestStreak: streakData['bestStreak'] as int,
      streakFreezes: streakData['freezes'] as int,
      lastDate: streakData['lastDate'] as String,
    );

    if (evaluated.usedFreeze) {
      notifications.insert(
        0,
        NotificationService.streakFreezeUsed(evaluated.streakFreezes),
      );
      await _storage.saveNotifications(notifications);
    }

    if (evaluated.wasReset || evaluated.usedFreeze) {
      await _storage.saveStreakData(
        streak: evaluated.currentStreak,
        bestStreak: evaluated.bestStreak,
        freezes: evaluated.streakFreezes,
        lastDate: evaluated.lastDate,
        totalDone: streakData['totalDone'] as int,
      );
    }

    GoalProfile activeProfile = const GoalProfile();
    String activeId = '';
    if (plans.isNotEmpty) {
      final matched = plans.firstWhere(
        (p) => p.id == savedActiveId,
        orElse: () => plans.first,
      );
      activeId = matched.id;
      activeProfile = matched.profile;
    }

    if (!mounted) return;
    setState(() {
      _plans = plans;
      _activePlanId = activeId;
      _profile = activeProfile;
      _history = history;
      _notifications = notifications;
      _streak = evaluated.currentStreak;
      _bestStreak = evaluated.bestStreak;
      _freezes = evaluated.streakFreezes;
      _lastDate = evaluated.lastDate;
      _totalDone = streakData['totalDone'] as int;
      _loading = false;
    });
  }

  void _completeOnboarding(GoalProfile updated) async {
    final generated = RoutineGenerator.generateDailyRoutine(updated);
    final brief = NotificationService.morningBrief(updated, generated);
    final nextAlerts = [brief, ..._notifications];
    final newPlan = GoalPlan(
      id: 'plan_${DateTime.now().microsecondsSinceEpoch}',
      profile: updated,
      tasks: generated,
    );

    await _storage.savePlans([newPlan]);
    await _storage.saveActivePlanId(newPlan.id);
    await _storage.saveProfile(updated);
    await _storage.saveTasks(generated);
    await _storage.saveNotifications(nextAlerts);

    if (!mounted) return;
    setState(() {
      _plans = [newPlan];
      _activePlanId = newPlan.id;
      _profile = updated;
      _notifications = nextAlerts;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'StreakBot',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: _profile.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: _loading
          ? const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            )
          : _plans.isNotEmpty
              ? HomeShell(
                  initialPlans: _plans,
                  initialActivePlanId: _activePlanId,
                  initialHistory: _history,
                  initialNotifications: _notifications,
                  initialStreak: _streak,
                  initialBestStreak: _bestStreak,
                  initialFreezes: _freezes,
                  initialLastDate: _lastDate,
                  initialTotalDone: _totalDone,
                  storage: _storage,
                  onProfileChanged: (p) => setState(() => _profile = p),
                )
              : OnboardingScreen(
                  initialProfile: _profile,
                  onComplete: _completeOnboarding,
                ),
    );
  }
}
