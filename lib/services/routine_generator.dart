import '../models/goal_profile.dart';
import '../models/task_item.dart';

class WeekMilestone {
  final int week;
  final String title;
  final String focus;
  final String difficulty;
  final String? miniProjectTitle;
  final String? miniProjectSummary;

  const WeekMilestone({
    required this.week,
    required this.title,
    required this.focus,
    required this.difficulty,
    this.miniProjectTitle,
    this.miniProjectSummary,
  });
}

class RoutineGenerator {
  static String _newId(String prefix, int index) {
    final ts = DateTime.now().microsecondsSinceEpoch;
    return '${prefix}_${ts}_$index';
  }

  /// Splits [totalMinutes] across [weights] so the output always sums exactly to [totalMinutes].
  static List<int> allocateMinutes(int totalMinutes, List<double> weights) {
    final weightSum = weights.fold<double>(0, (sum, w) => sum + w);
    final raw = weights.map((w) => (totalMinutes * w / weightSum)).toList();
    final mins = raw.map((v) => v.floor().clamp(5, totalMinutes)).toList();
    int diff = totalMinutes - mins.fold<int>(0, (sum, m) => sum + m);
    int i = 0;
    while (diff > 0) {
      mins[i % mins.length] += 1;
      diff--;
      i++;
    }
    while (diff < 0) {
      final idx = i % mins.length;
      if (mins[idx] > 5) {
        mins[idx] -= 1;
        diff++;
      }
      i++;
    }
    return mins;
  }

