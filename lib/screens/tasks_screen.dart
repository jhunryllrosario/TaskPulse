import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/task.dart';
import '../providers/app_provider.dart';
import '../utils/deadline_utils.dart';
import '../widgets/task_card.dart';

class TasksScreen extends StatelessWidget {
  const TasksScreen({
    required this.selectedCourseId,
    required this.onCourseSelected,
    required this.onEditTask,
    super.key,
  });

  final String? selectedCourseId;
  final ValueChanged<String?> onCourseSelected;
  final ValueChanged<Task> onEditTask;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final courses = app.courses;
    final activeCourseId = selectedCourseId != null &&
            app.courseById(selectedCourseId!) != null
        ? selectedCourseId
        : null;
    final selectedCourse = activeCourseId == null
        ? null
        : app.courseById(activeCourseId);
    final tasks = app.tasks
        .where((task) =>
            activeCourseId == null || task.courseId == activeCourseId)
        .toList();
    final grouped = <DeadlineGroup, List<Task>>{};
    for (final task in tasks) {
      grouped.putIfAbsent(
        deadlineGroup(task, DateTime.now()),
        () => <Task>[],
      ).add(task);
    }

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  selectedCourse == null
                      ? 'Keep your week in rhythm.'
                      : '${selectedCourse.name} · ${tasks.where((task) => task.status != TaskStatus.completed).length} pending',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
                const SizedBox(height: 17),
                SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _FilterChip(
                        label: 'All',
                        selected: activeCourseId == null,
                        onTap: () => onCourseSelected(null),
                      ),
                      ...courses.map(
                        (course) => Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: _FilterChip(
                            label: course.name,
                            selected: activeCourseId == course.id,
                            color: course.color,
                            onTap: () => onCourseSelected(course.id),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        if (tasks.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: _EmptyTasks(hasCourses: courses.isNotEmpty),
          )
        else
          ...[
            DeadlineGroup.overdue,
            DeadlineGroup.today,
            DeadlineGroup.thisWeek,
            DeadlineGroup.later,
            DeadlineGroup.completed,
          ].where((group) => grouped.containsKey(group)).expand((group) {
            final sectionTasks = grouped[group]!;
            return [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 11, 20, 10),
                  child: Row(
                    children: [
                      Text(
                        deadlineGroupLabel(group),
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${sectionTasks.length}',
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
                sliver: SliverList.separated(
                  itemCount: sectionTasks.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final task = sectionTasks[index];
                    final course = app.courseById(task.courseId);
                    return Dismissible(
                      key: ValueKey(task.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 24),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.errorContainer,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Icon(
                          Icons.delete_outline_rounded,
                          color: Theme.of(context).colorScheme.onErrorContainer,
                        ),
                      ),
                      onDismissed: (_) async {
                        await context.read<AppProvider>().deleteTask(task.id);
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: const Text('Task deleted'),
                            action: SnackBarAction(
                              label: 'Undo',
                              onPressed: () => context
                                  .read<AppProvider>()
                                  .addTask(task),
                            ),
                          ),
                        );
                      },
                      child: TaskCard(
                        task: task,
                        course: course,
                        onTap: () => onEditTask(task),
                        onStatusChanged: (status) => context
                            .read<AppProvider>()
                            .setTaskStatus(task, status),
                      ),
                    );
                  },
                ),
              ),
            ];
          }),
        const SliverToBoxAdapter(child: SizedBox(height: 26)),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.color,
  });

  final String label;
  final bool selected;
  final Color? color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      avatar: color == null
          ? null
          : CircleAvatar(radius: 5, backgroundColor: color),
      showCheckmark: false,
      labelStyle: TextStyle(
        color: selected ? Theme.of(context).colorScheme.onPrimary : null,
        fontWeight: FontWeight.w600,
      ),
      selectedColor: Theme.of(context).colorScheme.primary,
      backgroundColor: Theme.of(context).colorScheme.surface,
      side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
    );
  }
}

class _EmptyTasks extends StatelessWidget {
  const _EmptyTasks({required this.hasCourses});

  final bool hasCourses;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              hasCourses
                  ? Icons.task_alt_rounded
                  : Icons.menu_book_outlined,
              size: 58,
              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
            ),
            const SizedBox(height: 14),
            Text(
              hasCourses ? 'All caught up!' : 'Start with a course',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 6),
            Text(
              hasCourses
                  ? 'Add a task when your next assignment comes in.'
                  : 'Add your courses first, then keep every assignment in one place.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
