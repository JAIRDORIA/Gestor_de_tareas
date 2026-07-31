import 'package:taskflow_workspaces/domain/entities/task/task.dart';

class TaskFormModel {
  final String title;
  final TaskCategory category;
  final PriorityLevel priority;
  final DateTime? dueDate;
  final List<String> subtasks;

  const TaskFormModel({
    this.title = '',
    this.category = TaskCategory.otro,
    this.priority = PriorityLevel.media,
    this.dueDate,
    this.subtasks = const [],
  });

  bool get isValid => title.trim().length >= 3;

  TaskFormModel copyWith({
    String? title,
    TaskCategory? category,
    PriorityLevel? priority,
    DateTime? dueDate,
    List<String>? subtasks,
  }) {
    return TaskFormModel(
      title: title ?? this.title,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      dueDate: dueDate ?? this.dueDate,
      subtasks: subtasks ?? this.subtasks,
    );
  }
}