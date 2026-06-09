import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

const _baseUrl = 'https://api.cure-nursing.com/v1';
const _timeout = Duration(seconds: 15);

class DioClient {
  late final Dio _dio;
  final _storage = const FlutterSecureStorage();

  DioClient() {
    _dio = Dio(
      BaseOptions(
        baseUrl: _baseUrl,
        connectTimeout: _timeout,
        receiveTimeout: _timeout,
        headers: {'Content-Type': 'application/json'},
      ),
    );

    _dio.interceptors.addAll([
      _AuthInterceptor(_storage, _dio),
      _RetryInterceptor(_dio),
      PrettyDioLogger(requestBody: true, responseBody: true),
    ]);
  }

  Dio get client => _dio;
}

// attaches the token to every request automatically
class _AuthInterceptor extends Interceptor {
  final FlutterSecureStorage _storage;
  final Dio _dio;

  _AuthInterceptor(this._storage, this._dio);

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _storage.read(key: 'access_token');
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    // try refresh on 401
    if (err.response?.statusCode == 401) {
      final refreshed = await _tryRefresh();
      if (refreshed) {
        final opts = err.requestOptions;
        final token = await _storage.read(key: 'access_token');
        opts.headers['Authorization'] = 'Bearer $token';
        final res = await _dio.fetch(opts);
        return handler.resolve(res);
      }
    }
    handler.next(err);
  }

  Future<bool> _tryRefresh() async {
    try {
      final refresh = await _storage.read(key: 'refresh_token');
      if (refresh == null) return false;
      final res = await _dio.post('/auth/refresh', data: {'refresh_token': refresh});
      await _storage.write(key: 'access_token', value: res.data['access_token']);
      return true;
    } catch (_) {
      return false;
    }
  }
}

// simple exponential back-off retry (3 attempts)
class _RetryInterceptor extends Interceptor {
  final Dio _dio;
  _RetryInterceptor(this._dio);

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final extra = err.requestOptions.extra;
    final retries = extra['retries'] as int? ?? 0;

    final isNetworkError = err.type == DioExceptionType.connectionError ||
        err.type == DioExceptionType.receiveTimeout;

    if (isNetworkError && retries < 3) {
      await Future.delayed(Duration(seconds: retries + 1));
      err.requestOptions.extra['retries'] = retries + 1;
      try {
        final res = await _dio.fetch(err.requestOptions);
        return handler.resolve(res);
      } catch (e) {
        // fall through to original error
      }
    }
    handler.next(err);
  }
}
