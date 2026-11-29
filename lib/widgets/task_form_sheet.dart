import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/task.dart';
import '../providers/app_provider.dart';

Future<void> showTaskForm(
  BuildContext context, {
  Task? task,
  String? initialCourseId,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    builder: (_) => TaskFormSheet(task: task, initialCourseId: initialCourseId),
  );
}

class TaskFormSheet extends StatefulWidget {
  const TaskFormSheet({this.task, this.initialCourseId, super.key});

  final Task? task;
  final String? initialCourseId;

  @override
  State<TaskFormSheet> createState() => _TaskFormSheetState();
}

class _TaskFormSheetState extends State<TaskFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _notesController;
  late DateTime _deadline;
  late TaskPriority _priority;
  String? _courseId;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final task = widget.task;
    _titleController = TextEditingController(text: task?.title ?? '');
    _notesController = TextEditingController(text: task?.notes ?? '');
    _deadline = task?.deadline ?? DateTime.now().add(const Duration(days: 1));
    _priority = task?.priority ?? TaskPriority.medium;
    _courseId = task?.courseId ?? widget.initialCourseId;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final courses = context.watch<AppProvider>().courses;
    if (_courseId == null ||
        !courses.any((course) => course.id == _courseId)) {
      _courseId = courses.isEmpty ? null : courses.first.id;
    }

    return Padding(
      padding: EdgeInsets.only(
        left: 22,
        right: 22,
        top: 20,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 20,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.task == null ? 'New task' : 'Edit task',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              TextFormField(
                controller: _titleController,
                autofocus: true,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Task title',
                  hintText: 'e.g. Finish problem set',
                  prefixIcon: Icon(Icons.edit_note_rounded),
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Please enter a task title'
                    : null,
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: _courseId,
                decoration: const InputDecoration(
                  labelText: 'Course',
                  prefixIcon: Icon(Icons.menu_book_rounded),
                ),
                items: courses
                    .map(
                      (course) => DropdownMenuItem(
                        value: course.id,
                        child: Text(course.name),
                      ),
                    )
                    .toList(),
                onChanged: courses.isEmpty
                    ? null
                    : (value) => setState(() => _courseId = value),
                validator: (value) =>
                    value == null ? 'Add a course before creating a task' : null,
              ),
              const SizedBox(height: 14),
              InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: _pickDeadline,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Deadline',
                    prefixIcon: Icon(Icons.calendar_month_rounded),
                    suffixIcon: Icon(Icons.edit_calendar_rounded),
                  ),
                  child: Text(
                    '${_dateLabel(_deadline)} · ${TimeOfDay.fromDateTime(_deadline).format(context)}',
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text('Priority', style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 9),
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<TaskPriority>(
                  segments: const [
                    ButtonSegment(value: TaskPriority.low, label: Text('Low')),
                    ButtonSegment(
                      value: TaskPriority.medium,
                      label: Text('Medium'),
                    ),
                    ButtonSegment(
                      value: TaskPriority.high,
                      label: Text('High'),
                    ),
                  ],
                  selected: {_priority},
                  onSelectionChanged: (value) =>
                      setState(() => _priority = value.first),
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _notesController,
                minLines: 2,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Notes (optional)',
                  alignLabelWithHint: true,
                  prefixIcon: Icon(Icons.notes_rounded),
                ),
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _saving ? null : _save,
                  icon: Icon(
                    widget.task == null
                        ? Icons.add_rounded
                        : Icons.check_rounded,
                  ),
                  label: Text(widget.task == null ? 'Create task' : 'Save changes'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickDeadline() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _deadline,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (!mounted || date == null) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_deadline),
    );
    if (!mounted || time == null) return;
    setState(() {
      _deadline = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final courseId = _courseId;
    if (courseId == null) return;

    setState(() => _saving = true);
    final now = DateTime.now();
    final task = widget.task;
    final updatedTask = Task(
      id: task?.id ?? now.microsecondsSinceEpoch.toString(),
      title: _titleController.text.trim(),
      courseId: courseId,
      deadline: _deadline,
      notes: _notesController.text.trim(),
      priority: _priority,
      status: task?.status ?? TaskStatus.todo,
      createdAt: task?.createdAt ?? now,
    );

    try {
      final app = context.read<AppProvider>();
      if (task == null) {
        await app.addTask(updatedTask);
      } else {
        await app.updateTask(updatedTask);
      }
      if (mounted) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  String _dateLabel(DateTime date) =>
      '${date.month}/${date.day}/${date.year}';
}
