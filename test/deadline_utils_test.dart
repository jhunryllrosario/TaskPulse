import 'package:flutter_test/flutter_test.dart';
import 'package:task_pulse/models/task.dart';
import 'package:task_pulse/utils/deadline_utils.dart';

void main() {
  final now = DateTime(2026, 6, 15, 10);

  Task makeTask(DateTime deadline, {TaskStatus status = TaskStatus.todo}) {
    return Task(
      id: 'test',
      title: 'Assignment',
      courseId: 'math',
      deadline: deadline,
      notes: '',
      priority: TaskPriority.medium,
      status: status,
      createdAt: now,
    );
  }

  group('deadlineGroup', () {
    test('places tasks into overdue, today, this-week, and later sections', () {
      expect(
        deadlineGroup(makeTask(DateTime(2026, 6, 14)), now),
        DeadlineGroup.overdue,
      );
      expect(
        deadlineGroup(makeTask(DateTime(2026, 6, 15, 17)), now),
        DeadlineGroup.today,
      );
      expect(
        deadlineGroup(makeTask(DateTime(2026, 6, 21)), now),
        DeadlineGroup.thisWeek,
      );
      expect(
        deadlineGroup(makeTask(DateTime(2026, 6, 22)), now),
        DeadlineGroup.later,
      );
    });

    test('keeps completed tasks in their own section regardless of deadline', () {
      expect(
        deadlineGroup(
          makeTask(DateTime(2026, 6, 1), status: TaskStatus.completed),
          now,
        ),
        DeadlineGroup.completed,
      );
    });
  });

  test('formats today deadline with its time', () {
    expect(
      deadlineLabel(makeTask(DateTime(2026, 6, 15, 17)), now),
      'Today, 5:00 PM',
    );
  });
}
