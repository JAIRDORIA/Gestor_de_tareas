import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:taskflow_workspaces/domain/entities/workspace/workspace.dart';
import 'package:taskflow_workspaces/ui/notifiers/workspace_notifier.dart';

/// Botón para el AppBar: muestra el workspace activo (nombre + color) y,
/// al tocarlo, abre un bottom sheet para cambiar entre los workspaces
/// persistidos (requisitos 2.3.2 y 2.3.5).
class WorkspaceSwitcher extends ConsumerWidget {
  const WorkspaceSwitcher({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(workspaceProvider);
    final active = state.active;

    if (active == null) {
      return const SizedBox.shrink();
    }

    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => _openSwitcher(context, ref, state.workspaces, active),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(radius: 8, backgroundColor: active.colorTheme),
            const SizedBox(width: 8),
            Text(active.name, style: const TextStyle(fontWeight: FontWeight.w600)),
            const Icon(Icons.expand_more, size: 20),
          ],
        ),
      ),
    );
  }

  void _openSwitcher(
    BuildContext context,
    WidgetRef ref,
    List<Workspace> workspaces,
    Workspace active,
  ) {
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Cambiar workspace', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            for (final workspace in workspaces)
              ListTile(
                leading: CircleAvatar(backgroundColor: workspace.colorTheme, radius: 10),
                title: Text(workspace.name),
                trailing: workspace.workspaceId == active.workspaceId
                    ? const Icon(Icons.check, color: Colors.green)
                    : null,
                onTap: () {
                  ref.read(workspaceProvider.notifier).switchWorkspace(workspace.workspaceId);
                  Navigator.pop(context);
                },
              ),
          ],
        ),
      ),
    );
  }
}