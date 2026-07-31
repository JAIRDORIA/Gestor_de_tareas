enum TaskCategory { personal, trabajo, estudio, salud, hogar, otro }
enum PriorityLevel { baja, media, alta, urgente }

class Task {
  final String taskId;
  final String workspaceId;
  final String title;
  final bool isCompleted;
  final TaskCategory category;
  final PriorityLevel priority;
  final DateTime? dueDate;
  final List<String> subtasks;
  final DateTime createdAt;

  const Task({
    required this.taskId,
    required this.workspaceId,
    required this.title,
    this.isCompleted = false,
    this.category = TaskCategory.otro,
    this.priority = PriorityLevel.media,
    this.dueDate,
    this.subtasks = const [],
    required this.createdAt,
  });

  Task copyWith({
    String? taskId,
    String? workspaceId,
    String? title,
    bool? isCompleted,
    TaskCategory? category,
    PriorityLevel? priority,
    DateTime? dueDate,
    List<String>? subtasks,
    DateTime? createdAt,
  }) {
    return Task(
      taskId: taskId ?? this.taskId,
      workspaceId: workspaceId ?? this.workspaceId,
      title: title ?? this.title,
      isCompleted: isCompleted ?? this.isCompleted,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      dueDate: dueDate ?? this.dueDate,
      subtasks: subtasks ?? this.subtasks,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class TaskParams {
  final String workspaceId;
  final String title;
  final TaskCategory category;
  final PriorityLevel priority;
  final DateTime? dueDate;
  final List<String> subtasks;

  const TaskParams({
    required this.workspaceId,
    required this.title,
    this.category = TaskCategory.otro,
    this.priority = PriorityLevel.media,
    this.dueDate,
    this.subtasks = const [],
  });
}