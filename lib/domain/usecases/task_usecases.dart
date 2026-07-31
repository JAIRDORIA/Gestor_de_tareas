import 'package:dartz/dartz.dart' show Either;
import 'package:taskflow_workspaces/domain/entities/error/error_item.dart';
import 'package:taskflow_workspaces/domain/entities/task/task.dart';
import 'package:taskflow_workspaces/domain/repositories/task_gateway.dart';

class TaskUseCases {
  final TaskGateway _taskGateway;

  TaskUseCases(this._taskGateway);

  Future<Either<ErrorItem, List<Task>>> getAllByWorkspace(String workspaceId) async =>
      await _taskGateway.getAllByWorkspace(workspaceId);

  Future<Either<ErrorItem, Task>> getById(String taskId) async =>
      await _taskGateway.getById(taskId);

  Future<Either<ErrorItem, Task>> create(TaskParams params) async =>
      await _taskGateway.create(params);

  Future<Either<ErrorItem, Task>> update(Task task) async =>
      await _taskGateway.update(task);

  Future<Either<ErrorItem, bool>> delete(String taskId) async =>
      await _taskGateway.delete(taskId);
}