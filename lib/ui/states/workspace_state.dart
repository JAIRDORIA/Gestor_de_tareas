import 'package:taskflow_workspaces/domain/entities/workspace/workspace.dart';

class WorkspaceState {
  final List<Workspace> workspaces;
  final Workspace? active;
  final bool isLoading;
  final String? errorMessage;

  const WorkspaceState({
    this.workspaces = const [],
    this.active,
    this.isLoading = false,
    this.errorMessage,
  });

  factory WorkspaceState.initial() => const WorkspaceState(isLoading: true);
}
