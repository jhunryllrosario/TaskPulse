import 'package:hive_ce/hive.dart';

enum TaskPriority { low, medium, high }

enum TaskStatus { todo, inProgress, completed }

class Task {
  const Task({
    required this.id,
    required this.title,
    required this.courseId,
    required this.deadline,
    required this.notes,
    required this.priority,
    required this.createdAt,
    this.status = TaskStatus.todo,
  });

  final String id;
  final String title;
  final String courseId;
  final DateTime deadline;
  final String notes;
  final TaskPriority priority;
  final TaskStatus status;
  final DateTime createdAt;

  Task copyWith({
    String? id,
    String? title,
    String? courseId,
    DateTime? deadline,
    String? notes,
    TaskPriority? priority,
    TaskStatus? status,
    DateTime? createdAt,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      courseId: courseId ?? this.courseId,
      deadline: deadline ?? this.deadline,
      notes: notes ?? this.notes,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class TaskAdapter extends TypeAdapter<Task> {
  @override
  final int typeId = 1;

  @override
  Task read(BinaryReader reader) {
    final fields = <int, dynamic>{};
    final fieldCount = reader.readByte();
    for (var i = 0; i < fieldCount; i++) {
      fields[reader.readByte()] = reader.read();
    }
    return Task(
      id: fields[0] as String,
      title: fields[1] as String,
      courseId: fields[2] as String,
      deadline: fields[3] as DateTime,
      notes: fields[4] as String,
      priority: TaskPriority.values[fields[5] as int],
      status: TaskStatus.values[fields[6] as int],
      createdAt: fields[7] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, Task obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.courseId)
      ..writeByte(3)
      ..write(obj.deadline)
      ..writeByte(4)
      ..write(obj.notes)
      ..writeByte(5)
      ..write(obj.priority.index)
      ..writeByte(6)
      ..write(obj.status.index)
      ..writeByte(7)
      ..write(obj.createdAt);
  }
}
