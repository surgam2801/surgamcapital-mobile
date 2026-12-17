import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../features/authentication/data/token_storage.dart';

/// Backend origin: the shared surgamcapital-api server (REST /api/v1), default port 3000.
/// Set with --dart-define=API_BASE_URL=...
const apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://localhost:3000',
);

class DioClient {
  DioClient({
    Dio? dio,
    String? baseUrl,
    TokenStorage? tokenStorage,
    Future<void> Function()? onSessionExpired,
  }) : dio =
           dio ??
           Dio(
             BaseOptions(
               baseUrl: baseUrl ?? apiBaseUrl,
               connectTimeout: const Duration(seconds: 15),
               receiveTimeout: const Duration(seconds: 20),
             ),
           ) {
    if (kReleaseMode && Uri.parse(this.dio.options.baseUrl).scheme != 'https') {
      throw StateError('Production API_BASE_URL must use HTTPS.');
    }
    if (tokenStorage != null) {
      this.dio.interceptors.add(
        _AuthInterceptor(this.dio, tokenStorage, onSessionExpired),
      );
    }
  }

  final Dio dio;
}

class _AuthInterceptor extends Interceptor {
  _AuthInterceptor(this._dio, this._storage, this._onSessionExpired);

  final Dio _dio;
  final TokenStorage _storage;
  final Future<void> Function()? _onSessionExpired;
  Future<String?>? _refreshing;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final accessToken = await _storage.readAccessToken();
    if (accessToken != null &&
        _sameOrigin(options.uri, Uri.parse(_dio.options.baseUrl)) &&
        !_isAuthPath(options.path)) {
      options.headers['Authorization'] = 'Bearer $accessToken';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException error,
    ErrorInterceptorHandler handler,
  ) async {
    final request = error.requestOptions;
    if (error.response?.statusCode != 401 ||
        request.extra['authRetry'] == true ||
        !_sameOrigin(request.uri, Uri.parse(_dio.options.baseUrl)) ||
        _isAuthPath(request.path)) {
      handler.next(error);
      return;
    }
    final String? accessToken;
    try {
      accessToken = await _newAccessToken(request);
    } on DioException catch (refreshError) {
      final status = refreshError.response?.statusCode ?? 0;
      // Only a refused refresh ends the session. If the server could not be
      // reached, or is busy, the investor stays signed in and can retry.
      if (status == 400 || status == 401 || status == 403) {
        await _expireSession();
        handler.next(error);
      } else {
        handler.next(refreshError);
      }
      return;
    }
    if (accessToken == null) {
      await _expireSession();
      handler.next(error);
      return;
    }
    request
      ..headers['Authorization'] = 'Bearer $accessToken'
      ..extra['authRetry'] = true;
    final body = request.data;
    // A multipart body can be sent only once, so the retry needs a copy.
    if (body is FormData) request.data = body.clone();
    try {
      handler.resolve(await _dio.fetch<dynamic>(request));
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }

  /// The token to retry [request] with. Refresh tokens work once, so requests
  /// that fail together share one refresh, and a request that failed with an
  /// older token uses the one already saved.
  Future<String?> _newAccessToken(RequestOptions request) async {
    final saved = await _storage.readAccessToken();
    if (saved != null && request.headers['Authorization'] != 'Bearer $saved') {
      return saved;
    }
    return _refreshing ??= _refresh().whenComplete(() => _refreshing = null);
  }

  Future<void> _expireSession() async {
    await _storage.clear();
    await _onSessionExpired?.call();
  }

  Future<String?> _refresh() async {
    final refreshToken = await _storage.readRefreshToken();
    if (refreshToken == null) return null;
    // Auth paths skip this interceptor's token handling.
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/auth/refresh',
      data: {'refreshToken': refreshToken},
    );
    final data = response.data?['data'] as Map<String, dynamic>?;
    if (response.data?['success'] != true || data == null) {
      await _storage.clear();
      return null;
    }
    await _storage.saveTokens(
      accessToken: data['accessToken'] as String,
      refreshToken: data['refreshToken'] as String,
    );
    return data['accessToken'] as String;
  }

  bool _isAuthPath(String path) =>
      path.endsWith('/api/v1/auth/register') ||
      path.endsWith('/api/v1/auth/login') ||
      path.endsWith('/api/v1/auth/otp/verify') ||
      path.endsWith('/api/v1/auth/otp/resend') ||
      path.endsWith('/api/v1/auth/refresh') ||
      path.endsWith('/api/v1/auth/forgot-password') ||
      path.endsWith('/api/v1/auth/reset-password');

  bool _sameOrigin(Uri request, Uri base) =>
      request.scheme == base.scheme &&
      request.host == base.host &&
      request.port == base.port;
}
