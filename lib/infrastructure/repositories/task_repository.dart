import 'dart:convert';
import 'package:dartz/dartz.dart' show Either, Left, Right;
import 'package:taskflow_workspaces/domain/entities/error/error_item.dart';
import 'package:taskflow_workspaces/domain/entities/task/task.dart';
import 'package:taskflow_workspaces/domain/repositories/task_gateway.dart';
import 'package:taskflow_workspaces/infrastructure/config/database_helper.dart';
import 'package:taskflow_workspaces/infrastructure/entities/exceptions/base_exception.dart';
import 'package:taskflow_workspaces/infrastructure/helpers/exception_helper.dart';
import 'package:uuid/uuid.dart';

class TaskRepository implements TaskGateway {
  final DatabaseHelper _dbHelper;
  final Uuid _uuid = const Uuid();

  TaskRepository(this._dbHelper);

  @override
  Future<Either<ErrorItem, List<Task>>> getAllByWorkspace(String workspaceId) async {
    try {
      final db = await _dbHelper.database;
      final rows = await db.query(
        'tasks',
        where: 'workspaceId = ?',
        whereArgs: [workspaceId],
        orderBy: 'createdAt DESC',
      );
      return Right(rows.map(_toTask).toList());
    } catch (e) {
      return Left(ExceptionHelper.handle(
        DatabaseException(message: 'No se pudieron cargar las tareas: $e'),
      ));
    }
  }

  @override
  Future<Either<ErrorItem, Task>> getById(String taskId) async {
    try {
      final db = await _dbHelper.database;
      final rows = await db.query('tasks', where: 'taskId = ?', whereArgs: [taskId]);
      if (rows.isEmpty) {
        return Left(ExceptionHelper.handle(
          const NotFoundException(message: 'Tarea no encontrada'),
        ));
      }
      return Right(_toTask(rows.first));
    } catch (e) {
      return Left(ExceptionHelper.handle(
        DatabaseException(message: 'Error al buscar la tarea: $e'),
      ));
    }
  }

  @override
  Future<Either<ErrorItem, Task>> create(TaskParams params) async {
    try {
      final db = await _dbHelper.database;
      final task = Task(
        taskId: _uuid.v4(),
        workspaceId: params.workspaceId,
        title: params.title,
        category: params.category,
        priority: params.priority,
        dueDate: params.dueDate,
        subtasks: params.subtasks,
        createdAt: DateTime.now(),
      );
      await db.insert('tasks', _toMap(task));
      return Right(task);
    } catch (e) {
      return Left(ExceptionHelper.handle(
        DatabaseException(message: 'No se pudo crear la tarea: $e'),
      ));
    }
  }

  @override
  Future<Either<ErrorItem, Task>> update(Task task) async {
    try {
      final db = await _dbHelper.database;
      await db.update(
        'tasks',
        _toMap(task),
        where: 'taskId = ?',
        whereArgs: [task.taskId],
      );
      return Right(task);
    } catch (e) {
      return Left(ExceptionHelper.handle(
        DatabaseException(message: 'No se pudo actualizar la tarea: $e'),
      ));
    }
  }

  @override
  Future<Either<ErrorItem, bool>> delete(String taskId) async {
    try {
      final db = await _dbHelper.database;
      await db.delete('tasks', where: 'taskId = ?', whereArgs: [taskId]);
      return const Right(true);
    } catch (e) {
      return Left(ExceptionHelper.handle(
        DatabaseException(message: 'No se pudo eliminar la tarea: $e'),
      ));
    }
  }

  Map<String, dynamic> _toMap(Task task) => {
        'taskId': task.taskId,
        'workspaceId': task.workspaceId,
        'title': task.title,
        'isCompleted': task.isCompleted ? 1 : 0,
        'category': task.category.name,
        'priority': task.priority.name,
        'dueDate': task.dueDate?.toIso8601String(),
        'subtasks': jsonEncode(task.subtasks),
        'createdAt': task.createdAt.toIso8601String(),
      };

  Task _toTask(Map<String, dynamic> row) => Task(
        taskId: row['taskId'] as String,
        workspaceId: row['workspaceId'] as String,
        title: row['title'] as String,
        isCompleted: (row['isCompleted'] as int) == 1,
        category: TaskCategory.values.byName(row['category'] as String),
        priority: PriorityLevel.values.byName(row['priority'] as String),
        dueDate: row['dueDate'] != null ? DateTime.parse(row['dueDate'] as String) : null,
        subtasks: List<String>.from(jsonDecode(row['subtasks'] as String) as List),
        createdAt: DateTime.parse(row['createdAt'] as String),
      );
}