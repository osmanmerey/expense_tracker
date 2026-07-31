/// Typed application errors mapped from HTTP / network failures.
/// UI shows [userMessage]; developers inspect [traceId] / logs.
enum AppErrorKind {
  validation,
  unauthorized,
  notFound,
  conflict,
  tooManyRequests,
  serverUnavailable,
  serverError,
  noConnection,
  timeout,
  unknown,
}

class AppException implements Exception {
  final AppErrorKind kind;
  final String userMessage;
  final int? statusCode;
  final String? traceId;
  final Map<String, List<String>>? fieldErrors;
  final Object? cause;

  const AppException({
    required this.kind,
    required this.userMessage,
    this.statusCode,
    this.traceId,
    this.fieldErrors,
    this.cause,
  });

  @override
  String toString() =>
      'AppException(kind: $kind, status: $statusCode, traceId: $traceId, message: $userMessage)';
}
