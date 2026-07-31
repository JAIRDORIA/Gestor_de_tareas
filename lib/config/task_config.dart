import 'package:taskflow_workspaces/domain/repositories/task_gateway.dart';
import 'package:taskflow_workspaces/domain/usecases/task_usecases.dart';

class TaskConfig {
  late final TaskUseCases taskUseCases;

  TaskConfig(TaskGateway gateway) {
    taskUseCases = TaskUseCases(gateway);
  }
}
