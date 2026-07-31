import 'package:dartz/dartz.dart';
import 'package:taskflow_workspaces/domain/entities/error/error_item.dart';
import 'package:taskflow_workspaces/domain/entities/workspace/workspace.dart';

abstract class WorkspaceGateway {
  Future<Either<ErrorItem, List<Workspace>>> getAll();
  Future<Either<ErrorItem, Workspace>> getById(String workspaceId);
  Future<Either<ErrorItem, Workspace>> create(WorkspaceParams params);
  Future<Either<ErrorItem, Workspace>> update(Workspace workspace);
  Future<Either<ErrorItem, bool>> delete(String workspaceId);

  /// Workspace activo persistido entre sesiones (shared_preferences)
  Future<Either<ErrorItem, String?>> getActiveWorkspaceId();
  Future<Either<ErrorItem, bool>> setActiveWorkspaceId(String workspaceId);
}