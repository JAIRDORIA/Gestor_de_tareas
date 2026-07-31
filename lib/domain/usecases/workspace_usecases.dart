import 'package:dartz/dartz.dart' show Either;
import 'package:taskflow_workspaces/domain/entities/error/error_item.dart';
import 'package:taskflow_workspaces/domain/entities/workspace/workspace.dart';
import 'package:taskflow_workspaces/domain/repositories/workspace_gateway.dart';

class WorkspaceUseCases {
  final WorkspaceGateway _workspaceGateway;

  WorkspaceUseCases(this._workspaceGateway);

  Future<Either<ErrorItem, List<Workspace>>> getAll() async =>
      await _workspaceGateway.getAll();

  Future<Either<ErrorItem, Workspace>> getById(String workspaceId) async =>
      await _workspaceGateway.getById(workspaceId);

  Future<Either<ErrorItem, Workspace>> create(WorkspaceParams params) async =>
      await _workspaceGateway.create(params);

  Future<Either<ErrorItem, Workspace>> update(Workspace workspace) async =>
      await _workspaceGateway.update(workspace);

  Future<Either<ErrorItem, bool>> delete(String workspaceId) async =>
      await _workspaceGateway.delete(workspaceId);

  Future<Either<ErrorItem, String?>> getActiveWorkspaceId() async =>
      await _workspaceGateway.getActiveWorkspaceId();

  Future<Either<ErrorItem, bool>> setActiveWorkspaceId(String workspaceId) async =>
      await _workspaceGateway.setActiveWorkspaceId(workspaceId);
}