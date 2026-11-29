import 'package:flutter/material.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

import 'models/course.dart';
import 'models/task.dart';
import 'providers/app_provider.dart';
import 'screens/home_screen.dart';
import 'utils/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  Hive.registerAdapter(CourseAdapter());
  Hive.registerAdapter(TaskAdapter());

  final coursesBox = await Hive.openBox<Course>('courses');
  final tasksBox = await Hive.openBox<Task>('tasks');
  await _seedSampleData(coursesBox, tasksBox);

  runApp(
    ChangeNotifierProvider(
      create: (_) => AppProvider(coursesBox: coursesBox, tasksBox: tasksBox),
      child: const TaskPulseApp(),
    ),
  );
}

Future<void> _seedSampleData(
  Box<Course> coursesBox,
  Box<Task> tasksBox,
) async {
  if (coursesBox.isNotEmpty || tasksBox.isNotEmpty) return;

  final now = DateTime.now();
  final math = Course(id: 'sample-math', name: 'Math 101', colorValue: 0xFF5B67D8);
  final biology = Course(
    id: 'sample-biology',
    name: 'Biology',
    colorValue: 0xFF2E9D83,
  );
  final literature = Course(
    id: 'sample-literature',
    name: 'Literature',
    colorValue: 0xFFE18A43,
  );

  await coursesBox.putAll({
    math.id: math,
    biology.id: biology,
    literature.id: literature,
  });
  await tasksBox.putAll({
    'sample-task-1': Task(
      id: 'sample-task-1',
      title: 'Problem set 4',
      courseId: math.id,
      deadline: DateTime(now.year, now.month, now.day, 17),
      notes: 'Review the integration examples from lecture.',
      priority: TaskPriority.high,
      createdAt: now,
    ),
    'sample-task-2': Task(
      id: 'sample-task-2',
      title: 'Cell structure reading',
      courseId: biology.id,
      deadline: DateTime(now.year, now.month, now.day + 2, 12),
      notes: '',
      priority: TaskPriority.medium,
      createdAt: now,
    ),
    'sample-task-3': Task(
      id: 'sample-task-3',
      title: 'Essay outline',
      courseId: literature.id,
      deadline: DateTime(now.year, now.month, now.day + 5, 23, 59),
      notes: 'Choose a theme from this week’s reading.',
      priority: TaskPriority.low,
      createdAt: now,
    ),
  });
}

class TaskPulseApp extends StatelessWidget {
  const TaskPulseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, app, _) => MaterialApp(
        title: 'Task Pulse',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: app.themeMode,
        home: const HomeScreen(),
      ),
    );
  }
}
