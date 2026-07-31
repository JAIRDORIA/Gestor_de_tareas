class BaseException implements Exception {
  final String message;
  const BaseException({required this.message});
}

class DatabaseException extends BaseException {
  const DatabaseException({required super.message});
}

class NotFoundException extends BaseException {
  const NotFoundException({required super.message});
}