import 'dart:async';

import 'package:flutter/material.dart';
import 'package:taskflow_workspaces/config/ai_feature_config.dart';
import 'package:taskflow_workspaces/config/service_locator.dart';
import 'package:taskflow_workspaces/config/task_config.dart';
import 'package:taskflow_workspaces/domain/entities/task/task.dart';
import 'package:taskflow_workspaces/ui/helpers/base_state.dart';
import 'package:taskflow_workspaces/ui/pages/task/interfaces/task_interface.dart';
import 'package:taskflow_workspaces/ui/pages/task/models/task_form_model.dart';
import 'package:taskflow_workspaces/ui/pages/task/models/task_screen_arguments.dart';
import 'package:taskflow_workspaces/ui/pages/task/presenter/task_presenter.dart';
import 'package:taskflow_workspaces/ui/widgets/app_loading.dart';
import 'package:taskflow_workspaces/ui/widgets/app_toast.dart';

class AddEditTaskScreen extends StatefulWidget {
  final TaskScreenArguments arguments;

  const AddEditTaskScreen({super.key, required this.arguments});

  @override
  State<AddEditTaskScreen> createState() => _AddEditTaskScreenState();
}

class _AddEditTaskScreenState extends State<AddEditTaskScreen>
    with SafeStateMixin
    implements TaskInterface {
  late final AppLoading _loading;
  late final TaskPresenter _presenter;
  late final TextEditingController _titleController;

  TaskFormModel _formModel = const TaskFormModel();
  List<String> _suggestedSubtasks = [];
  Timer? _debounce;

  bool get _isEditing => widget.arguments.existingTask != null;

  @override
  void initState() {
    super.initState();
    _loading = AppLoading();
    _presenter = TaskPresenter(this, getIt<TaskConfig>(), getIt<AIFeatureConfig>());

    final existing = widget.arguments.existingTask;
    _formModel = TaskFormModel(
      title: existing?.title ?? '',
      category: existing?.category ?? TaskCategory.otro,
      priority: existing?.priority ?? PriorityLevel.media,
      dueDate: existing?.dueDate,
      subtasks: existing?.subtasks ?? const [],
    );
    _titleController = TextEditingController(text: _formModel.title);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _titleController.dispose();
    super.dispose();
  }

  void _onTitleChanged(String value) {
    _formModel = _formModel.copyWith(title: value);
    _debounce?.cancel();
    if (value.trim().length < 3) {
      safeSetState(() => _suggestedSubtasks = []);
      return;
    }
    // Debounce: evita llamar a los servicios IA en cada tecla.
    _debounce = Timer(const Duration(milliseconds: 500), () => _runAI(value.trim()));
  }

  Future<void> _runAI(String title) async {
    final suggestion = await _presenter.getSuggestions(title);
    final classification = await _presenter.classify(title);
    if (!mounted) return;
    safeSetState(() {
      _suggestedSubtasks = suggestion.suggestedSubtasks;
      _formModel = _formModel.copyWith(
        category: classification.category,
        priority: classification.priority,
      );
    });
  }

  void _toggleSubtask(String subtask) {
    final current = List<String>.from(_formModel.subtasks);
    current.contains(subtask) ? current.remove(subtask) : current.add(subtask);
    safeSetState(() => _formModel = _formModel.copyWith(subtasks: current));
  }

  Future<void> _pickDueDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _formModel.dueDate ?? DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 730)),
    );
    if (picked != null) {
      safeSetState(() => _formModel = _formModel.copyWith(dueDate: picked));
    }
  }

  // ── Interface ──────────────────────────────────────────────

  @override
  void showLoading() => _loading.show(context);

  @override
  void hideLoading() => _loading.hide();

  @override
  void onTaskError(String message) => AppToast.show(context, message, AppToastStatus.error);

  @override
  void onTasksLoaded(List<Task> tasks) {}

  @override
  void onTaskSaved(Task task) {
    AppToast.show(context, 'Guardado correctamente', AppToastStatus.success);
    Navigator.pop(context, true);
  }

  @override
  void onTaskDeleted(String taskId) {}

  // ── Build ──────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Editar tarea' : 'Nueva tarea')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Título de la tarea',
                hintText: 'Mínimo 3 caracteres',
              ),
              onChanged: _onTitleChanged,
            ),
            const SizedBox(height: 16),
            if (_suggestedSubtasks.isNotEmpty) ...[
              const Text('Sugerencias IA (Patrón 1)', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _suggestedSubtasks
                    .map((subtask) => FilterChip(
                          label: Text(subtask),
                          selected: _formModel.subtasks.contains(subtask),
                          onSelected: (_) => _toggleSubtask(subtask),
                        ))
                    .toList(),
              ),
              const SizedBox(height: 16),
            ],
            if (_formModel.subtasks.isNotEmpty) ...[
              const Text('Subtareas agregadas', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _formModel.subtasks
                    .map((subtask) => Chip(label: Text(subtask), onDeleted: () => _toggleSubtask(subtask)))
                    .toList(),
              ),
              const SizedBox(height: 16),
            ],
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<TaskCategory>(
                    value: _formModel.category,
                    decoration: const InputDecoration(labelText: 'Categoría (Patrón 2)'),
                    items: TaskCategory.values
                        .map((c) => DropdownMenuItem(value: c, child: Text(c.name)))
                        .toList(),
                    onChanged: (value) {
                      if (value != null) safeSetState(() => _formModel = _formModel.copyWith(category: value));
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<PriorityLevel>(
                    value: _formModel.priority,
                    decoration: const InputDecoration(labelText: 'Prioridad'),
                    items: PriorityLevel.values
                        .map((p) => DropdownMenuItem(value: p, child: Text(p.name)))
                        .toList(),
                    onChanged: (value) {
                      if (value != null) safeSetState(() => _formModel = _formModel.copyWith(priority: value));
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                _formModel.dueDate == null
                    ? 'Sin fecha límite'
                    : 'Fecha límite: ${_formModel.dueDate!.day}/${_formModel.dueDate!.month}/${_formModel.dueDate!.year}',
              ),
              trailing: const Icon(Icons.calendar_month),
              onTap: _pickDueDate,
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () => _presenter.saveTask(
                workspaceId: widget.arguments.workspaceId,
                formModel: _formModel,
                existingTask: widget.arguments.existingTask,
              ),
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );
  }
}