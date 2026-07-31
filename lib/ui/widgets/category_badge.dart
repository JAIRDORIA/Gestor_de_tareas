import 'package:flutter/material.dart';
import 'package:taskflow_workspaces/domain/entities/task/task.dart';

class CategoryBadge extends StatelessWidget {
  final TaskCategory category;

  const CategoryBadge({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.blueGrey.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(_label(category), style: const TextStyle(fontSize: 12)),
    );
  }

  String _label(TaskCategory category) => switch (category) {
        TaskCategory.personal => 'Personal',
        TaskCategory.trabajo => 'Trabajo',
        TaskCategory.estudio => 'Estudio',
        TaskCategory.salud => 'Salud',
        TaskCategory.hogar => 'Hogar',
        TaskCategory.otro => 'Otro',
      };
}