import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:taskflow_workspaces/config/ai_feature_config.dart';
import 'package:taskflow_workspaces/config/service_locator.dart';
import 'package:taskflow_workspaces/config/task_config.dart';
import 'package:taskflow_workspaces/domain/entities/task/task.dart';
import 'package:taskflow_workspaces/ui/helpers/base_state.dart';
import 'package:taskflow_workspaces/ui/notifiers/workspace_notifier.dart';
import 'package:taskflow_workspaces/ui/pages/task/add_edit_task_screen.dart';
import 'package:taskflow_workspaces/ui/pages/task/interfaces/task_interface.dart';
import 'package:taskflow_workspaces/ui/pages/task/models/task_screen_arguments.dart';
import 'package:taskflow_workspaces/ui/pages/task/presenter/task_presenter.dart';
import 'package:taskflow_workspaces/ui/widgets/app_loading.dart';
import 'package:taskflow_workspaces/ui/widgets/app_toast.dart';
import 'package:taskflow_workspaces/ui/widgets/task_card.dart';
import 'package:taskflow_workspaces/ui/widgets/workspace_switcher.dart';

class TaskListScreen extends ConsumerStatefulWidget {
  static const String route = '/tasks';

  const TaskListScreen({super.key});

  @override
  ConsumerState<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends ConsumerState<TaskListScreen>
    with SafeStateMixin
    implements TaskInterface {
  late final AppLoading _loading;
  late final TaskPresenter _presenter;

  List<Task> _tasks = [];
  TaskCategory? _categoryFilter;
  PriorityLevel? _priorityFilter;
  String? _currentWorkspaceId;

  @override
  void initState() {
    super.initState();
    _loading = AppLoading();
    _presenter = TaskPresenter(this, getIt<TaskConfig>(), getIt<AIFeatureConfig>());
  }

  void _loadForWorkspace(String workspaceId) {
    _currentWorkspaceId = workspaceId;
    _presenter.loadTasks(workspaceId);
  }

  // ── Interface ──────────────────────────────────────────────

  @override
  void showLoading() => _loading.show(context);

  @override
  void hideLoading() => _loading.hide();

  @override
  void onTaskError(String message) => AppToast.show(context, message, AppToastStatus.error);

  @override
  void onTasksLoaded(List<Task> tasks) => safeSetState(() => _tasks = tasks);

  @override
  void onTaskSaved(Task task) {
    if (_currentWorkspaceId != null) _presenter.loadTasks(_currentWorkspaceId!);
  }

  @override
  void onTaskDeleted(String taskId) {
    safeSetState(() => _tasks.removeWhere((t) => t.taskId == taskId));
  }

  // ── Filtro (solo presentación; la lista guardada no cambia) ──

  List<Task> get _filteredTasks => _tasks.where((task) {
        final matchesCategory = _categoryFilter == null || task.category == _categoryFilter;
        final matchesPriority = _priorityFilter == null || task.priority == _priorityFilter;
        return matchesCategory && matchesPriority;
      }).toList();

  Future<void> _confirmDelete(Task task) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Eliminar tarea'),
        content: Text('¿Eliminar "${task.title}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Eliminar')),
        ],
      ),
    );
    if (confirmed != true) return;

    _presenter.deleteTask(task.taskId);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('"${task.title}" eliminada'),
        action: SnackBarAction(label: 'Deshacer', onPressed: () => _presenter.restoreTask(task)),
      ),
    );
  }

  Future<void> _openForm({Task? existingTask}) async {
    if (_currentWorkspaceId == null) return;
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AddEditTaskScreen(
          arguments: TaskScreenArguments(workspaceId: _currentWorkspaceId!, existingTask: existingTask),
        ),
      ),
    );
    if (saved == true) _presenter.loadTasks(_currentWorkspaceId!);
  }

  // ── Build ──────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    ref.listen(workspaceProvider, (previous, next) {
      final activeId = next.active?.workspaceId;
      if (activeId != null && activeId != _currentWorkspaceId) {
        _loadForWorkspace(activeId);
      }
    });

    final workspaceState = ref.watch(workspaceProvider);
    if (_currentWorkspaceId == null && workspaceState.active != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _loadForWorkspace(workspaceState.active!.workspaceId);
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tareas'),
        backgroundColor: workspaceState.active?.colorTheme.withValues(alpha: 0.15),
        actions: const [WorkspaceSwitcher(), SizedBox(width: 8)],
      ),
      body: Column(
        children: [
          _buildFilters(),
          Expanded(
            child: _filteredTasks.isEmpty
                ? const Center(child: Text('Sin tareas todavía'))
                : ListView.builder(
                    itemCount: _filteredTasks.length,
                    itemBuilder: (context, index) {
                      final task = _filteredTasks[index];
                      return Dismissible(
                        key: ValueKey(task.taskId),
                        direction: DismissDirection.endToStart,
                        confirmDismiss: (_) async {
                          await _confirmDelete(task);
                          return false; // la lista se actualiza vía onTaskDeleted
                        },
                        background: Container(
                          color: Colors.red,
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        child: TaskCard(
                          task: task,
                          onToggle: () => _presenter.toggleCompleted(task),
                          onTap: () => _openForm(existingTask: task),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildFilters() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: DropdownButtonFormField<TaskCategory?>(
              value: _categoryFilter,
              decoration: const InputDecoration(labelText: 'Categoría', isDense: true),
              items: [
                const DropdownMenuItem(value: null, child: Text('Todas')),
                ...TaskCategory.values.map((c) => DropdownMenuItem(value: c, child: Text(c.name))),
              ],
              onChanged: (value) => safeSetState(() => _categoryFilter = value),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: DropdownButtonFormField<PriorityLevel?>(
              value: _priorityFilter,
              decoration: const InputDecoration(labelText: 'Prioridad', isDense: true),
              items: [
                const DropdownMenuItem(value: null, child: Text('Todas')),
                ...PriorityLevel.values.map((p) => DropdownMenuItem(value: p, child: Text(p.name))),
              ],
              onChanged: (value) => safeSetState(() => _priorityFilter = value),
            ),
          ),
        ],
      ),
    );
  }
}