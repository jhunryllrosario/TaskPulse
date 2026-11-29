import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/course.dart';
import '../models/task.dart';
import '../providers/app_provider.dart';
import '../widgets/course_form_dialog.dart';
import '../widgets/task_form_sheet.dart';
import 'courses_screen.dart';
import 'pipeline_screen.dart';
import 'tasks_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedTab = 0;
  String? _selectedCourseId;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final pages = [
      TasksScreen(
        selectedCourseId: _selectedCourseId,
        onCourseSelected: (courseId) =>
            setState(() => _selectedCourseId = courseId),
        onEditTask: _editTask,
      ),
      PipelineScreen(onEditTask: _editTask),
      CoursesScreen(onOpenCourse: _openCourse),
    ];

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                borderRadius: BorderRadius.circular(11),
              ),
              child: const Icon(
                Icons.monitor_heart_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              'Task Pulse',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
          ],
        ),
        actions: [
          if (_selectedTab == 2)
            IconButton(
              tooltip: 'Add course',
              onPressed: () => showCourseForm(context),
              icon: const Icon(Icons.add_rounded),
            ),
          IconButton(
            tooltip: app.themeMode == ThemeMode.dark
                ? 'Switch to light theme'
                : 'Switch to dark theme',
            onPressed: app.toggleTheme,
            icon: Icon(
              app.themeMode == ThemeMode.dark
                  ? Icons.light_mode_rounded
                  : Icons.dark_mode_outlined,
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        top: false,
        child: IndexedStack(index: _selectedTab, children: pages),
      ),
      floatingActionButton: _selectedTab == 2
          ? null
          : FloatingActionButton.extended(
              onPressed: () => showTaskForm(
                context,
                initialCourseId: _selectedCourseId,
              ),
              icon: const Icon(Icons.add_rounded),
              label: const Text('New task'),
            ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedTab,
        onDestinationSelected: (index) => setState(() => _selectedTab = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.checklist_rounded),
            label: 'Tasks',
          ),
          NavigationDestination(
            icon: Icon(Icons.view_kanban_outlined),
            label: 'Pipeline',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            label: 'Courses',
          ),
        ],
      ),
    );
  }

  Future<void> _editTask(Task task) =>
      showTaskForm(context, task: task);

  void _openCourse(Course course) {
    setState(() {
      _selectedCourseId = course.id;
      _selectedTab = 0;
    });
  }
}
