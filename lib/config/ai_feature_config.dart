import 'package:taskflow_workspaces/domain/repositories/ai_gateway.dart';
import 'package:taskflow_workspaces/domain/usecases/ai_usecases.dart';

/// Se llama `AIFeatureConfig` (no `AIConfig`) a propósito: ese nombre ya
/// lo usa `domain/entities/workspace/ai_config.dart` para la configuración
/// de IA guardada por cada workspace. Mismo patrón del blueprint
/// (`{Feature}Config`), distinto nombre para evitar el choque.
class AIFeatureConfig {
  late final AIUseCases aiUseCases;

  AIFeatureConfig(AIGateway gateway) {
    aiUseCases = AIUseCases(gateway);
  }
}
