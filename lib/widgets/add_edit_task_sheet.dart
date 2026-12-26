import 'package:flutter/material.dart';
import '../models/goal_profile.dart';
import '../models/task_item.dart';

class AddEditTaskSheet extends StatefulWidget {
  final GoalProfile profile;
  final TaskItem? existing;

  const AddEditTaskSheet({
    super.key,
    required this.profile,
    this.existing,
  });

  @override
  State<AddEditTaskSheet> createState() => _AddEditTaskSheetState();
}

class _AddEditTaskSheetState extends State<AddEditTaskSheet> {
  late final TextEditingController _titleController;
  late final TextEditingController _descController;
  late String _category;
  late TaskPriority _priority;
  late TaskType _type;
  late int _duration;

  final List<int> _durations = const [10, 15, 20, 30, 45, 60];

  List<String> get _categories => widget.profile.goalType.taskCategories;
  List<TaskType> get _availableTypes =>
      TaskTypeExt.availableForGoal(widget.profile.goalType);

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _titleController = TextEditingController(text: e?.title ?? '');
    _descController = TextEditingController(text: e?.description ?? '');

    final cats = _categories;
    _category = (e != null && cats.contains(e.category))
        ? e.category
        : widget.profile.goalType.defaultTaskCategory;

    _priority = e?.priority ?? TaskPriority.medium;

    final types = _availableTypes;
    _type = (e != null && types.contains(e.type))
        ? e.type
        : TaskType.practice;

    _duration = (e != null && _durations.contains(e.durationMinutes))
        ? e.durationMinutes
        : 15;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  void _submit() {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          duration: Duration(seconds: 3),
          content: Text('Please enter a task title.'),
        ),
      );
      return;
    }

    final existing = widget.existing;
    final item = TaskItem(
      id: existing?.id ?? 'task_${DateTime.now().microsecondsSinceEpoch}',
      title: title,
      description: _descController.text.trim(),
      category: _category,
      durationMinutes: _duration,
      priority: _priority,
      type: _type,
      isCompleted: existing?.isCompleted ?? false,
      isFromRoutine: existing?.isFromRoutine ?? false,
      isMiniProject: existing?.isMiniProject ?? false,
      weekNumber: existing?.weekNumber ?? widget.profile.currentWeek,
    );

    Navigator.pop(context, item);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final goal = widget.profile.goalType;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, bottomInset + 20),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              isEdit
                  ? 'Edit ${widget.profile.focusTrack} Task'
                  : 'Add ${widget.profile.focusTrack} Task',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _titleController,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: 'Task title',
                hintText: goal.taskTitleHint(widget.profile.focusTrack),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _descController,
              maxLines: 2,
              decoration: InputDecoration(
                labelText: 'Action note (optional)',
                hintText: goal.taskNoteHint(),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _category,
                    decoration: const InputDecoration(labelText: 'Category'),
                    items: _categories
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (v) => setState(
                      () => _category = v ?? goal.defaultTaskCategory,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<int>(
                    initialValue: _duration,
                    decoration:
                        const InputDecoration(labelText: 'Task duration'),
                    items: _durations
                        .map((m) => DropdownMenuItem(
                              value: m,
                              child: Text('$m min'),
                            ))
                        .toList(),
                    onChanged: (v) => setState(() => _duration = v ?? 15),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text('Priority', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: TaskPriority.values.map((p) {
                return ChoiceChip(
                  label: Text(p.label),
                  selected: _priority == p,
                  onSelected: (_) => setState(() => _priority = p),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            Text('Task Type', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: _availableTypes.map((t) {
                return ChoiceChip(
                  label: Text(t.labelForGoal(goal)),
                  selected: _type == t,
                  onSelected: (_) => setState(() => _type = t),
                );
              }).toList(),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton(
                onPressed: _submit,
                child: Text(isEdit ? 'Save Changes' : 'Add Task'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
