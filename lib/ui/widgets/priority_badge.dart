import 'package:flutter/material.dart';
import 'package:taskflow_workspaces/domain/entities/task/task.dart';

class PriorityBadge extends StatelessWidget {
  final PriorityLevel priority;

  const PriorityBadge({super.key, required this.priority});

  @override
  Widget build(BuildContext context) {
    final color = _color(priority);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        _label(priority),
        style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w600),
      ),
    );
  }

  Color _color(PriorityLevel priority) => switch (priority) {
        PriorityLevel.baja => Colors.green,
        PriorityLevel.media => Colors.blue,
        PriorityLevel.alta => Colors.orange,
        PriorityLevel.urgente => Colors.red,
      };

  String _label(PriorityLevel priority) => switch (priority) {
        PriorityLevel.baja => 'Baja',
        PriorityLevel.media => 'Media',
        PriorityLevel.alta => 'Alta',
        PriorityLevel.urgente => 'Urgente',
      };
}