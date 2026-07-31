import 'package:dartz/dartz.dart' show Either;
import 'package:taskflow_workspaces/domain/entities/error/error_item.dart';
import 'package:taskflow_workspaces/domain/entities/task/task.dart';

abstract class TaskGateway {
  /// Siempre acotado a un workspace: garantiza el aislamiento de datos.
  Future<Either<ErrorItem, List<Task>>> getAllByWorkspace(String workspaceId);
  Future<Either<ErrorItem, Task>> getById(String taskId);
  Future<Either<ErrorItem, Task>> create(TaskParams params);
  Future<Either<ErrorItem, Task>> update(Task task);
  Future<Either<ErrorItem, bool>> delete(String taskId);
}