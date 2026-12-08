/// Base type for expected, app-level errors.
///
/// Data sources translate low-level failures (Dio, parsing, cache) into these
/// so the rest of the app never depends on a networking package.
sealed class AppException implements Exception {
  const AppException(this.message, {this.cause});

  final String message;
  final Object? cause;

  @override
  String toString() => '$runtimeType: $message';
}

final class NetworkException extends AppException {
  const NetworkException({
    String message = 'No internet connection.',
    Object? cause,
  }) : super(message, cause: cause);
}

final class RequestTimeoutException extends AppException {
  const RequestTimeoutException({
    String message = 'The request timed out.',
    Object? cause,
  }) : super(message, cause: cause);
}

final class ServerException extends AppException {
  const ServerException({
    String message = 'The server could not complete the request.',
    this.statusCode,
    Object? cause,
  }) : super(message, cause: cause);

  final int? statusCode;
}

final class ParsingException extends AppException {
  const ParsingException({
    String message = 'The response could not be parsed.',
    Object? cause,
  }) : super(message, cause: cause);
}

final class CacheException extends AppException {
  const CacheException({
    String message = 'Local data could not be read or written.',
    Object? cause,
  }) : super(message, cause: cause);
}

final class UnknownException extends AppException {
  const UnknownException({
    String message = 'Something unexpected happened.',
    Object? cause,
  }) : super(message, cause: cause);
}
