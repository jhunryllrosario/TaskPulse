import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/course.dart';
import '../models/task.dart';
import '../providers/app_provider.dart';
import '../widgets/course_form_dialog.dart';

class CoursesScreen extends StatelessWidget {
  const CoursesScreen({required this.onOpenCourse, super.key});

  final ValueChanged<Course> onOpenCourse;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final courses = app.courses;
    if (courses.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(30),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.menu_book_rounded,
                size: 58,
                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
              ),
              const SizedBox(height: 14),
              Text(
                'Your courses live here',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 6),
              Text(
                'Create a course to start organizing your assignments.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: () => showCourseForm(context),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Add a course'),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      itemCount: courses.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final course = courses[index];
        final courseTasks =
            app.tasks.where((task) => task.courseId == course.id).toList();
        final pending = courseTasks
            .where((task) => task.status != TaskStatus.completed)
            .length;
        return Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(
              color: Theme.of(context)
                  .colorScheme
                  .outlineVariant
                  .withValues(alpha: 0.35),
            ),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => onOpenCourse(course),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 15, 8, 15),
              child: Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: course.color.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Icon(Icons.menu_book_rounded, color: course.color),
                  ),
                  const SizedBox(width: 13),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          course.name,
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '$pending pending · ${courseTasks.length} total tasks',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color:
                                    Theme.of(context).colorScheme.onSurfaceVariant,
                              ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Edit course',
                    onPressed: () => showCourseForm(context, course: course),
                    icon: const Icon(Icons.edit_outlined),
                  ),
                  PopupMenuButton<String>(
                    tooltip: 'Course options',
                    onSelected: (value) async {
                      if (value != 'delete') return;
                      final shouldDelete = await _confirmDelete(
                        context,
                        course,
                        courseTasks.length,
                      );
                      if (shouldDelete == true && context.mounted) {
                        await context
                            .read<AppProvider>()
                            .deleteCourse(course.id);
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                        value: 'delete',
                        child: Text('Delete course'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<bool?> _confirmDelete(
    BuildContext context,
    Course course,
    int taskCount,
  ) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete ${course.name}?'),
        content: Text(
          taskCount == 0
              ? 'This course will be removed.'
              : 'This also permanently deletes $taskCount ${taskCount == 1 ? 'task' : 'tasks'} in this course.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
