/// Base exception for data-layer errors before mapping to [Failure].
sealed class AppException implements Exception {
  const AppException(this.message, {this.statusCode, this.cause});

  final String message;
  final int? statusCode;
  final Object? cause;

  @override
  String toString() => 'AppException(message: $message, statusCode: $statusCode)';
}

/// Thrown when the remote server returns an error response.
final class ServerException extends AppException {
  const ServerException(super.message, {super.statusCode, super.cause});
}

/// Thrown when there is no network connection or a request times out.
final class NetworkException extends AppException {
  const NetworkException([super.message = 'No internet connection']);
}

/// Thrown when local or secure storage operations fail.
final class CacheException extends AppException {
  const CacheException(super.message, {super.cause});
}

/// Thrown when authentication credentials are missing, invalid, or expired.
final class UnauthorizedException extends AppException {
  const UnauthorizedException([super.message = 'Unauthorized'])
      : super(statusCode: 401);
}
