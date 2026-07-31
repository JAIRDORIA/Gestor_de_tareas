import 'package:get_it/get_it.dart';
import 'package:taskflow_workspaces/config/ai_feature_config.dart';
import 'package:taskflow_workspaces/config/task_config.dart';
import 'package:taskflow_workspaces/config/workspace_config.dart';
import 'package:taskflow_workspaces/domain/repositories/ai_gateway.dart';
import 'package:taskflow_workspaces/domain/repositories/task_gateway.dart';
import 'package:taskflow_workspaces/domain/repositories/workspace_gateway.dart';
import 'package:taskflow_workspaces/domain/usecases/ai_usecases.dart';
import 'package:taskflow_workspaces/domain/usecases/task_usecases.dart';
import 'package:taskflow_workspaces/domain/usecases/workspace_usecases.dart';
import 'package:taskflow_workspaces/infrastructure/config/database_helper.dart';
import 'package:taskflow_workspaces/infrastructure/repositories/ai_repository.dart';
import 'package:taskflow_workspaces/infrastructure/repositories/task_repository.dart';
import 'package:taskflow_workspaces/infrastructure/repositories/workspace_repository.dart';

final getIt = GetIt.instance;

void setupLocator() {
  // ============ INFRASTRUCTURE ============
  getIt.registerLazySingleton<DatabaseHelper>(() => DatabaseHelper());

  // ============ GATEWAYS (implementaciones) ============
  getIt.registerLazySingleton<WorkspaceGateway>(
    () => WorkspaceRepository(getIt<DatabaseHelper>()),
  );
  getIt.registerLazySingleton<TaskGateway>(
    () => TaskRepository(getIt<DatabaseHelper>()),
  );
  getIt.registerLazySingleton<AIGateway>(
    () => AIRepository(),
  );

  // ============ CONFIGS ============
  getIt.registerLazySingleton<WorkspaceConfig>(
    () => WorkspaceConfig(getIt<WorkspaceGateway>()),
  );
  getIt.registerLazySingleton<TaskConfig>(
    () => TaskConfig(getIt<TaskGateway>()),
  );
  getIt.registerLazySingleton<AIFeatureConfig>(
    () => AIFeatureConfig(getIt<AIGateway>()),
  );

  // ============ USE CASES ============
  getIt.registerLazySingleton<WorkspaceUseCases>(
    () => getIt<WorkspaceConfig>().workspaceUseCases,
  );
  getIt.registerLazySingleton<TaskUseCases>(
    () => getIt<TaskConfig>().taskUseCases,
  );
  getIt.registerLazySingleton<AIUseCases>(
    () => getIt<AIFeatureConfig>().aiUseCases,
  );
}
