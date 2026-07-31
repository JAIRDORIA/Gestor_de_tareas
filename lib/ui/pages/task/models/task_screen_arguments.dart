import 'package:taskflow_workspaces/domain/entities/task/task.dart';

class TaskScreenArguments {
  final String workspaceId;
  final Task? existingTask;

  const TaskScreenArguments({required this.workspaceId, this.existingTask});
}