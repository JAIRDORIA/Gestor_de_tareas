import 'package:dartz/dartz.dart' show Either, Left, Right;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taskflow_workspaces/domain/entities/error/error_item.dart';
import 'package:taskflow_workspaces/domain/entities/workspace/ai_config.dart';
import 'package:taskflow_workspaces/domain/entities/workspace/workspace.dart';
import 'package:taskflow_workspaces/domain/entities/workspace/workspace_member.dart';
import 'package:taskflow_workspaces/domain/repositories/workspace_gateway.dart';
import 'package:taskflow_workspaces/infrastructure/config/database_helper.dart';
import 'package:taskflow_workspaces/infrastructure/entities/exceptions/base_exception.dart';
import 'package:taskflow_workspaces/infrastructure/helpers/exception_helper.dart';
import 'package:uuid/uuid.dart';
import 'package:flutter/material.dart';

const _activeWorkspaceKey = 'active_workspace_id';

class WorkspaceRepository implements WorkspaceGateway {
  final DatabaseHelper _dbHelper;
  final Uuid _uuid = const Uuid();

  WorkspaceRepository(this._dbHelper);

  @override
  Future<Either<ErrorItem, List<Workspace>>> getAll() async {
    try {
      final db = await _dbHelper.database;
      final rows = await db.query('workspaces');
      final workspaces = <Workspace>[];
      for (final row in rows) {
        final members = await _getMembers(row['workspaceId'] as String);
        workspaces.add(_toWorkspace(row, members));
      }
      return Right(workspaces);
    } catch (e) {
      return Left(ExceptionHelper.handle(
        DatabaseException(message: 'No se pudieron cargar los workspaces: $e'),
      ));
    }
  }

  @override
  Future<Either<ErrorItem, Workspace>> getById(String workspaceId) async {
    try {
      final db = await _dbHelper.database;
      final rows = await db.query(
        'workspaces',
        where: 'workspaceId = ?',
        whereArgs: [workspaceId],
      );
      if (rows.isEmpty) {
        return Left(ExceptionHelper.handle(
          const NotFoundException(message: 'Workspace no encontrado'),
        ));
      }
      final members = await _getMembers(workspaceId);
      return Right(_toWorkspace(rows.first, members));
    } catch (e) {
      return Left(ExceptionHelper.handle(
        DatabaseException(message: 'Error al buscar el workspace: $e'),
      ));
    }
  }

  @override
  Future<Either<ErrorItem, Workspace>> create(WorkspaceParams params) async {
    try {
      final db = await _dbHelper.database;
      final workspaceId = _uuid.v4();
      final createdAt = DateTime.now();
      const aiConfig = AIConfig();

      await db.insert('workspaces', {
        'workspaceId': workspaceId,
        'name': params.name,
        'ownerId': params.ownerId,
        'createdAt': createdAt.toIso8601String(),
        'colorTheme': params.colorTheme.toARGB32(),
        ...aiConfig.toMap(),
      });

      final ownerMember = WorkspaceMember(
        userId: params.ownerId,
        name: params.ownerId,
        role: WorkspaceRole.owner,
      );
      await db.insert('workspace_members', {
        ...ownerMember.toMap(),
        'workspaceId': workspaceId,
      });

      return Right(Workspace(
        workspaceId: workspaceId,
        name: params.name,
        ownerId: params.ownerId,
        members: [ownerMember],
        createdAt: createdAt,
        colorTheme: params.colorTheme,
        aiConfig: aiConfig,
      ));
    } catch (e) {
      return Left(ExceptionHelper.handle(
        DatabaseException(message: 'No se pudo crear el workspace: $e'),
      ));
    }
  }

  @override
  Future<Either<ErrorItem, Workspace>> update(Workspace workspace) async {
    try {
      final db = await _dbHelper.database;
      await db.update(
        'workspaces',
        {
          'name': workspace.name,
          'colorTheme': workspace.colorTheme.toARGB32(),
          ...workspace.aiConfig.toMap(),
        },
        where: 'workspaceId = ?',
        whereArgs: [workspace.workspaceId],
      );
      return Right(workspace);
    } catch (e) {
      return Left(ExceptionHelper.handle(
        DatabaseException(message: 'No se pudo actualizar el workspace: $e'),
      ));
    }
  }

  @override
  Future<Either<ErrorItem, bool>> delete(String workspaceId) async {
    try {
      final db = await _dbHelper.database;
      await db.delete('workspaces', where: 'workspaceId = ?', whereArgs: [workspaceId]);
      return const Right(true);
    } catch (e) {
      return Left(ExceptionHelper.handle(
        DatabaseException(message: 'No se pudo eliminar el workspace: $e'),
      ));
    }
  }

  @override
  Future<Either<ErrorItem, String?>> getActiveWorkspaceId() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return Right(prefs.getString(_activeWorkspaceKey));
    } catch (e) {
      return Left(ExceptionHelper.handle(
        DatabaseException(message: 'No se pudo leer el workspace activo: $e'),
      ));
    }
  }

  @override
  Future<Either<ErrorItem, bool>> setActiveWorkspaceId(String workspaceId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_activeWorkspaceKey, workspaceId);
      return const Right(true);
    } catch (e) {
      return Left(ExceptionHelper.handle(
        DatabaseException(message: 'No se pudo guardar el workspace activo: $e'),
      ));
    }
  }

  Future<List<WorkspaceMember>> _getMembers(String workspaceId) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'workspace_members',
      where: 'workspaceId = ?',
      whereArgs: [workspaceId],
    );
    return rows.map(WorkspaceMember.fromMap).toList();
  }

  Workspace _toWorkspace(Map<String, dynamic> row, List<WorkspaceMember> members) {
    return Workspace(
      workspaceId: row['workspaceId'] as String,
      name: row['name'] as String,
      ownerId: row['ownerId'] as String,
      members: members,
      createdAt: DateTime.parse(row['createdAt'] as String),
      colorTheme: Color(row['colorTheme'] as int),
      aiConfig: AIConfig.fromMap(row),
    );
  }
}