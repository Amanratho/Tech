import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient();
});

class ApiClient {
  static const String baseUrl = 'https://tech-2-z4n5.onrender.com/api';
  static void Function()? onAuthExpired;
  final Dio dio;
  final FlutterSecureStorage secureStorage;

  ApiClient()
      : dio = Dio(BaseOptions(
          baseUrl: baseUrl,
          connectTimeout: const Duration(seconds: 60),
          receiveTimeout: const Duration(seconds: 60),
        )),
        secureStorage = const FlutterSecureStorage() {
    _initializeInterceptors();
  }

  void _initializeInterceptors() {
    dio.interceptors.add(_SilentRetryInterceptor(dio));
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Attach token to every request if available
          final token = await secureStorage.read(key: 'token');
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onError: (DioException e, handler) async {
          // Global error handling, e.g. for 401 Unauthorized
          if (e.response?.statusCode == 401) {
            await secureStorage.delete(key: 'token');
            await secureStorage.delete(key: 'uid');
            onAuthExpired?.call();
          }
          return handler.next(e);
        },
      ),
    );
  }
}

/// Automatically retries transient network dropouts, 5G/4G TCP resets,
/// and Render cold-start connection resets silently in the background.
class _SilentRetryInterceptor extends Interceptor {
  final Dio dio;

  _SilentRetryInterceptor(this.dio);

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    final extra = err.requestOptions.extra;
    final int retryCount = (extra['retryCount'] as int? ?? 0);

    // Identify transient network drops / TCP resets / timeouts
    final bool isTransientNetworkError =
        err.type == DioExceptionType.connectionError ||
        err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.receiveTimeout ||
        (err.error != null &&
            (err.error.toString().contains('Connection reset by peer') ||
             err.error.toString().contains('SocketException') ||
             err.error.toString().contains('errno = 104')));

    // Retry transient network drops up to 2 times with backoff (800ms, 1600ms)
    if (isTransientNetworkError && retryCount < 2) {
      extra['retryCount'] = retryCount + 1;
      final delayMs = (retryCount + 1) * 800;
      await Future.delayed(Duration(milliseconds: delayMs));

      try {
        final response = await dio.fetch(err.requestOptions);
        return handler.resolve(response);
      } catch (retryError) {
        if (retryError is DioException) {
          return super.onError(retryError, handler);
        }
      }
    }

    return super.onError(err, handler);
  }
}
