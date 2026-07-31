import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:taskflow_workspaces/config/service_locator.dart';
import 'package:taskflow_workspaces/domain/entities/task/task.dart';
import 'package:taskflow_workspaces/domain/usecases/task_usecases.dart';
import 'package:taskflow_workspaces/ui/notifiers/workspace_notifier.dart';
import 'package:taskflow_workspaces/ui/states/task_list_state.dart';
import 'package:taskflow_workspaces/ui/states/workspace_state.dart';

/// Toda la carga, mutación y sincronización con el workspace activo vive
/// aquí — fuera de cualquier widget. Reemplaza el antiguo TaskPresenter.
class TaskNotifier extends StateNotifier<TaskListState> {
  final Ref _ref;
  final TaskUseCases _taskUseCases;
  String? _workspaceId;

  TaskNotifier(this._ref, this._taskUseCases) : super(TaskListState.initial()) {
    final activeWorkspace = _ref.read(workspaceProvider).active;
    if (activeWorkspace != null) {
      _loadForWorkspace(activeWorkspace.workspaceId);
    }

    // Se re-sincroniza solo si cambia el workspace activo.
    _ref.listen<WorkspaceState>(workspaceProvider, (previous, next) {
      final activeId = next.active?.workspaceId;
      if (activeId != null && activeId != _workspaceId) {
        _loadForWorkspace(activeId);
      }
    });
  }

  Future<void> _loadForWorkspace(String workspaceId) async {
    _workspaceId = workspaceId;
    state = TaskListState(tasks: state.tasks, isLoading: true);

    final result = await _taskUseCases.getAllByWorkspace(workspaceId);
    result.fold(
      (error) => state = TaskListState(isLoading: false, errorMessage: error.message),
      (tasks) => state = TaskListState(tasks: tasks, isLoading: false),
    );
  }

  Future<void> toggleCompleted(Task task) async {
    final updated = task.copyWith(isCompleted: !task.isCompleted);
    final result = await _taskUseCases.update(updated);
    result.fold(
      (error) => state = TaskListState(tasks: state.tasks, errorMessage: error.message),
      (saved) {
        final tasks = [for (final t in state.tasks) t.taskId == saved.taskId ? saved : t];
        state = TaskListState(tasks: tasks);
      },
    );
  }

  /// Devuelve un mensaje de error si algo falla, o null si fue exitoso.
  Future<String?> deleteTask(String taskId) async {
    final result = await _taskUseCases.delete(taskId);
    return result.fold(
      (error) => error.message,
      (_) {
        final tasks = state.tasks.where((t) => t.taskId != taskId).toList();
        state = TaskListState(tasks: tasks);
        return null;
      },
    );
  }

  /// Recrea una tarea eliminada (botón "Deshacer"). Queda con un taskId
  /// nuevo: es una recreación, no una restauración literal de la fila.
  Future<void> restoreTask(Task task) async {
    final params = TaskParams(
      workspaceId: task.workspaceId,
      title: task.title,
      category: task.category,
      priority: task.priority,
      dueDate: task.dueDate,
      subtasks: task.subtasks,
    );
    final result = await _taskUseCases.create(params);
    result.fold(
      (error) => state = TaskListState(tasks: state.tasks, errorMessage: error.message),
      (created) => state = TaskListState(tasks: [...state.tasks, created]),
    );
  }

  /// Usado por TaskFormNotifier al guardar. Devuelve un mensaje de error
  /// o null si fue exitoso, y actualiza la lista en memoria sin recargar.
  Future<String?> saveTask({
    required String workspaceId,
    required String title,
    required TaskCategory category,
    required PriorityLevel priority,
    DateTime? dueDate,
    required List<String> subtasks,
    Task? existingTask,
  }) async {
    if (title.trim().length < 3) {
      return 'El título debe tener al menos 3 caracteres';
    }

    if (existingTask == null) {
      final params = TaskParams(
        workspaceId: workspaceId,
        title: title.trim(),
        category: category,
        priority: priority,
        dueDate: dueDate,
        subtasks: subtasks,
      );
      final result = await _taskUseCases.create(params);
      return result.fold(
        (error) => error.message,
        (created) {
          state = TaskListState(tasks: [...state.tasks, created]);
          return null;
        },
      );
    }

    final updated = existingTask.copyWith(
      title: title.trim(),
      category: category,
      priority: priority,
      dueDate: dueDate,
      subtasks: subtasks,
    );
    final result = await _taskUseCases.update(updated);
    return result.fold(
      (error) => error.message,
      (saved) {
        final tasks = [for (final t in state.tasks) t.taskId == saved.taskId ? saved : t];
        state = TaskListState(tasks: tasks);
        return null;
      },
    );
  }
}

final taskProvider = StateNotifierProvider<TaskNotifier, TaskListState>(
  (ref) => TaskNotifier(ref, getIt<TaskUseCases>()),
);

/// Filtros como estado de Riverpod — nada de setState en la pantalla.
final categoryFilterProvider = StateProvider<TaskCategory?>((ref) => null);
final priorityFilterProvider = StateProvider<PriorityLevel?>((ref) => null);