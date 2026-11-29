import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/course.dart';
import '../providers/app_provider.dart';

const _courseColors = <Color>[
  Color(0xFF5B67D8),
  Color(0xFF2E9D83),
  Color(0xFFE18A43),
  Color(0xFFD94B68),
  Color(0xFF8A5CC2),
  Color(0xFF3D8FC7),
  Color(0xFF77845A),
];

Future<void> showCourseForm(BuildContext context, {Course? course}) {
  return showDialog<void>(
    context: context,
    builder: (_) => CourseFormDialog(course: course),
  );
}

class CourseFormDialog extends StatefulWidget {
  const CourseFormDialog({this.course, super.key});

  final Course? course;

  @override
  State<CourseFormDialog> createState() => _CourseFormDialogState();
}

class _CourseFormDialogState extends State<CourseFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late int _colorValue;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.course?.name ?? '');
    _colorValue = widget.course?.colorValue ?? _courseColors.first.toARGB32();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.course == null ? 'Add a course' : 'Edit course'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFormField(
              controller: _nameController,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Course name',
                hintText: 'e.g. Math 101',
              ),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Enter a course name'
                  : null,
            ),
            const SizedBox(height: 18),
            Text('Choose a color', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              children: _courseColors.map((color) {
                final selected = color.toARGB32() == _colorValue;
                return IconButton(
                  tooltip: 'Select color',
                  onPressed: () =>
                      setState(() => _colorValue = color.toARGB32()),
                  style: IconButton.styleFrom(
                    backgroundColor: color.withValues(alpha: 0.13),
                    foregroundColor: color,
                    side: selected ? BorderSide(color: color, width: 2) : null,
                  ),
                  icon: Icon(
                    selected ? Icons.check_circle_rounded : Icons.circle,
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _save,
          child: Text(widget.course == null ? 'Add course' : 'Save'),
        ),
      ],
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final course = Course(
      id: widget.course?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      name: _nameController.text.trim(),
      colorValue: _colorValue,
    );
    final app = context.read<AppProvider>();
    if (widget.course == null) {
      await app.addCourse(course);
    } else {
      await app.updateCourse(course);
    }
    if (mounted) Navigator.pop(context);
  }
}
