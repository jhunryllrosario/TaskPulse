import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:task_pulse/models/course.dart';
import 'package:task_pulse/models/task.dart';

void main() {
  test('course and task adapters reopen saved records', () async {
    final directory = await Directory.systemTemp.createTemp('task-pulse-hive-');
    Hive.init(directory.path);
    Hive.registerAdapter(CourseAdapter());
    Hive.registerAdapter(TaskAdapter());

    try {
      final courses = await Hive.openBox<Course>('courses');
      final tasks = await Hive.openBox<Task>('tasks');
      final now = DateTime(2026, 6, 15, 10);
      const course = Course(
        id: 'math',
        name: 'Math 101',
        colorValue: 0xFF5B67D8,
      );
      final task = Task(
        id: 'assignment',
        title: 'Problem set',
        courseId: course.id,
        deadline: now.add(const Duration(days: 2)),
        notes: 'Review chapter four',
        priority: TaskPriority.high,
        createdAt: now,
      );
      await courses.put(course.id, course);
      await tasks.put(task.id, task);
      await Hive.close();

      final reopenedCourses = await Hive.openBox<Course>('courses');
      final reopenedTasks = await Hive.openBox<Task>('tasks');
      expect(reopenedCourses.get('math')?.name, 'Math 101');
      expect(reopenedCourses.get('math')?.colorValue, 0xFF5B67D8);
      expect(reopenedTasks.get('assignment')?.title, 'Problem set');
      expect(reopenedTasks.get('assignment')?.priority, TaskPriority.high);
      expect(reopenedTasks.get('assignment')?.deadline, task.deadline);
    } finally {
      await Hive.close();
      await directory.delete(recursive: true);
    }
  });
}
