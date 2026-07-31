import 'package:taskflow_workspaces/domain/entities/error/error_item.dart';
import 'package:taskflow_workspaces/infrastructure/entities/exceptions/base_exception.dart';

class ExceptionHelper {
  static ErrorItem handle(Object error) {
    if (error is BaseException) {
      return ErrorItem(message: error.message);
    }
    return ErrorItem(message: 'Error inesperado: $error');
  }
}