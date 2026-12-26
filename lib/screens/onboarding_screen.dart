import 'package:flutter/material.dart';
import '../models/goal_profile.dart';
import '../services/routine_generator.dart';
import '../theme/app_theme.dart';

/// 3-step Goal Setup wizard matching the presentation script:
/// Step 1: Choose goal category (Coding, Language, Fitness, Communication)
/// Step 2: Preferred language/focus track & current level
/// Step 3: Daily time availability & smart reminder time
class OnboardingScreen extends StatefulWidget {
  final GoalProfile initialProfile;
  final String title;
  final String submitLabel;
  final void Function(GoalProfile profile) onComplete;

  const OnboardingScreen({
    super.key,
    required this.initialProfile,
    this.title = 'StreakBot Setup',
    this.submitLabel = 'Generate My Daily Routine',
    required this.onComplete,
  });

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  late GoalCategory _goalType;
  late String _focusTrack;
  late SkillLevel _level;
  late int _dailyMinutes;
  late TimeOfDay _reminderTime;

  @override
  void initState() {
    super.initState();
    _goalType = widget.initialProfile.goalType;
    _focusTrack = widget.initialProfile.focusTrack;
    if (!_goalType.focusOptions.contains(_focusTrack)) {
      _focusTrack = _goalType.focusOptions.first;
    }
    _level = widget.initialProfile.level;
    _dailyMinutes = widget.initialProfile.dailyMinutes;
    _reminderTime = TimeOfDay(
      hour: widget.initialProfile.reminderHour,
      minute: widget.initialProfile.reminderMinute,
    );
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _reminderTime,
    );
    if (picked != null) {
      setState(() => _reminderTime = picked);
    }
  }

  void _finish() {
    final updated = widget.initialProfile.copyWith(
      goalType: _goalType,
      focusTrack: _focusTrack,
      level: _level,
      dailyMinutes: _dailyMinutes,
      reminderHour: _reminderTime.hour,
      reminderMinute: _reminderTime.minute,
      currentWeek: 1,
      hasCompletedOnboarding: true,
    );
    widget.onComplete(updated);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final previewProfile = GoalProfile(
      goalType: _goalType,
      focusTrack: _focusTrack,
      level: _level,
      dailyMinutes: _dailyMinutes,
      reminderHour: _reminderTime.hour,
      reminderMinute: _reminderTime.minute,
      currentWeek: 1,
    );
    final previewTasks = RoutineGenerator.generateDailyRoutine(previewProfile);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.title,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.forestEmerald, AppTheme.brightEmerald],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(22),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Turn Big Goals Into\nDaily Success',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    height: 1.2,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Tell StreakBot your goal and daily time. It builds an actionable, time-boxed routine you can actually finish.',
                  style: TextStyle(color: Colors.white70, fontSize: 13.5),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),

          const _SectionHeader(step: '1', title: 'Choose your main goal'),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: GoalCategory.values.map((g) {
              final selected = _goalType == g;
              return ChoiceChip(
                label: Text(g.label),
                selected: selected,
                onSelected: (_) {
                  setState(() {
                    _goalType = g;
                    _focusTrack = g.focusOptions.first;
                  });
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 6),
          Text(
            _goalType.subtitle,
            style: TextStyle(
              fontSize: 12.5,
              color: scheme.onSurface.withValues(alpha: 0.65),
            ),
          ),
          const SizedBox(height: 22),

          _SectionHeader(
            step: '2',
            title: _goalType == GoalCategory.coding
                ? 'Preferred language & level'
                : 'Focus track & level',
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _goalType.focusOptions.map((opt) {
              return ChoiceChip(
                label: Text(opt),
                selected: _focusTrack == opt,
                onSelected: (_) => setState(() => _focusTrack = opt),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          SegmentedButton<SkillLevel>(
            segments: SkillLevel.values
                .map((l) => ButtonSegment(value: l, label: Text(l.label)))
                .toList(),
            selected: {_level},
            onSelectionChanged: (s) => setState(() => _level = s.first),
          ),
          const SizedBox(height: 22),

          const _SectionHeader(step: '3', title: 'Daily time & smart reminder'),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            children: [30, 45, 60, 90].map((m) {
              return ChoiceChip(
                label: Text(m == 60 ? '1 hour' : '$m min'),
                selected: _dailyMinutes == m,
                onSelected: (_) => setState(() => _dailyMinutes = m),
              );
            }).toList(),
          ),
          const SizedBox(height: 6),
          Text(
            'Your total daily practice time budget (split across tasks below).',
            style: TextStyle(
              fontSize: 12,
              color: scheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: Icon(Icons.notifications_active_outlined,
                  color: scheme.primary),
              title: Text(previewProfile.briefTitle),
              subtitle: Text(
                'In-app daily plan summary at ${_reminderTime.format(context)}',
              ),
              trailing: TextButton(
                onPressed: _pickTime,
                child: const Text('Change'),
              ),
            ),
          ),
          const SizedBox(height: 22),

          Text(
            'Preview: Your Day 1 Routine ($_dailyMinutes min total)',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: previewTasks.map((t) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        Container(
                          width: 58,
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: scheme.primary.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '${t.durationMinutes} min',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: scheme.primary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            t.title,
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 52,
            child: FilledButton.icon(
              onPressed: _finish,
              icon: const Icon(Icons.auto_awesome_rounded),
              label: Text(
                widget.submitLabel,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String step;
  final String title;

  const _SectionHeader({required this.step, required this.title});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        CircleAvatar(
          radius: 13,
          backgroundColor: scheme.primary,
          child: Text(
            step,
            style: TextStyle(
              color: scheme.onPrimary,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
        ),
      ],
    );
  }
}
