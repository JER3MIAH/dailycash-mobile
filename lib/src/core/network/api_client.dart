import 'dart:async';

import 'package:dailycash/src/core/network/app_exceptions.dart';
import 'package:dailycash/src/core/network/token_storage.dart';
import 'package:dailycash/src/core/services/cache_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class ApiClient {
  ApiClient({
    required this.dio,
    required this.tokenStorage,
  }) {
    _addInterceptors();
  }

  final Dio dio;
  final TokenStorage tokenStorage;

  bool _isRefreshing = false;
  final List<_PendingRequest> _queue = [];

  void _addInterceptors() {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: _onRequest,
        onError: _onError,
      ),
    );

    if (kDebugMode) {
      dio.interceptors.add(
        LogInterceptor(
          requestBody: true,
          responseBody: true,
          logPrint: (obj) {
            final str = obj.toString();
            for (var i = 0; i < str.length; i += 800) {
              debugPrint(
                str.substring(i, (i + 800).clamp(0, str.length)),
              );
            }
          },
        ),
      );
    }
  }

  Future<void> _onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await tokenStorage.getAccessToken();
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }

    final businessId = await tokenStorage.getBusinessId();
    if (businessId != null) {
      options.headers['X-Business-ID'] = businessId;
    }

    handler.next(options);
  }

  Future<void> _onError(
    DioException error,
    ErrorInterceptorHandler handler,
  ) async {
    if (error.response?.statusCode != 401) {
      handler.next(error);
      return;
    }

    final refreshToken = await tokenStorage.getRefreshToken();
    if (refreshToken == null) {
      await tokenStorage.clearAll();
      handler.next(error);
      return;
    }

    if (_isRefreshing) {
      final pending = _PendingRequest(error.requestOptions);
      _queue.add(pending);
      try {
        handler.resolve(await pending.future);
      } catch (e) {
        handler.next(error);
      }
      return;
    }

    _isRefreshing = true;

    try {
      final response = await dio.post<Map<String, dynamic>>(
        '/auth/refresh',
        data: {'refreshToken': refreshToken},
        options: Options(headers: {'Authorization': null}),
      );

      final newToken = (response.data?['accessToken'] as String?) ?? '';
      await tokenStorage.saveAccessToken(newToken);

      for (final pending in _queue) {
        pending.requestOptions.headers['Authorization'] = 'Bearer $newToken';
        try {
          pending.complete(await dio.fetch<dynamic>(pending.requestOptions));
        } catch (e) {
          pending.completeError(e);
        }
      }
      _queue.clear();

      error.requestOptions.headers['Authorization'] = 'Bearer $newToken';
      handler.resolve(await dio.fetch<dynamic>(error.requestOptions));
    } catch (_) {
      await tokenStorage.clearAll();
      for (final pending in _queue) {
        pending.completeError(const UnauthorizedException());
      }
      _queue.clear();
      handler.next(error);
    } finally {
      _isRefreshing = false;
    }
  }

  // ── Request helpers ───────────────────────────────────────────────────────

  Future<T> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    T Function(dynamic json)? parser,
  }) async {
    final cacheKey = CacheService.buildKey(path, queryParameters);
    try {
      final res =
          await dio.get<dynamic>(path, queryParameters: queryParameters);
      CacheService.put(cacheKey, res.data);
      return _parse<T>(res.data, parser);
    } on DioException catch (e) {
      final appEx = AppException.fromDioException(e);
      if (appEx is NetworkException || appEx is TimeoutException) {
        final cached = CacheService.get(cacheKey);
        if (cached != null) return _parse<T>(cached, parser);
      }
      throw appEx;
    }
  }

  Future<T> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    T Function(dynamic json)? parser,
  }) async {
    try {
      final res = await dio.post<dynamic>(
        path,
        data: data,
        queryParameters: queryParameters,
      );
      return _parse<T>(res.data, parser);
    } on DioException catch (e) {
      throw AppException.fromDioException(e);
    }
  }

  Future<T> put<T>(
    String path, {
    dynamic data,
    T Function(dynamic json)? parser,
  }) async {
    try {
      final res = await dio.put<dynamic>(path, data: data);
      return _parse<T>(res.data, parser);
    } on DioException catch (e) {
      throw AppException.fromDioException(e);
    }
  }

  Future<T> patch<T>(
    String path, {
    dynamic data,
    T Function(dynamic json)? parser,
  }) async {
    try {
      final res = await dio.patch<dynamic>(path, data: data);
      return _parse<T>(res.data, parser);
    } on DioException catch (e) {
      throw AppException.fromDioException(e);
    }
  }

  Future<void> delete(String path) async {
    try {
      await dio.delete<dynamic>(path);
    } on DioException catch (e) {
      throw AppException.fromDioException(e);
    }
  }

  T _parse<T>(dynamic data, T Function(dynamic)? parser) {
    if (parser != null) return parser(data);
    if (data is Map<String, dynamic> && data.containsKey('data')) {
      return data['data'] as T;
    }
    return data as T;
  }
}

class _PendingRequest {
  _PendingRequest(this.requestOptions);

  final RequestOptions requestOptions;
  final Completer<Response<dynamic>> _completer = Completer();

  Future<Response<dynamic>> get future => _completer.future;

  void complete(Response<dynamic> response) => _completer.complete(response);
  void completeError(Object error) => _completer.completeError(error);
}
