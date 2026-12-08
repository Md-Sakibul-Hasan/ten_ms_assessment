import 'app_exception.dart';

/// Categories of failure the UI can react to.
enum FailureType { network, timeout, server, parsing, cache, unknown }

/// Presentation-safe description of a failed operation.
///
/// It deliberately carries a [type] instead of a message so the UI can resolve
/// localized text (see [messageKey]) rather than showing raw errors.
class Failure {
  const Failure({required this.type, this.statusCode, this.cause});

  factory Failure.fromException(Object error) {
    return switch (error) {
      NetworkException() => Failure(type: FailureType.network, cause: error),
      RequestTimeoutException() => Failure(
        type: FailureType.timeout,
        cause: error,
      ),
      ServerException(:final statusCode) => Failure(
        type: FailureType.server,
        statusCode: statusCode,
        cause: error,
      ),
      ParsingException() => Failure(type: FailureType.parsing, cause: error),
      CacheException() => Failure(type: FailureType.cache, cause: error),
      _ => Failure(type: FailureType.unknown, cause: error),
    };
  }

  final FailureType type;
  final int? statusCode;
  final Object? cause;

  /// Localization key for a user-facing message.
  String get messageKey => switch (type) {
    FailureType.network => 'errors.network',
    FailureType.timeout => 'errors.timeout',
    FailureType.server => 'errors.server',
    FailureType.parsing => 'errors.parsing',
    FailureType.cache => 'errors.cache',
    FailureType.unknown => 'errors.unknown',
  };
}
