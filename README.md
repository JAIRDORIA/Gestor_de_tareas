# TaskFlow Workspaces

Gestor de tareas (To-Do List) en Flutter con espacios de trabajo (Workspaces) aislados y dos patrones de diseño asistidos por IA (simulados con lógica determinista local).

Prueba técnica — Consware | Workspaces + IA Design Patterns

## Instalación y ejecución

### Requisitos
- Flutter SDK (canal estable, versión reciente)
- Un emulador Android/iOS o dispositivo físico conectado

### Pasos

```bash
git clone <url-del-repositorio>
cd taskflow_workspaces
flutter pub get
flutter run
```

La app fue probada en un emulador de Android Studio. `sqflite` requiere un target Android/iOS real; si se corre en Windows/Linux/macOS de escritorio, `main.dart` ya inicializa `sqflite_common_ffi` automáticamente para que funcione igual.

No requiere configuración adicional: la base de datos y los workspaces de prueba se crean solos en el primer arranque (ver sección "Workspaces preconfigurados").

## Gestor de estado: Riverpod

Se eligió **Riverpod** (`flutter_riverpod`) sobre Bloc/Provider por:

- Inyección de dependencias nativa vía `Ref`, que se combina bien con el `service_locator` (GetIt) ya usado para la capa de infraestructura.
- `StateNotifier` da un modelo de estado inmutable y explícito (clases `*State`), fácil de testear sin depender del árbol de widgets.
- `ref.listen` permite reaccionar a cambios de un provider desde otro (por ejemplo, que la lista de tareas se recargue automáticamente cuando cambia el workspace activo) sin acoplar los widgets entre sí.

Toda la lógica de negocio vive en `Notifier`s (`WorkspaceNotifier`, `TaskNotifier`, `TaskFormNotifier`), no en los widgets. Ningún widget principal usa `setState`; los únicos `State<StatefulWidget>` restantes (`AddEditTaskScreen`) lo usan solo para el ciclo de vida de un `TextEditingController`, que es API de Flutter y no lógica de negocio.

## Base de datos local: sqflite

Se usó `sqflite` (SQLite) con un `DatabaseHelper` singleton (`lib/infrastructure/config/database_helper.dart`) que crea 3 tablas en el primer arranque:

- `workspaces` — datos del espacio de trabajo + configuración de IA embebida.
- `workspace_members` — relación 1-N con `workspaces` (FK `workspaceId`, `ON DELETE CASCADE`).
- `tasks` — FK `workspaceId`, garantizando aislamiento por workspace a nivel de query (todas las consultas de `TaskRepository` filtran por `workspaceId`, nunca se listan tareas globalmente).

El workspace activo se persiste aparte, en `shared_preferences` (clave `active_workspace_id`), como pide el punto 4.4 del enunciado.

`WorkspaceRepository` y `TaskRepository` implementan interfaces de dominio (`WorkspaceGateway`, `TaskGateway`), así que la capa de dominio y la UI no conocen sqflite directamente — se podría cambiar a Isar/Hive/Drift sin tocar nada fuera de `infrastructure/`.

## Workspaces preconfigurados

La app siembra automáticamente **2 workspaces** la primera vez que se abre (si la base está vacía):

| Nombre | Color |
|---|---|
| Personal | Morado (`#6750A4`) |
| Trabajo | Verde (`#2E7D32`) |

No hay que hacer nada manual: al abrir la app por primera vez ya aparecen ambos, listos para cambiar entre ellos desde el `WorkspaceSwitcher` en el AppBar.

## Patrones de IA implementados

Se implementaron **2 de los 4 patrones** (mínimo requerido), ambos simulados con lógica determinista local — sin llamadas a APIs externas — en `lib/infrastructure/repositories/ai_repository.dart`.

### Patrón 1 — AI Task Suggester
`AIRepository.suggestSubtasks(String title)` compara el título (normalizado a minúsculas) contra un mapa de palabras clave → lista de subtareas predefinidas (ej. "reunión" → *Preparar agenda, Enviar invitación, Reservar sala*). Si no hay match, devuelve subtareas genéricas con confianza baja (`0.3`). Las sugerencias aparecen como `FilterChip` seleccionables debajo del campo de título en el formulario, con debounce de 500ms mientras el usuario escribe.

### Patrón 2 — Smart Task Classifier
`AIRepository.classify(String taskTitle)` recorre dos mapas de keywords independientes (uno por categoría, otro por prioridad) sobre el mismo título, y devuelve `TaskClassification { category, priority, confidence }`. La clasificación se aplica automáticamente mientras se escribe (mismo debounce), tanto al crear como al editar una tarea, y se muestra como badges de color en cada `TaskCard`. La lista de tareas se puede filtrar por categoría y/o prioridad.

## Decisiones de diseño relevantes

- **Arquitectura**: Clean Architecture por capas (`domain` → `infrastructure` → `config` → `ui`), con patrón MVP inicial migrado luego a `StateNotifier` de Riverpod para cumplir el requisito de "sin setState en widgets principales" (ver commits `refactor(state): ...`).
- **Estructura de carpetas**: se usó `domain/infrastructure/config/ui` en vez de la estructura sugerida `core/features/shared` del enunciado (5.3), siguiendo un blueprint propio de Clean Architecture ya validado en proyectos anteriores. Se documenta aquí como decisión consciente.
- **`AIFeatureConfig` vs `AIConfig`**: la capa `config/` sigue el patrón `{Feature}Config`, pero el nombre `AIConfig` ya lo usa la entidad de dominio (config de IA por workspace), así que el wrapper de configuración se llamó `AIFeatureConfig` para evitar colisión de nombres.
- **`Either<ErrorItem, T>`** (paquete `dartz`) en todos los repositorios para manejo explícito de errores sin excepciones no controladas — toda operación de base de datos está en `try/catch` y se traduce a `ErrorItem` vía `ExceptionHelper`.
- **Deshacer eliminación**: al borrar una tarea, "Deshacer" no restaura la fila original — crea una tarea nueva con los mismos datos (nuevo `taskId`). Es una recreación, no una restauración literal.

## Pendiente / fuera de alcance

- Los roles de workspace (`OWNER/ADMIN/EDITOR/VIEWER`) existen en el modelo de datos pero no se aplican como restricciones de permisos en la UI.
- Patrones 3 (AI Productivity Analyzer) y 4 (AI Due Date Predictor) no se implementaron — no eran obligatorios (mínimo 2 de 4).
- Bonus no implementados: tests unitarios extendidos, drag & drop, notificaciones locales, tema oscuro por workspace, exportar CSV/PDF, integración con API de IA real.