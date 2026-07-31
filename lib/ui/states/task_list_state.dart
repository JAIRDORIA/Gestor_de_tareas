import 'package:taskflow_workspaces/domain/entities/task/task.dart';

class TaskListState {
  final List<Task> tasks;
  final bool isLoading;
  final String? errorMessage;

  const TaskListState({
    this.tasks = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  factory TaskListState.initial() => const TaskListState(isLoading: true);
}