enum GoalCategory { coding, language, fitness, communication }

enum SkillLevel { beginner, intermediate }

extension GoalCategoryExt on GoalCategory {
  String get label {
    switch (this) {
      case GoalCategory.coding:
        return 'Coding';
      case GoalCategory.language:
        return 'Language';
      case GoalCategory.fitness:
        return 'Fitness';
      case GoalCategory.communication:
        return 'Communication';
    }
  }

  String get subtitle {
    switch (this) {
      case GoalCategory.coding:
        return 'Daily problem-solving, code & mini-projects';
      case GoalCategory.language:
        return 'Vocab, listening, speaking & writing';
      case GoalCategory.fitness:
        return 'Consistent workouts, mobility & recovery';
      case GoalCategory.communication:
        return 'Speaking drills, clarity & storytelling';
    }
  }

  List<String> get focusOptions {
    switch (this) {
      case GoalCategory.coding:
        return ['Python', 'Java', 'DSA'];
      case GoalCategory.language:
        return ['German', 'Spanish', 'English'];
      case GoalCategory.fitness:
        return ['Home Workout', 'Strength & Cardio', 'Jogging & Mobility'];
      case GoalCategory.communication:
        return ['Public Speaking', 'Interview Prep'];
    }
  }

  List<String> get taskCategories {
    switch (this) {
      case GoalCategory.coding:
        return ['Coding', 'DSA', 'GitHub', 'Projects', 'Study'];
      case GoalCategory.language:
        return ['Vocab', 'Listening', 'Speaking', 'Writing', 'Grammar'];
      case GoalCategory.fitness:
        return ['Fitness', 'Cardio', 'Strength', 'Mobility', 'Recovery'];
      case GoalCategory.communication:
        return ['Speaking', 'Storytelling', 'Interviews', 'Writing', 'Listening'];
    }
  }

  String get defaultTaskCategory => taskCategories.first;

  String taskTitleHint(String focusTrack) {
    switch (this) {
      case GoalCategory.coding:
        return focusTrack == 'DSA'
            ? 'e.g., Solve 2 array problems & analyze complexity'
            : 'e.g., Solve 2 array problems in $focusTrack';
      case GoalCategory.language:
        return 'e.g., Learn 10 new $focusTrack words & say them aloud';
      case GoalCategory.fitness:
        return 'e.g., 20-min brisk jog or 3×15 squats';
      case GoalCategory.communication:
        return 'e.g., Record a 2-min $focusTrack practice answer';
    }
  }

  String taskNoteHint() {
    switch (this) {
      case GoalCategory.coding:
        return 'Focus on writing, debugging & testing real code';
      case GoalCategory.language:
        return 'Use new words in natural sentences or audio shadowing';
      case GoalCategory.fitness:
        return 'Log sets, reps, pace, or post-workout energy';
      case GoalCategory.communication:
        return 'Note pacing, clarity, and filler words to trim';
    }
  }
}

extension SkillLevelExt on SkillLevel {
  String get label {
    switch (this) {
      case SkillLevel.beginner:
        return 'Beginner';
      case SkillLevel.intermediate:
        return 'Intermediate';
    }
  }
}

class GoalProfile {
  final GoalCategory goalType;
  final String focusTrack;
  final SkillLevel level;
  final int dailyMinutes;
  final int currentWeek;
  final int reminderHour;
  final int reminderMinute;
  final bool morningBriefEnabled;
  final bool streakAlertsEnabled;
  final bool adaptiveNudgeEnabled;
  final bool isDarkMode;
  final bool hasCompletedOnboarding;

  const GoalProfile({
    this.goalType = GoalCategory.coding,
    this.focusTrack = 'Python',
    this.level = SkillLevel.beginner,
    this.dailyMinutes = 60,
    this.currentWeek = 1,
    this.reminderHour = 8,
    this.reminderMinute = 0,
    this.morningBriefEnabled = true,
    this.streakAlertsEnabled = true,
    this.adaptiveNudgeEnabled = true,
    this.isDarkMode = false,
    this.hasCompletedOnboarding = false,
  });

