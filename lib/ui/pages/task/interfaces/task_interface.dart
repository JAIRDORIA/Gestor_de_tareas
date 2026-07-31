import 'package:taskflow_workspaces/domain/entities/task/task.dart';

abstract class TaskInterface {
  void showLoading();
  void hideLoading();
  void onTaskError(String message);
  void onTasksLoaded(List<Task> tasks);
  void onTaskSaved(Task task);
  void onTaskDeleted(String taskId);
}