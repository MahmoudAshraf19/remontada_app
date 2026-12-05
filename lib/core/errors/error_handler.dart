import 'package:dio/dio.dart';

import 'exceptions.dart';
import 'failures.dart';

/// Maps low-level exceptions and [DioException]s into domain [Failure]s.
abstract final class ErrorHandler {
  static Failure mapToFailure(Object error) {
    if (error is Failure) return error;

    if (error is UnauthorizedException) {
      return UnauthorizedFailure(error.message);
    }
    if (error is NetworkException) {
      return NetworkFailure(error.message);
    }
    if (error is CacheException) {
      return CacheFailure(error.message);
    }
    if (error is ServerException) {
      return ServerFailure(
        error.message,
        code: error.statusCode?.toString(),
      );
    }
    if (error is DioException) {
      return _mapDioException(error);
    }
    return const UnknownFailure();
  }

  static Failure _mapDioException(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return const NetworkFailure();
      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        if (statusCode == 401 || statusCode == 403) {
          return const UnauthorizedFailure();
        }
        return ServerFailure(
          _extractServerMessage(error.response?.data) ??
              'Server error (${statusCode ?? 'unknown'})',
          code: statusCode?.toString(),
        );
      case DioExceptionType.cancel:
        return const UnknownFailure('Request was cancelled.');
      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
        return const UnknownFailure();
    }
  }

  static String? _extractServerMessage(Object? data) {
    if (data is Map<String, dynamic>) {
      final message = data['message'];
      if (message is String && message.isNotEmpty) {
        return message;
      }
    }
    return null;
  }
}
