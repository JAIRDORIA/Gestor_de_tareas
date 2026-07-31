import 'package:taskflow_workspaces/domain/entities/task/task.dart';

class TaskFormState {
  final String title;
  final TaskCategory category;
  final PriorityLevel priority;
  final DateTime? dueDate;
  final List<String> subtasks;
  final List<String> suggestedSubtasks;
  final bool isSaving;
  final String? errorMessage;

  const TaskFormState({
    this.title = '',
    this.category = TaskCategory.otro,
    this.priority = PriorityLevel.media,
    this.dueDate,
    this.subtasks = const [],
    this.suggestedSubtasks = const [],
    this.isSaving = false,
    this.errorMessage,
  });

  bool get isValid => title.trim().length >= 3;

  TaskFormState copyWith({
    String? title,
    TaskCategory? category,
    PriorityLevel? priority,
    DateTime? dueDate,
    List<String>? subtasks,
    List<String>? suggestedSubtasks,
    bool? isSaving,
    String? errorMessage,
  }) {
    return TaskFormState(
      title: title ?? this.title,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      dueDate: dueDate ?? this.dueDate,
      subtasks: subtasks ?? this.subtasks,
      suggestedSubtasks: suggestedSubtasks ?? this.suggestedSubtasks,
      isSaving: isSaving ?? this.isSaving,
      errorMessage: errorMessage,
    );
  }
}