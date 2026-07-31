import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:taskflow_workspaces/domain/entities/task/task.dart';
import 'package:taskflow_workspaces/ui/notifiers/task_notifier.dart';
import 'package:taskflow_workspaces/ui/notifiers/workspace_notifier.dart';
import 'package:taskflow_workspaces/ui/pages/task/add_edit_task_screen.dart';
import 'package:taskflow_workspaces/ui/widgets/task_card.dart';
import 'package:taskflow_workspaces/ui/widgets/workspace_switcher.dart';

class TaskListScreen extends ConsumerWidget {
  static const String route = '/tasks';

  const TaskListScreen({super.key});

  List<Task> _applyFilters(List<Task> tasks, TaskCategory? category, PriorityLevel? priority) {
    return tasks.where((task) {
      final matchesCategory = category == null || task.category == category;
      final matchesPriority = priority == null || task.priority == priority;
      return matchesCategory && matchesPriority;
    }).toList();
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref, Task task) async {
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

    final error = await ref.read(taskProvider.notifier).deleteTask(task.taskId);
    if (!context.mounted) return;

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('"${task.title}" eliminada'),
        action: SnackBarAction(
          label: 'Deshacer',
          onPressed: () => ref.read(taskProvider.notifier).restoreTask(task),
        ),
      ),
    );
  }

  void _openForm(BuildContext context, String workspaceId, {Task? existingTask}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddEditTaskScreen(workspaceId: workspaceId, existingTask: existingTask),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final taskState = ref.watch(taskProvider);
    final workspaceState = ref.watch(workspaceProvider);
    final categoryFilter = ref.watch(categoryFilterProvider);
    final priorityFilter = ref.watch(priorityFilterProvider);
    final filteredTasks = _applyFilters(taskState.tasks, categoryFilter, priorityFilter);
    final activeWorkspaceId = workspaceState.active?.workspaceId;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tareas'),
        backgroundColor: workspaceState.active?.colorTheme.withValues(alpha: 0.15),
        actions: const [WorkspaceSwitcher(), SizedBox(width: 8)],
      ),
      body: Column(
        children: [
          _Filters(categoryFilter: categoryFilter, priorityFilter: priorityFilter),
          Expanded(
            child: taskState.isLoading
                ? const Center(child: CircularProgressIndicator())
                : taskState.errorMessage != null
                    ? Center(child: Text(taskState.errorMessage!))
                    : filteredTasks.isEmpty
                        ? const Center(child: Text('Sin tareas todavía'))
                        : ListView.builder(
                            itemCount: filteredTasks.length,
                            itemBuilder: (context, index) {
                              final task = filteredTasks[index];
                              return Dismissible(
                                key: ValueKey(task.taskId),
                                direction: DismissDirection.endToStart,
                                confirmDismiss: (_) async {
                                  await _confirmDelete(context, ref, task);
                                  return false; // la lista se actualiza vía el notifier
                                },
                                background: Container(
                                  color: Colors.red,
                                  alignment: Alignment.centerRight,
                                  padding: const EdgeInsets.only(right: 20),
                                  child: const Icon(Icons.delete, color: Colors.white),
                                ),
                                child: TaskCard(
                                  task: task,
                                  onToggle: () => ref.read(taskProvider.notifier).toggleCompleted(task),
                                  onTap: activeWorkspaceId == null
                                      ? () {}
                                      : () => _openForm(context, activeWorkspaceId, existingTask: task),
                                ),
                              );
                            },
                          ),
          ),
        ],
      ),
      floatingActionButton: activeWorkspaceId == null
          ? null
          : FloatingActionButton(
              onPressed: () => _openForm(context, activeWorkspaceId),
              child: const Icon(Icons.add),
            ),
    );
  }
}

class _Filters extends ConsumerWidget {
  final TaskCategory? categoryFilter;
  final PriorityLevel? priorityFilter;

  const _Filters({required this.categoryFilter, required this.priorityFilter});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: DropdownButtonFormField<TaskCategory?>(
              value: categoryFilter,
              decoration: const InputDecoration(labelText: 'Categoría', isDense: true),
              items: [
                const DropdownMenuItem(value: null, child: Text('Todas')),
                ...TaskCategory.values.map((c) => DropdownMenuItem(value: c, child: Text(c.name))),
              ],
              onChanged: (value) => ref.read(categoryFilterProvider.notifier).state = value,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: DropdownButtonFormField<PriorityLevel?>(
              value: priorityFilter,
              decoration: const InputDecoration(labelText: 'Prioridad', isDense: true),
              items: [
                const DropdownMenuItem(value: null, child: Text('Todas')),
                ...PriorityLevel.values.map((p) => DropdownMenuItem(value: p, child: Text(p.name))),
              ],
              onChanged: (value) => ref.read(priorityFilterProvider.notifier).state = value,
            ),
          ),
        ],
      ),
    );
  }
}