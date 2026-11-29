import 'package:flutter/material.dart';

import '../models/course.dart';
import '../models/task.dart';
import '../utils/deadline_utils.dart';

class TaskCard extends StatelessWidget {
  const TaskCard({
    required this.task,
    required this.course,
    required this.onTap,
    required this.onStatusChanged,
    super.key,
  });

  final Task task;
  final Course? course;
  final VoidCallback onTap;
  final ValueChanged<TaskStatus> onStatusChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final group = deadlineGroup(task, DateTime.now());
    final dueColor = deadlineColor(group, theme.colorScheme);
    final priorityColor = switch (task.priority) {
      TaskPriority.low => const Color(0xFF3B9C77),
      TaskPriority.medium => const Color(0xFFE48A2C),
      TaskPriority.high => const Color(0xFFD94B4B),
    };

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: group == DeadlineGroup.overdue
              ? dueColor.withValues(alpha: 0.65)
              : theme.colorScheme.outlineVariant.withValues(alpha: 0.35),
          width: group == DeadlineGroup.overdue ? 1.4 : 0.7,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 15, 8, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      task.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        decoration: task.status == TaskStatus.completed
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                  ),
                  PopupMenuButton<TaskStatus>(
                    tooltip: 'Change status',
                    initialValue: task.status,
                    onSelected: onStatusChanged,
                    icon: Icon(
                      task.status == TaskStatus.completed
                          ? Icons.check_circle_rounded
                          : Icons.more_horiz_rounded,
                      color: task.status == TaskStatus.completed
                          ? const Color(0xFF3B9C77)
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                    itemBuilder: (context) => TaskStatus.values
                        .map(
                          (status) => PopupMenuItem(
                            value: status,
                            child: Text(_statusLabel(status)),
                          ),
                        )
                        .toList(),
                  ),
                ],
              ),
              if (task.notes.isNotEmpty) ...[
                const SizedBox(height: 3),
                Text(
                  task.notes,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 7,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (course != null)
                    _Tag(
                      color: course!.color,
                      icon: Icons.menu_book_rounded,
                      label: course!.name,
                    ),
                  _Tag(
                    color: priorityColor,
                    label: _priorityLabel(task.priority),
                  ),
                  if (task.status != TaskStatus.completed) ...[
                    _Tag(
                      color: dueColor,
                      label: switch (group) {
                        DeadlineGroup.overdue => 'Overdue',
                        DeadlineGroup.today => 'Due Today',
                        DeadlineGroup.thisWeek => 'This Week',
                        DeadlineGroup.later => 'Later',
                        DeadlineGroup.completed => '',
                      },
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.schedule_rounded,
                          size: 13,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          deadlineLabel(task, DateTime.now()),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _statusLabel(TaskStatus status) {
    switch (status) {
      case TaskStatus.todo:
        return 'To-Do';
      case TaskStatus.inProgress:
        return 'In Progress';
      case TaskStatus.completed:
        return 'Completed';
    }
  }

  static String _priorityLabel(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.low:
        return 'Low';
      case TaskPriority.medium:
        return 'Medium';
      case TaskPriority.high:
        return 'High';
    }
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.color, required this.label, this.icon});

  final Color color;
  final String label;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }
}
