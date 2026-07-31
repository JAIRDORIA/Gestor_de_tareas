class ErrorItem {
  final String message;
  final int? code;
  final Map<String, dynamic>? details;

  const ErrorItem({required this.message, this.code, this.details});
}