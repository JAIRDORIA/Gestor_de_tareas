import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:taskflow_workspaces/config/service_locator.dart';
import 'package:taskflow_workspaces/domain/entities/task/task.dart';
import 'package:taskflow_workspaces/domain/usecases/ai_usecases.dart';
import 'package:taskflow_workspaces/ui/notifiers/task_notifier.dart';
import 'package:taskflow_workspaces/ui/states/task_form_state.dart';

class TaskFormNotifier extends StateNotifier<TaskFormState> {
  final Ref _ref;
  final AIUseCases _aiUseCases;
  Timer? _debounce;
  bool _disposed = false;

  TaskFormNotifier(this._ref, this._aiUseCases, Task? existingTask)
      : super(TaskFormState(
          title: existingTask?.title ?? '',
          category: existingTask?.category ?? TaskCategory.otro,
          priority: existingTask?.priority ?? PriorityLevel.media,
          dueDate: existingTask?.dueDate,
          subtasks: existingTask?.subtasks ?? const [],
        ));

  @override
  void dispose() {
    _disposed = true;
    _debounce?.cancel();
    super.dispose();
  }

  void onTitleChanged(String value) {
    state = state.copyWith(title: value);
    _debounce?.cancel();

    if (value.trim().length < 3) {
      state = state.copyWith(suggestedSubtasks: []);
      return;
    }
    // Evita llamar a los servicios IA en cada tecla.
    _debounce = Timer(const Duration(milliseconds: 500), () => _runAI(value.trim()));
  }

  Future<void> _runAI(String title) async {
    final suggestion = await _aiUseCases.suggestSubtasks(title);
    final classification = await _aiUseCases.classify(title);
    if (_disposed) return;
    state = state.copyWith(
      suggestedSubtasks: suggestion.suggestedSubtasks,
      category: classification.category,
      priority: classification.priority,
    );
  }

  void toggleSubtask(String subtask) {
    final current = List<String>.from(state.subtasks);
    current.contains(subtask) ? current.remove(subtask) : current.add(subtask);
    state = state.copyWith(subtasks: current);
  }

  void setCategory(TaskCategory category) => state = state.copyWith(category: category);

  void setPriority(PriorityLevel priority) => state = state.copyWith(priority: priority);

  void setDueDate(DateTime date) => state = state.copyWith(dueDate: date);

  Future<String?> save({required String workspaceId, Task? existingTask}) async {
    if (!state.isValid) {
      state = state.copyWith(errorMessage: 'El título debe tener al menos 3 caracteres');
      return state.errorMessage;
    }

    state = state.copyWith(isSaving: true);
    final error = await _ref.read(taskProvider.notifier).saveTask(
          workspaceId: workspaceId,
          title: state.title,
          category: state.category,
          priority: state.priority,
          dueDate: state.dueDate,
          subtasks: state.subtasks,
          existingTask: existingTask,
        );
    if (_disposed) return error;
    state = state.copyWith(isSaving: false, errorMessage: error);
    return error;
  }
}

final taskFormProvider = StateNotifierProvider.autoDispose
    .family<TaskFormNotifier, TaskFormState, Task?>(
  (ref, existingTask) => TaskFormNotifier(ref, getIt<AIUseCases>(), existingTask),
);