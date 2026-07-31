import 'package:flutter/material.dart';
import 'package:taskflow_workspaces/domain/entities/task/task.dart';
import 'package:taskflow_workspaces/ui/widgets/category_badge.dart';
import 'package:taskflow_workspaces/ui/widgets/priority_badge.dart';

class TaskCard extends StatelessWidget {
  final Task task;
  final VoidCallback onToggle;
  final VoidCallback onTap;

  const TaskCard({
    super.key,
    required this.task,
    required this.onToggle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ListTile(
        onTap: onTap,
        leading: AnimatedScale(
          scale: task.isCompleted ? 1.15 : 1.0,
          duration: const Duration(milliseconds: 200),
          child: Checkbox(value: task.isCompleted, onChanged: (_) => onToggle()),
        ),
        title: Text(
          task.title,
          style: TextStyle(
            decoration: task.isCompleted ? TextDecoration.lineThrough : null,
            color: task.isCompleted ? Colors.grey : null,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              CategoryBadge(category: task.category),
              PriorityBadge(priority: task.priority),
              if (task.dueDate != null)
                Chip(
                  label: Text(_formatDate(task.dueDate!)),
                  visualDensity: VisualDensity.compact,
                ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
}