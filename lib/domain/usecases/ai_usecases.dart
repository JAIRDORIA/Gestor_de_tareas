import 'package:taskflow_workspaces/domain/entities/ai/ai_suggestion.dart';
import 'package:taskflow_workspaces/domain/entities/ai/task_classification.dart';
import 'package:taskflow_workspaces/domain/repositories/ai_gateway.dart';

class AIUseCases {
  final AIGateway _aiGateway;

  AIUseCases(this._aiGateway);

  Future<AISuggestion> suggestSubtasks(String title) async =>
      await _aiGateway.suggestSubtasks(title);

  Future<TaskClassification> classify(String taskTitle) async =>
      await _aiGateway.classify(taskTitle);
}