  static List<WeekMilestone> roadmapFor(GoalProfile profile) {
    switch (profile.goalType) {
      case GoalCategory.coding:
        return [
          WeekMilestone(
            week: 1,
            title: 'Core Foundations',
            focus: '${profile.focusTrack} syntax, loops, conditionals & daily snippets',
            difficulty: profile.level == SkillLevel.beginner ? 'Easy' : 'Medium',
          ),
          WeekMilestone(
            week: 2,
            title: 'Functions & Logic Building',
            focus: 'Functions, error handling & pushing clean practice code to GitHub',
            difficulty: profile.level == SkillLevel.beginner ? 'Medium' : 'Medium+',
            miniProjectTitle: 'Calculator App',
            miniProjectSummary:
                'Build a CLI Calculator in ${profile.focusTrack} with input validation & unit checks.',
          ),
          WeekMilestone(
            week: 3,
            title: 'OOP & Data Structures',
            focus: 'Classes, lists/maps, CRUD operations & debugging workflows',
            difficulty: 'Medium+',
            miniProjectTitle: 'Student Management System',
            miniProjectSummary:
                'Create an OOP Student Management System supporting add, search & grade tracking.',
          ),
          WeekMilestone(
            week: 4,
            title: 'Real-World Automation',
            focus: 'File I/O, modular code structure & portfolio polish on GitHub',
            difficulty: 'Challenging',
            miniProjectTitle: 'Basic Automation Script',
            miniProjectSummary:
                'Build a practical automation script (file organizer or daily habit log parser).',
          ),
        ];

      case GoalCategory.language:
        return [
          WeekMilestone(
            week: 1,
            title: 'Core Vocabulary & Sound',
            focus: '10 words/day, short listening clips & speaking confidence',
            difficulty: profile.level == SkillLevel.beginner ? 'Easy' : 'Medium',
          ),
          WeekMilestone(
            week: 2,
            title: 'Everyday Conversations',
            focus: 'Sentence patterns, shadowing audio & no-subtitle videos',
            difficulty: 'Medium',
            miniProjectTitle: 'Self-Introduction Script',
            miniProjectSummary:
                'Record a 2-minute spoken introduction in ${profile.focusTrack} with feedback notes.',
          ),
          WeekMilestone(
            week: 3,
            title: 'Active Expression',
            focus: 'Grammar application, journaling & role-play prompts',
            difficulty: 'Medium+',
            miniProjectTitle: 'Travel Dialogue Pack',
            miniProjectSummary:
                'Write & practice 5 realistic dialogues (cafe, directions, interview intro).',
          ),
          WeekMilestone(
            week: 4,
            title: 'Fluency Sprint',
            focus: 'Spontaneous speaking drills & natural listening speed',
            difficulty: 'Challenging',
            miniProjectTitle: '5-Minute Topic Talk',
            miniProjectSummary:
                'Deliver an unscripted 5-minute talk on a topic you love in ${profile.focusTrack}.',
          ),
        ];

      case GoalCategory.fitness:
        return const [
          WeekMilestone(
            week: 1,
            title: 'Consistency Baseline',
            focus: 'Mobility warmups, bodyweight form & post-workout stretch',
            difficulty: 'Easy',
          ),
          WeekMilestone(
            week: 2,
            title: 'Progressive Volume',
            focus: 'Higher reps, tempo control & active recovery days',
            difficulty: 'Medium',
            miniProjectTitle: '20-Min Full Body Circuit',
            miniProjectSummary: 'Complete 3 rounds with clean form and log your recovery score.',
          ),
          WeekMilestone(
            week: 3,
            title: 'Strength & Stamina',
            focus: 'Core stability, cardio intervals & posture check-ins',
            difficulty: 'Medium+',
            miniProjectTitle: 'Endurance Benchmark',
            miniProjectSummary: 'Re-test baseline pushups, plank hold, and brisk walk/run pace.',
          ),
          WeekMilestone(
            week: 4,
            title: 'Sustainable Routine',
            focus: 'Balanced weekly split & habit lock-in',
            difficulty: 'Challenging',
            miniProjectTitle: '30-Day Fitness Audit',
            miniProjectSummary: 'Compare Week 1 vs Week 4 metrics and set your next cycle goal.',
          ),
        ];

      case GoalCategory.communication:
        return const [
          WeekMilestone(
            week: 1,
            title: 'Clarity & Structure',
            focus: 'Eliminating filler words, crisp openings & voice pacing',
            difficulty: 'Easy',
          ),
          WeekMilestone(
            week: 2,
            title: 'Storytelling & Presence',
            focus: 'STAR answers, eye contact & concise summaries',
            difficulty: 'Medium',
            miniProjectTitle: '60-Second Elevator Pitch',
            miniProjectSummary: 'Draft, rehearse, and time a confident 60-second introduction.',
          ),
          WeekMilestone(
            week: 3,
            title: 'Persuasion & Q&A',
            focus: 'Handling tough follow-ups & structuring arguments clearly',
            difficulty: 'Medium+',
            miniProjectTitle: 'Mock Interview Round',
            miniProjectSummary: 'Answer 5 behavioral + technical questions out loud on camera.',
          ),
          WeekMilestone(
            week: 4,
            title: 'Stage & Boardroom Ready',
            focus: 'Improvisation, pause power & executive polish',
            difficulty: 'Challenging',
            miniProjectTitle: '5-Minute Mini Talk',
            miniProjectSummary: 'Present a project story clearly from problem to measurable impact.',
          ),
        ];
    }
  }

