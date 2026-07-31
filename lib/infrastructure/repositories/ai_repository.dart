import 'package:taskflow_workspaces/domain/entities/ai/ai_suggestion.dart';
import 'package:taskflow_workspaces/domain/entities/ai/task_classification.dart';
import 'package:taskflow_workspaces/domain/entities/task/task.dart';
import 'package:taskflow_workspaces/domain/repositories/ai_gateway.dart';

/// Implementación simulada de [AIGateway]: no llama a ninguna API externa,
/// resuelve ambos patrones IA con reglas deterministas basadas en palabras
/// clave del título de la tarea. Cumple el contrato de la interfaz, así que
/// el día que se quiera integrar un modelo real (bonus del enunciado) solo
/// hay que reemplazar esta clase, sin tocar dominio ni UI.
class AIRepository implements AIGateway {
  // ── Patrón 1: AI Task Suggester ───────────────────────────────────────

  static final Map<String, List<String>> _subtaskKeywords = {
    'reunion': ['Preparar agenda', 'Enviar invitación', 'Reservar sala'],
    'reunión': ['Preparar agenda', 'Enviar invitación', 'Reservar sala'],
    'informe': ['Recopilar datos', 'Redactar borrador', 'Revisar y enviar'],
    'reporte': ['Recopilar datos', 'Redactar borrador', 'Revisar y enviar'],
    'presentacion': ['Diseñar slides', 'Ensayar discurso', 'Revisar tiempos'],
    'presentación': ['Diseñar slides', 'Ensayar discurso', 'Revisar tiempos'],
    'viaje': ['Reservar transporte', 'Reservar alojamiento', 'Armar maleta'],
    'compra': ['Hacer lista', 'Comparar precios', 'Ir a la tienda'],
    'compras': ['Hacer lista', 'Comparar precios', 'Ir a la tienda'],
    'limpieza': ['Ordenar espacios', 'Barrer y trapear', 'Sacar la basura'],
    'limpiar': ['Ordenar espacios', 'Barrer y trapear', 'Sacar la basura'],
    'examen': ['Repasar apuntes', 'Hacer resumen', 'Practicar ejercicios'],
    'estudiar': ['Repasar apuntes', 'Hacer resumen', 'Practicar ejercicios'],
    'proyecto': ['Definir alcance', 'Repartir tareas', 'Fijar fecha de entrega'],
    'cumpleanos': ['Enviar invitaciones', 'Comprar decoración', 'Encargar torta'],
    'cumpleaños': ['Enviar invitaciones', 'Comprar decoración', 'Encargar torta'],
    'ejercicio': ['Calentar', 'Rutina principal', 'Estirar'],
    'gimnasio': ['Calentar', 'Rutina principal', 'Estirar'],
  };

  @override
  Future<AISuggestion> suggestSubtasks(String title) async {
    final normalized = _normalize(title);
    final matches = <String>{};

    for (final entry in _subtaskKeywords.entries) {
      if (normalized.contains(entry.key)) {
        matches.addAll(entry.value);
      }
    }

    final suggestions = matches.isNotEmpty
        ? matches.take(5).toList()
        : const ['Definir primer paso', 'Investigar detalles', 'Marcar como completada'];

    final confidence = matches.isEmpty ? 0.3 : (0.55 + matches.length * 0.1).clamp(0.0, 0.95);

    return AISuggestion(
      title: title,
      suggestedSubtasks: suggestions,
      confidence: confidence,
    );
  }

  // ── Patrón 2: Smart Task Classifier ───────────────────────────────────

  static final Map<TaskCategory, List<String>> _categoryKeywords = {
    TaskCategory.trabajo: ['reunion', 'reunión', 'informe', 'reporte', 'proyecto', 'cliente', 'presentacion', 'presentación', 'oficina', 'jefe', 'entrega'],
    TaskCategory.estudio: ['estudiar', 'examen', 'tarea', 'universidad', 'curso', 'clase', 'leer'],
    TaskCategory.salud: ['medico', 'médico', 'doctor', 'gimnasio', 'ejercicio', 'dieta', 'terapia', 'cita medica'],
    TaskCategory.hogar: ['limpiar', 'limpieza', 'compras', 'supermercado', 'lavar', 'cocinar', 'reparar'],
    TaskCategory.personal: ['cumpleanos', 'cumpleaños', 'regalo', 'familia', 'amigo', 'viaje'],
  };

  static final Map<PriorityLevel, List<String>> _priorityKeywords = {
    PriorityLevel.urgente: ['urgente', 'ya', 'hoy mismo', 'asap', 'inmediato'],
    PriorityLevel.alta: ['importante', 'entrega', 'deadline', 'pronto', 'fecha limite', 'fecha límite'],
    PriorityLevel.baja: ['algun dia', 'algún día', 'cuando pueda', 'sin prisa', 'eventualmente'],
  };

  @override
  Future<TaskClassification> classify(String taskTitle) async {
    final normalized = _normalize(taskTitle);

    TaskCategory category = TaskCategory.otro;
    double categoryConfidence = 0.35;
    for (final entry in _categoryKeywords.entries) {
      if (entry.value.any(normalized.contains)) {
        category = entry.key;
        categoryConfidence = 0.85;
        break;
      }
    }

    PriorityLevel priority = PriorityLevel.media;
    double priorityConfidence = 0.5;
    for (final entry in _priorityKeywords.entries) {
      if (entry.value.any(normalized.contains)) {
        priority = entry.key;
        priorityConfidence = 0.8;
        break;
      }
    }

    final confidence = ((categoryConfidence + priorityConfidence) / 2).clamp(0.0, 1.0);

    return TaskClassification(
      category: category,
      priority: priority,
      confidence: confidence,
    );
  }

  String _normalize(String value) => value.toLowerCase().trim();
}
