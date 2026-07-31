import 'package:taskflow_workspaces/config/ai_feature_config.dart';
import 'package:taskflow_workspaces/config/task_config.dart';
import 'package:taskflow_workspaces/domain/entities/ai/ai_suggestion.dart';
import 'package:taskflow_workspaces/domain/entities/ai/task_classification.dart';
import 'package:taskflow_workspaces/domain/entities/task/task.dart';
import 'package:taskflow_workspaces/ui/pages/task/interfaces/task_interface.dart';
import 'package:taskflow_workspaces/ui/pages/task/models/task_form_model.dart';

class TaskPresenter {
  final TaskInterface _interface;
  final TaskConfig _taskConfig;
  final AIFeatureConfig _aiConfig;

  TaskPresenter(this._interface, this._taskConfig, this._aiConfig);

  Future<void> loadTasks(String workspaceId) async {
    _interface.showLoading();
    final result = await _taskConfig.taskUseCases.getAllByWorkspace(workspaceId);
    result.fold(
      (error) {
        _interface.hideLoading();
        _interface.onTaskError(error.message);
      },
      (tasks) {
        _interface.hideLoading();
        _interface.onTasksLoaded(tasks);
      },
    );
  }

  Future<void> toggleCompleted(Task task) async {
    final updated = task.copyWith(isCompleted: !task.isCompleted);
    final result = await _taskConfig.taskUseCases.update(updated);
    result.fold(
      (error) => _interface.onTaskError(error.message),
      (saved) => _interface.onTaskSaved(saved),
    );
  }

  Future<void> deleteTask(String taskId) async {
    final result = await _taskConfig.taskUseCases.delete(taskId);
    result.fold(
      (error) => _interface.onTaskError(error.message),
      (_) => _interface.onTaskDeleted(taskId),
    );
  }

  /// Recrea una tarea eliminada (usado por "Deshacer" en el snackbar).
  /// El nuevo registro queda con un taskId distinto: es una recreación,
  /// no una restauración literal de la fila borrada.
  Future<void> restoreTask(Task task) async {
    final params = TaskParams(
      workspaceId: task.workspaceId,
      title: task.title,
      category: task.category,
      priority: task.priority,
      dueDate: task.dueDate,
      subtasks: task.subtasks,
    );
    final result = await _taskConfig.taskUseCases.create(params);
    result.fold(
      (error) => _interface.onTaskError(error.message),
      (created) => _interface.onTaskSaved(created),
    );
  }

  /// Patrón 1 — AI Task Suggester
  Future<AISuggestion> getSuggestions(String title) =>
      _aiConfig.aiUseCases.suggestSubtasks(title);

  /// Patrón 2 — Smart Task Classifier
  Future<TaskClassification> classify(String title) =>
      _aiConfig.aiUseCases.classify(title);

  Future<void> saveTask({
    required String workspaceId,
    required TaskFormModel formModel,
    Task? existingTask,
  }) async {
    if (!formModel.isValid) {
      _interface.onTaskError('El título debe tener al menos 3 caracteres');
      return;
    }

    _interface.showLoading();

    if (existingTask == null) {
      final params = TaskParams(
        workspaceId: workspaceId,
        title: formModel.title.trim(),
        category: formModel.category,
        priority: formModel.priority,
        dueDate: formModel.dueDate,
        subtasks: formModel.subtasks,
      );
      final result = await _taskConfig.taskUseCases.create(params);
      result.fold(
        (error) {
          _interface.hideLoading();
          _interface.onTaskError(error.message);
        },
        (task) {
          _interface.hideLoading();
          _interface.onTaskSaved(task);
        },
      );
    } else {
      final updated = existingTask.copyWith(
        title: formModel.title.trim(),
        category: formModel.category,
        priority: formModel.priority,
        dueDate: formModel.dueDate,
        subtasks: formModel.subtasks,
      );
      final result = await _taskConfig.taskUseCases.update(updated);
      result.fold(
        (error) {
          _interface.hideLoading();
          _interface.onTaskError(error.message);
        },
        (task) {
          _interface.hideLoading();
          _interface.onTaskSaved(task);
        },
      );
    }
  }
}