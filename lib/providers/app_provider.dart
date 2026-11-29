import 'package:flutter/material.dart';
import 'package:hive_ce/hive.dart';

import '../models/course.dart';
import '../models/task.dart';

class AppProvider extends ChangeNotifier {
  AppProvider({required this.coursesBox, required this.tasksBox});

  final Box<Course> coursesBox;
  final Box<Task> tasksBox;
  ThemeMode themeMode = ThemeMode.system;

  List<Course> get courses => coursesBox.values.toList()
    ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

  Course? courseById(String id) {
    for (final course in coursesBox.values) {
      if (course.id == id) return course;
    }
    return null;
  }

  List<Task> get tasks {
    final allTasks = tasksBox.values.toList();
    allTasks.sort((a, b) {
      if (a.status == TaskStatus.completed && b.status != TaskStatus.completed) {
        return 1;
      }
      if (b.status == TaskStatus.completed && a.status != TaskStatus.completed) {
        return -1;
      }
      return a.deadline.compareTo(b.deadline);
    });
    return allTasks;
  }

  int get completedTaskCount =>
      tasks.where((task) => task.status == TaskStatus.completed).length;

  double get completionProgress =>
      tasks.isEmpty ? 0 : completedTaskCount / tasks.length;

  Future<void> addCourse(Course course) async {
    await coursesBox.put(course.id, course);
    notifyListeners();
  }

  Future<void> updateCourse(Course course) => addCourse(course);

  Future<void> deleteCourse(String courseId) async {
    final associatedTasks =
        tasks.where((task) => task.courseId == courseId).toList();
    for (final task in associatedTasks) {
      await tasksBox.delete(task.id);
    }
    await coursesBox.delete(courseId);
    notifyListeners();
  }

  Future<void> addTask(Task task) async {
    await tasksBox.put(task.id, task);
    notifyListeners();
  }

  Future<void> updateTask(Task task) => addTask(task);

  Future<void> deleteTask(String taskId) async {
    await tasksBox.delete(taskId);
    notifyListeners();
  }

  Future<void> setTaskStatus(Task task, TaskStatus status) async {
    await updateTask(task.copyWith(status: status));
  }

  void toggleTheme() {
    themeMode = themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
  }
}
