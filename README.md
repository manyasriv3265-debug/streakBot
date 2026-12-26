# StreakBot v2 — Turning Big Goals Into Daily Success

A Flutter (Dart) productivity and habit-building app designed to bridge the **Goal-Action Gap**: converting ambitious goals (Coding, Language Fluency, Fitness, Communication) into achievable, time-boxed daily micro-tasks with adaptive weekly progression and a smart consistency engine.

## Key Features
- **3-Step Goal Setup Wizard:** Choose your goal category, preferred track (e.g., Python / Java), skill level (Beginner / Intermediate), daily time budget (30 / 45 / 60 / 90 min), and reminder time — with a live preview of your Day 1 routine.
- **Smart Daily Routine Generator (`RoutineGenerator`):** Breaks goals into exact time-boxed tasks that sum to your daily schedule (e.g., 1-hour Coding Day 1: 15 min syntax, 20 min core concept, 15 min problems, 10 min write/test/GitHub).
- **Adaptive Weekly Growth & Mini-Projects:** Automatically scales difficulty week by week and unlocks hands-on mini-projects (*Calculator App*, *Student Management System*, *Basic Automation Script*).
- **Calendar-Day Streak Engine (`StreakService`):** Uses normalized midnight dates (avoiding 24-hour bugs), tracks **Best Streak**, rewards **Streak Freezes** every 7 days, and protects streaks if 1 day is missed.
- **Smart Consistency & Notification Center (`NotificationService`):** Context-aware *Morning Routine Brief*, *Streak-at-Risk Guard*, *Milestone Celebrations*, *Adaptive Level-Up Alerts*, plus live demo triggers.
- **Visual Analytics:** Custom `ProgressRing` (`CustomPainter`), **70-day GitHub-style Activity Heatmap**, KPI cards, and per-category progress bars.
- **Modern UX:** Mint Light & Emerald Dark theme toggle, tap-to-edit tasks, priority badges, status/category filters, and swipe-to-delete with **Undo**.

## Project Structure
```text
lib/
├── main.dart                     # Entry point & app bootstrap
├── models/
│   ├── goal_profile.dart         # GoalCategory, SkillLevel, GoalProfile
│   ├── task_item.dart            # TaskItem, TaskPriority, TaskType
│   └── smart_notification.dart   # SmartNotification & NotificationKind
├── services/
│   ├── routine_generator.dart    # Time-boxed routine & weekly roadmap engine
│   ├── streak_service.dart       # Calendar-day streak & freeze logic
│   ├── storage_service.dart      # SharedPreferences repository layer
│   └── notification_service.dart # Smart alert & nudge generator
├── theme/
│   └── app_theme.dart            # Mint Light & Emerald Dark Material 3 themes
├── widgets/
│   ├── activity_heatmap.dart     # 70-day consistency heatmap
│   ├── progress_ring.dart        # CustomPainter segmented ring
│   ├── task_card.dart            # Task card with badges & swipe-to-delete
│   └── add_edit_task_sheet.dart  # Modal bottom sheet for add/edit
└── screens/
    ├── onboarding_screen.dart    # 3-step Goal Setup wizard
    ├── home_shell.dart           # Navigation shell & state coordinator
    ├── today_screen.dart         # Daily action dashboard
    ├── roadmap_screen.dart       # Weekly growth & mini-projects
    ├── analytics_screen.dart     # Streaks, heatmap & category stats
    └── notifications_screen.dart # Smart alerts hub & live demo triggers
```

## Tech Stack
- **Framework:** Flutter (Dart `^3.11.0`, Material 3)
- **Persistence:** `shared_preferences` (offline-first local repository)
- **Custom Graphics:** `CustomPainter` (segmented progress ring) & custom heatmap grid
- **Architecture:** Separation of concerns (`models` / `services` / `screens` / `widgets` / `theme`)

## How to Run
```bash
flutter clean
flutter pub get
flutter run -d chrome
```

## Future Roadmap (v3)
- Firebase Auth & Firestore cloud sync across devices
- Native background push notifications via `flutter_local_notifications` & FCM
- AI-powered dynamic task adaptation based on completion velocity

## Developer
**Manya Srivastava**
