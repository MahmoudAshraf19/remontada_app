import 'package:dio/dio.dart';

import '../storage/secure_storage.dart';

/// Injects bearer authorization and locale headers into outgoing API requests.
class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required SecureStorage secureStorage,
    required String Function() getLocaleCode,
  })  : _secureStorage = secureStorage,
        _getLocaleCode = getLocaleCode;

  final SecureStorage _secureStorage;
  final String Function() _getLocaleCode;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _secureStorage.readAccessToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    options.headers['Accept-Language'] = _getLocaleCode();
    options.headers['Accept'] = 'application/json';
    handler.next(options);
  }
}
