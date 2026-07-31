import 'package:taskflow_workspaces/domain/entities/ai/ai_suggestion.dart';
import 'package:taskflow_workspaces/domain/entities/ai/task_classification.dart';

abstract class AIGateway {
  Future<AISuggestion> suggestSubtasks(String title);
  Future<TaskClassification> classify(String taskTitle);
}