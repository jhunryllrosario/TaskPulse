import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/task.dart';

enum DeadlineGroup { overdue, today, thisWeek, later, completed }

DateTime _dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

DeadlineGroup deadlineGroup(Task task, DateTime now) {
  if (task.status == TaskStatus.completed) return DeadlineGroup.completed;
  final today = _dateOnly(now);
  final due = _dateOnly(task.deadline);
  if (due.isBefore(today)) return DeadlineGroup.overdue;
  if (due == today) return DeadlineGroup.today;
  if (due.isBefore(today.add(const Duration(days: 7)))) {
    return DeadlineGroup.thisWeek;
  }
  return DeadlineGroup.later;
}

String deadlineLabel(Task task, DateTime now) {
  final today = _dateOnly(now);
  final due = _dateOnly(task.deadline);
  final time = DateFormat('h:mm a').format(task.deadline);
  if (due.isBefore(today)) {
    return '${DateFormat('MMM d').format(task.deadline)}, $time';
  }
  if (due == today) return 'Today, $time';
  if (due == today.add(const Duration(days: 1))) return 'Tomorrow, $time';
  final days = due.difference(today).inDays;
  if (days < 7) return 'In $days days, $time';
  return '${DateFormat('MMM d').format(task.deadline)}, $time';
}

String deadlineGroupLabel(DeadlineGroup group) {
  switch (group) {
    case DeadlineGroup.overdue:
      return 'Overdue';
    case DeadlineGroup.today:
      return 'Today';
    case DeadlineGroup.thisWeek:
      return 'This Week';
    case DeadlineGroup.later:
      return 'Later';
    case DeadlineGroup.completed:
      return 'Completed';
  }
}

Color deadlineColor(DeadlineGroup group, ColorScheme scheme) {
  switch (group) {
    case DeadlineGroup.overdue:
      return const Color(0xFFD94B4B);
    case DeadlineGroup.today:
      return const Color(0xFFE48A2C);
    case DeadlineGroup.thisWeek:
      return const Color(0xFFB88A19);
    case DeadlineGroup.later:
      return scheme.onSurfaceVariant;
    case DeadlineGroup.completed:
      return const Color(0xFF3B9C77);
  }
}
