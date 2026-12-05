import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

import '../../bootstrap/environment.dart';
import '../constants/app_constants.dart';
import '../errors/exceptions.dart';

/// Invokes Supabase Edge Functions authenticated with the current Firebase ID token.
class SupabaseFunctionClient {
  SupabaseFunctionClient({
    required EnvironmentConfig config,
    FirebaseAuth? firebaseAuth,
  })  : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
        _dio = Dio(
          BaseOptions(
            baseUrl: '${config.supabaseUrl}/functions/v1',
            connectTimeout: AppConstants.connectTimeout,
            receiveTimeout: AppConstants.receiveTimeout,
            sendTimeout: AppConstants.sendTimeout,
            contentType: Headers.jsonContentType,
          ),
        ) {
    if (config.enableLogging) {
      _dio.interceptors.add(
        PrettyDioLogger(
          requestHeader: false,
          requestBody: true,
          responseHeader: false,
          compact: true,
        ),
      );
    }
  }

  final FirebaseAuth _firebaseAuth;
  final Dio _dio;

  /// Calls a Supabase Edge Function by [functionName] with an `x-firebase-token` header.
  Future<Response<T>> invoke<T>(
    String functionName, {
    Map<String, dynamic> body = const {},
    CancelToken? cancelToken,
  }) async {
    final user = _firebaseAuth.currentUser;
    final token = await user?.getIdToken();
    if (token == null || token.isEmpty) {
      throw const UnauthorizedException('Firebase user is not authenticated.');
    }

    return _dio.post<T>(
      '/$functionName',
      data: body,
      cancelToken: cancelToken,
      options: Options(
        headers: {
          'Content-Type': 'application/json',
          'x-firebase-token': token,
        },
      ),
    );
  }
}
