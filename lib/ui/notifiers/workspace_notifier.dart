import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:taskflow_workspaces/config/service_locator.dart';
import 'package:taskflow_workspaces/domain/entities/workspace/workspace.dart';
import 'package:taskflow_workspaces/domain/usecases/workspace_usecases.dart';
import 'package:taskflow_workspaces/ui/states/workspace_state.dart';

/// Vive durante toda la vida de la app: es la fuente de verdad del
/// workspace activo, accesible desde cualquier pantalla vía `workspaceProvider`.
class WorkspaceNotifier extends StateNotifier<WorkspaceState> {
  final WorkspaceUseCases _workspaceUseCases;

  WorkspaceNotifier(this._workspaceUseCases) : super(WorkspaceState.initial()) {
    loadWorkspaces();
  }

  /// Carga los workspaces, sembrando 2 por defecto si la base está vacía
  /// (requisito 2.3.2), y restaura el activo persistido en shared_preferences.
  Future<void> loadWorkspaces() async {
    state = WorkspaceState(workspaces: state.workspaces, active: state.active, isLoading: true);

    final result = await _workspaceUseCases.getAll();
    await result.fold(
      (error) async {
        state = WorkspaceState(
          workspaces: state.workspaces,
          active: state.active,
          isLoading: false,
          errorMessage: error.message,
        );
      },
      (workspaces) async {
        var list = workspaces;
        if (list.isEmpty) {
          list = await _seedDefaultWorkspaces();
        }

        Workspace? active;
        if (list.isNotEmpty) {
          final activeIdResult = await _workspaceUseCases.getActiveWorkspaceId();
          final activeId = activeIdResult.fold((_) => null, (id) => id);

          for (final workspace in list) {
            if (workspace.workspaceId == activeId) {
              active = workspace;
              break;
            }
          }
          active ??= list.first;
          await _workspaceUseCases.setActiveWorkspaceId(active.workspaceId);
        }

        state = WorkspaceState(workspaces: list, active: active, isLoading: false);
      },
    );
  }

  /// Usado por el WorkspaceSwitcher para cambiar de espacio de trabajo.
  Future<void> switchWorkspace(String workspaceId) async {
    Workspace? target;
    for (final workspace in state.workspaces) {
      if (workspace.workspaceId == workspaceId) {
        target = workspace;
        break;
      }
    }
    if (target == null) return;

    await _workspaceUseCases.setActiveWorkspaceId(workspaceId);
    state = WorkspaceState(workspaces: state.workspaces, active: target, isLoading: false);
  }

  Future<List<Workspace>> _seedDefaultWorkspaces() async {
    const seeds = [
      WorkspaceParams(name: 'Personal', ownerId: 'demo-user', colorTheme: Color(0xFF6750A4)),
      WorkspaceParams(name: 'Trabajo', ownerId: 'demo-user', colorTheme: Color(0xFF2E7D32)),
    ];

    final created = <Workspace>[];
    for (final params in seeds) {
      final result = await _workspaceUseCases.create(params);
      result.fold((_) {}, created.add);
    }
    return created;
  }
}

final workspaceProvider = StateNotifierProvider<WorkspaceNotifier, WorkspaceState>(
  (ref) => WorkspaceNotifier(getIt<WorkspaceUseCases>()),
);