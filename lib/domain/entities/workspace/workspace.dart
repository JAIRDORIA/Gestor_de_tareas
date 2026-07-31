import 'package:flutter/material.dart';
import 'package:taskflow_workspaces/domain/entities/workspace/workspace_member.dart';
import 'package:taskflow_workspaces/domain/entities/workspace/ai_config.dart';

class Workspace {
  final String workspaceId;
  final String name;
  final String ownerId;
  final List<WorkspaceMember> members;
  final DateTime createdAt;
  final Color colorTheme;
  final AIConfig aiConfig;

  const Workspace({
    required this.workspaceId,
    required this.name,
    required this.ownerId,
    required this.members,
    required this.createdAt,
    required this.colorTheme,
    required this.aiConfig,
  });

  Workspace copyWith({
    String? workspaceId,
    String? name,
    String? ownerId,
    List<WorkspaceMember>? members,
    DateTime? createdAt,
    Color? colorTheme,
    AIConfig? aiConfig,
  }) {
    return Workspace(
      workspaceId: workspaceId ?? this.workspaceId,
      name: name ?? this.name,
      ownerId: ownerId ?? this.ownerId,
      members: members ?? this.members,
      createdAt: createdAt ?? this.createdAt,
      colorTheme: colorTheme ?? this.colorTheme,
      aiConfig: aiConfig ?? this.aiConfig,
    );
  }
}

class WorkspaceParams {
  final String name;
  final String ownerId;
  final Color colorTheme;

  const WorkspaceParams({
    required this.name,
    required this.ownerId,
    required this.colorTheme,
  });
}