  /// Dynamic label so evening reminders never say "Morning Routine Brief".
  String get briefTitle {
    if (reminderHour >= 5 && reminderHour < 12) {
      return 'Morning Routine Brief';
    } else if (reminderHour >= 12 && reminderHour < 17) {
      return 'Afternoon Routine Brief';
    } else if (reminderHour >= 17 && reminderHour < 21) {
      return 'Evening Routine Brief';
    } else {
      return 'Night Routine Brief';
    }
  }

  String get formattedReminderTime {
    final h = reminderHour % 12 == 0 ? 12 : reminderHour % 12;
    final m = reminderMinute.toString().padLeft(2, '0');
    final period = reminderHour >= 12 ? 'PM' : 'AM';
    return '$h:$m $period';
  }

  GoalProfile copyWith({
    GoalCategory? goalType,
    String? focusTrack,
    SkillLevel? level,
    int? dailyMinutes,
    int? currentWeek,
    int? reminderHour,
    int? reminderMinute,
    bool? morningBriefEnabled,
    bool? streakAlertsEnabled,
    bool? adaptiveNudgeEnabled,
    bool? isDarkMode,
    bool? hasCompletedOnboarding,
  }) {
    return GoalProfile(
      goalType: goalType ?? this.goalType,
      focusTrack: focusTrack ?? this.focusTrack,
      level: level ?? this.level,
      dailyMinutes: dailyMinutes ?? this.dailyMinutes,
      currentWeek: currentWeek ?? this.currentWeek,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
      morningBriefEnabled: morningBriefEnabled ?? this.morningBriefEnabled,
      streakAlertsEnabled: streakAlertsEnabled ?? this.streakAlertsEnabled,
      adaptiveNudgeEnabled: adaptiveNudgeEnabled ?? this.adaptiveNudgeEnabled,
      isDarkMode: isDarkMode ?? this.isDarkMode,
      hasCompletedOnboarding:
          hasCompletedOnboarding ?? this.hasCompletedOnboarding,
    );
  }

  Map<String, dynamic> toJson() => {
        'goalType': goalType.name,
        'focusTrack': focusTrack,
        'level': level.name,
        'dailyMinutes': dailyMinutes,
        'currentWeek': currentWeek,
        'reminderHour': reminderHour,
        'reminderMinute': reminderMinute,
        'morningBriefEnabled': morningBriefEnabled,
        'streakAlertsEnabled': streakAlertsEnabled,
        'adaptiveNudgeEnabled': adaptiveNudgeEnabled,
        'isDarkMode': isDarkMode,
        'hasCompletedOnboarding': hasCompletedOnboarding,
      };

  factory GoalProfile.fromJson(Map<String, dynamic> json) {
    final typeName = json['goalType'] as String? ?? 'coding';
    final levelName = json['level'] as String? ?? 'beginner';
    return GoalProfile(
      goalType: GoalCategory.values.firstWhere(
        (e) => e.name == typeName,
        orElse: () => GoalCategory.coding,
      ),
      focusTrack: json['focusTrack'] as String? ?? 'Python',
      level: SkillLevel.values.firstWhere(
        (e) => e.name == levelName,
        orElse: () => SkillLevel.beginner,
      ),
      dailyMinutes: json['dailyMinutes'] as int? ?? 60,
      currentWeek: json['currentWeek'] as int? ?? 1,
      reminderHour: json['reminderHour'] as int? ?? 8,
      reminderMinute: json['reminderMinute'] as int? ?? 0,
      morningBriefEnabled: json['morningBriefEnabled'] as bool? ?? true,
      streakAlertsEnabled: json['streakAlertsEnabled'] as bool? ?? true,
      adaptiveNudgeEnabled: json['adaptiveNudgeEnabled'] as bool? ?? true,
      isDarkMode: json['isDarkMode'] as bool? ?? false,
      hasCompletedOnboarding: json['hasCompletedOnboarding'] as bool? ?? false,
    );
  }
}