  /// Generates a personalized, time-boxed daily routine tailored to [profile].
  static List<TaskItem> generateDailyRoutine(GoalProfile profile) {
    final w = profile.currentWeek.clamp(1, 4);
    final lang = profile.focusTrack;
    final mins = profile.dailyMinutes;

    if (profile.goalType == GoalCategory.coding) {
      // Exact weights matching the 1-hour script: 15m (0.25), 20m (0.33), 15m (0.25), 10m (0.17)
      final slots = allocateMinutes(mins, [15, 20, 15, 10]);
      final isInter = profile.level == SkillLevel.intermediate;

      final List<TaskItem> tasks = [];
      if (w == 1) {
        tasks.addAll([
          TaskItem(
            id: _newId('r', 0),
            title: isInter ? 'Revise core $lang idioms' : 'Revise basic $lang syntax',
            description: isInter
                ? 'Quick recap of collections, slicing/generics & clean idioms.'
                : 'Review variables, data types, input/output & basic operators.',
            category: 'Coding',
            durationMinutes: slots[0],
            priority: TaskPriority.medium,
            type: TaskType.revise,
            isFromRoutine: true,
            weekNumber: w,
          ),
          TaskItem(
            id: _newId('r', 1),
            title: isInter
                ? 'Deep-dive: Recursion & complexity'
                : 'Learn one new concept: loops or conditions',
            description: isInter
                ? 'Trace call stacks and compare time/space trade-offs.'
                : 'Walk through if/else branches and for/while loop control flow.',
            category: 'Coding',
            durationMinutes: slots[1],
            priority: TaskPriority.high,
            type: TaskType.learn,
            isFromRoutine: true,
            weekNumber: w,
          ),
          TaskItem(
            id: _newId('r', 2),
            title: isInter
                ? 'Solve 2–3 medium $lang problems'
                : 'Solve 2–3 coding problems',
            description: 'Focus on writing logic independently before checking hints.',
            category: 'DSA',
            durationMinutes: slots[2],
            priority: TaskPriority.high,
            type: TaskType.practice,
            isFromRoutine: true,
            weekNumber: w,
          ),
          TaskItem(
            id: _newId('r', 3),
            title: 'Write, test & push snippet to GitHub',
            description: 'Test edge cases, fix any errors, and commit today’s practice code.',
            category: 'GitHub',
            durationMinutes: slots[3],
            priority: TaskPriority.medium,
            type: TaskType.github,
            isFromRoutine: true,
            weekNumber: w,
          ),
        ]);
      } else {
        final milestone = roadmapFor(profile)[w - 1];
        final problemLabel = w == 2
            ? 'functions & edge-case handling'
            : w == 3
                ? 'OOP classes & collections'
                : 'file I/O & modular scripts';

        tasks.addAll([
          TaskItem(
            id: _newId('r', 0),
            title: 'Debug & review yesterday’s $lang code',
            description: 'Spot one bug or refactor one function for better readability.',
            category: 'Coding',
            durationMinutes: slots[0],
            priority: TaskPriority.medium,
            type: TaskType.revise,
            isFromRoutine: true,
            weekNumber: w,
          ),
          TaskItem(
            id: _newId('r', 1),
            title: 'Master $problemLabel',
            description: 'Apply concepts directly inside a small runnable program.',
            category: 'Coding',
            durationMinutes: slots[1],
            priority: TaskPriority.high,
            type: TaskType.learn,
            isFromRoutine: true,
            weekNumber: w,
          ),
          TaskItem(
            id: _newId('r', 2),
            title: 'Solve 3 progressive logic problems',
            description: 'Difficulty increased automatically for Week $w growth.',
            category: 'DSA',
            durationMinutes: slots[2],
            priority: TaskPriority.high,
            type: TaskType.practice,
            isFromRoutine: true,
            weekNumber: w,
          ),
          TaskItem(
            id: _newId('r', 3),
            title: 'Mini-Project: ${milestone.miniProjectTitle ?? "Practice App"}',
            description: milestone.miniProjectSummary ?? 'Ship working code & push to GitHub.',
            category: 'Projects',
            durationMinutes: slots[3],
            priority: TaskPriority.high,
            type: TaskType.build,
            isFromRoutine: true,
            isMiniProject: true,
            weekNumber: w,
          ),
        ]);
      }
      return tasks;
    }

    if (profile.goalType == GoalCategory.language) {
      // Matches Slide 5 of PPT: Vocabulary, Aural Immersion, Speaking, Visual Learning, Writing
      final slots = allocateMinutes(mins, [20, 20, 20, 20, 20]);
      return [
        TaskItem(
          id: _newId('l', 0),
          title: 'Vocabulary Building (10 new words)',
          description: 'Use spaced repetition with contextual $lang example sentences.',
          category: 'Vocab',
          durationMinutes: slots[0],
          priority: TaskPriority.high,
          type: TaskType.revise,
          isFromRoutine: true,
          weekNumber: w,
        ),
        TaskItem(
          id: _newId('l', 1),
          title: 'Aural Immersion (audio clip)',
          description: 'Listen to a short $lang clip and summarize 2 key takeaways.',
          category: 'Listening',
          durationMinutes: slots[1],
          priority: TaskPriority.medium,
          type: TaskType.learn,
          isFromRoutine: true,
          weekNumber: w,
        ),
        TaskItem(
          id: _newId('l', 2),
          title: 'Speaking Practice (3–5 min out loud)',
          description: 'Use today’s new vocabulary in natural spoken sentences.',
          category: 'Speaking',
          durationMinutes: slots[2],
          priority: TaskPriority.high,
          type: TaskType.practice,
          isFromRoutine: true,
          weekNumber: w,
        ),
        TaskItem(
          id: _newId('l', 3),
          title: 'Visual Learning (no subtitles)',
          description: 'Watch a short $lang clip without subtitles to train your ear.',
          category: 'Listening',
          durationMinutes: slots[3],
          priority: TaskPriority.low,
          type: TaskType.learn,
          isFromRoutine: true,
          weekNumber: w,
        ),
        TaskItem(
          id: _newId('l', 4),
          title: 'Writing Application (5 sentences)',
          description: 'Write 5 original sentences incorporating today’s words & check grammar.',
          category: 'Writing',
          durationMinutes: slots[4],
          priority: TaskPriority.medium,
          type: TaskType.build,
          isFromRoutine: true,
          weekNumber: w,
        ),
      ];
    }

    if (profile.goalType == GoalCategory.fitness) {
      final slots = allocateMinutes(mins, [15, 55, 15, 15]);
      return [
        TaskItem(
          id: _newId('f', 0),
          title: 'Dynamic warmup & joint mobility',
          description: 'Prepare shoulders, hips, and knees to prevent injury.',
          category: 'Mobility',
          durationMinutes: slots[0],
          priority: TaskPriority.medium,
          type: TaskType.revise,
          isFromRoutine: true,
          weekNumber: w,
        ),
        TaskItem(
          id: _newId('f', 1),
          title: 'Main ${profile.focusTrack} session (Week $w)',
          description: 'Keep clean form and log reps or duration.',
          category: 'Fitness',
          durationMinutes: slots[1],
          priority: TaskPriority.high,
          type: TaskType.practice,
          isFromRoutine: true,
          weekNumber: w,
        ),
        TaskItem(
          id: _newId('f', 2),
          title: 'Core stability finisher',
          description: 'Plank, dead-bugs, or brisk cooldown interval.',
          category: 'Fitness',
          durationMinutes: slots[2],
          priority: TaskPriority.medium,
          type: TaskType.build,
          isFromRoutine: true,
          weekNumber: w,
        ),
        TaskItem(
          id: _newId('f', 3),
          title: 'Stretch & hydration check-in',
          description: 'Cool down gently and record energy level.',
          category: 'Recovery',
          durationMinutes: slots[3],
          priority: TaskPriority.low,
          type: TaskType.revise,
          isFromRoutine: true,
          weekNumber: w,
        ),
      ];
    }

    // Communication
    final slots = allocateMinutes(mins, [20, 30, 30, 20]);
    return [
      TaskItem(
        id: _newId('c', 0),
        title: 'Warmup: vocal clarity & pacing',
        description: 'Read 1 short paragraph aloud focusing on clear pauses.',
        category: 'Speaking',
        durationMinutes: slots[0],
        priority: TaskPriority.medium,
        type: TaskType.revise,
        isFromRoutine: true,
        weekNumber: w,
      ),
      TaskItem(
        id: _newId('c', 1),
        title: 'Study 1 structure framework',
        description: 'Practice STAR, PREP, or concise problem-solution framing.',
        category: 'Study',
        durationMinutes: slots[1],
        priority: TaskPriority.high,
        type: TaskType.learn,
        isFromRoutine: true,
        weekNumber: w,
      ),
      TaskItem(
        id: _newId('c', 2),
        title: 'Record a 2-minute ${profile.focusTrack} drill',
        description: 'Listen back and note one filler word or phrasing upgrade.',
        category: 'Speaking',
        durationMinutes: slots[2],
        priority: TaskPriority.high,
        type: TaskType.practice,
        isFromRoutine: true,
        weekNumber: w,
      ),
      TaskItem(
        id: _newId('c', 3),
        title: 'Write 3 crisp takeaway bullets',
        description: 'Condense today’s answer into memorable one-liners.',
        category: 'Writing',
        durationMinutes: slots[3],
        priority: TaskPriority.medium,
        type: TaskType.build,
        isFromRoutine: true,
        weekNumber: w,
      ),
    ];
  }
}
