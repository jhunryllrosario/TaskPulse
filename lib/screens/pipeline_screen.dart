import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/task.dart';
import '../providers/app_provider.dart';
import '../widgets/task_card.dart';

class PipelineScreen extends StatelessWidget {
  const PipelineScreen({required this.onEditTask, super.key});

  final ValueChanged<Task> onEditTask;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final tasks = app.tasks;
    return DefaultTabController(
      length: 3,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${(app.completionProgress * 100).round()}% complete',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                    ),
                    Text(
                      '${app.completedTaskCount} of ${tasks.length} tasks',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: LinearProgressIndicator(
                    value: app.completionProgress,
                    minHeight: 8,
                    backgroundColor: Theme.of(context)
                        .colorScheme
                        .primary
                        .withValues(alpha: 0.12),
                  ),
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: TabBar(
                    dividerColor: Colors.transparent,
                    indicatorSize: TabBarIndicatorSize.tab,
                    indicator: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    labelColor: Theme.of(context).colorScheme.primary,
                    unselectedLabelColor:
                        Theme.of(context).colorScheme.onSurfaceVariant,
                    labelStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                    tabs: [
                      _PipelineTab(
                        title: 'To-Do',
                        count: _count(tasks, TaskStatus.todo),
                      ),
                      _PipelineTab(
                        title: 'In Progress',
                        count: _count(tasks, TaskStatus.inProgress),
                      ),
                      _PipelineTab(
                        title: 'Completed',
                        count: _count(tasks, TaskStatus.completed),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              children: TaskStatus.values
                  .map(
                    (status) => _PipelineColumn(
                      status: status,
                      tasks: tasks
                          .where((task) => task.status == status)
                          .toList(),
                      onEditTask: onEditTask,
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }

  int _count(List<Task> tasks, TaskStatus status) =>
      tasks.where((task) => task.status == status).length;
}

class _PipelineTab extends StatelessWidget {
  const _PipelineTab({required this.title, required this.count});

  final String title;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Tab(
      height: 42,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(child: Text(title, overflow: TextOverflow.ellipsis)),
          const SizedBox(width: 5),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text('$count', style: Theme.of(context).textTheme.labelSmall),
          ),
        ],
      ),
    );
  }
}

class _PipelineColumn extends StatelessWidget {
  const _PipelineColumn({
    required this.status,
    required this.tasks,
    required this.onEditTask,
  });

  final TaskStatus status;
  final List<Task> tasks;
  final ValueChanged<Task> onEditTask;

  @override
  Widget build(BuildContext context) {
    if (tasks.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              status == TaskStatus.completed
                  ? Icons.celebration_rounded
                  : Icons.inbox_rounded,
              size: 44,
              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.65),
            ),
            const SizedBox(height: 10),
            Text(
              status == TaskStatus.completed
                  ? 'Nothing completed yet'
                  : 'Nothing in this stage',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      key: ValueKey('${status.name}-${tasks.map((task) => task.id).join()}'),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      itemCount: tasks.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final task = tasks[index];
        final course = context.read<AppProvider>().courseById(task.courseId);
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          transitionBuilder: (child, animation) => SizeTransition(
            sizeFactor: animation,
            child: FadeTransition(opacity: animation, child: child),
          ),
          child: TaskCard(
            key: ValueKey('${task.id}-${task.status.name}'),
            task: task,
            course: course,
            onTap: () => onEditTask(task),
            onStatusChanged: (nextStatus) => context
                .read<AppProvider>()
                .setTaskStatus(task, nextStatus),
          ),
        );
      },
    );
  }
}
