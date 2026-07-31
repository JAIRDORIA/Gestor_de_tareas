import 'package:taskflow_workspaces/domain/repositories/workspace_gateway.dart';
import 'package:taskflow_workspaces/domain/usecases/workspace_usecases.dart';

class WorkspaceConfig {
  late final WorkspaceUseCases workspaceUseCases;

  WorkspaceConfig(WorkspaceGateway gateway) {
    workspaceUseCases = WorkspaceUseCases(gateway);
  }
}
