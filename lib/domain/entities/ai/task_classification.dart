import 'package:taskflow_workspaces/domain/entities/task/task.dart';

class TaskClassification {
  final TaskCategory category;
  final PriorityLevel priority;
  final double confidence;

  const TaskClassification({
    required this.category,
    required this.priority,
    required this.confidence,
  });
}