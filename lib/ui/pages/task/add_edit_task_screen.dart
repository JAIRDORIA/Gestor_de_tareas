import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:taskflow_workspaces/domain/entities/task/task.dart';
import 'package:taskflow_workspaces/ui/notifiers/task_form_notifier.dart';

class AddEditTaskScreen extends ConsumerStatefulWidget {
  final String workspaceId;
  final Task? existingTask;

  const AddEditTaskScreen({super.key, required this.workspaceId, this.existingTask});

  @override
  ConsumerState<AddEditTaskScreen> createState() => _AddEditTaskScreenState();
}

class _AddEditTaskScreenState extends ConsumerState<AddEditTaskScreen> {
  late final TextEditingController _titleController;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.existingTask?.title ?? '');
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _pickDueDate(TaskFormNotifier notifier, DateTime? current) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: current ?? DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 730)),
    );
    if (picked != null) notifier.setDueDate(picked);
  }

  Future<void> _save(TaskFormNotifier notifier) async {
    final error = await notifier.save(workspaceId: widget.workspaceId, existingTask: widget.existingTask);
    if (!mounted) return;
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final formState = ref.watch(taskFormProvider(widget.existingTask));
    final notifier = ref.read(taskFormProvider(widget.existingTask).notifier);
    final isEditing = widget.existingTask != null;

    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Editar tarea' : 'Nueva tarea')),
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
              onChanged: notifier.onTitleChanged,
            ),
            const SizedBox(height: 16),
            if (formState.suggestedSubtasks.isNotEmpty) ...[
              const Text('Sugerencias IA (Patrón 1)', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: formState.suggestedSubtasks
                    .map((subtask) => FilterChip(
                          label: Text(subtask),
                          selected: formState.subtasks.contains(subtask),
                          onSelected: (_) => notifier.toggleSubtask(subtask),
                        ))
                    .toList(),
              ),
              const SizedBox(height: 16),
            ],
            if (formState.subtasks.isNotEmpty) ...[
              const Text('Subtareas agregadas', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: formState.subtasks
                    .map((subtask) => Chip(label: Text(subtask), onDeleted: () => notifier.toggleSubtask(subtask)))
                    .toList(),
              ),
              const SizedBox(height: 16),
            ],
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<TaskCategory>(
                    value: formState.category,
                    decoration: const InputDecoration(labelText: 'Categoría (Patrón 2)'),
                    items: TaskCategory.values
                        .map((c) => DropdownMenuItem(value: c, child: Text(c.name)))
                        .toList(),
                    onChanged: (value) {
                      if (value != null) notifier.setCategory(value);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<PriorityLevel>(
                    value: formState.priority,
                    decoration: const InputDecoration(labelText: 'Prioridad'),
                    items: PriorityLevel.values
                        .map((p) => DropdownMenuItem(value: p, child: Text(p.name)))
                        .toList(),
                    onChanged: (value) {
                      if (value != null) notifier.setPriority(value);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                formState.dueDate == null
                    ? 'Sin fecha límite'
                    : 'Fecha límite: ${formState.dueDate!.day}/${formState.dueDate!.month}/${formState.dueDate!.year}',
              ),
              trailing: const Icon(Icons.calendar_month),
              onTap: () => _pickDueDate(notifier, formState.dueDate),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: formState.isSaving ? null : () => _save(notifier),
              child: formState.isSaving
                  ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Guardar'),
            ),
          ],
        ),
      ),
    );
  }
}