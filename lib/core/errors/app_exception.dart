import 'package:dio/dio.dart';

class AppException implements Exception {
  const AppException(this.message, {this.statusCode, this.code});

  /// Uses the server's error message when it sends one, otherwise a
  /// connection message or [fallback].
  factory AppException.fromDio(DioException error, String fallback) {
    final body = error.response?.data;
    final serverError = body is Map ? body['error'] : null;
    final serverMessage = serverError is Map ? serverError['message'] : null;
    final serverCode = serverError is Map ? serverError['code'] : null;
    return AppException(
      serverMessage is String
          ? serverMessage
          : isConnectionError(error)
          ? connectionMessage
          : fallback,
      statusCode: error.response?.statusCode,
      code: serverCode is String ? serverCode : null,
    );
  }

  static const connectionMessage =
      'Unable to connect. Check your internet connection and try again.';

  static bool isConnectionError(DioException error) =>
      error.type == DioExceptionType.connectionTimeout ||
      error.type == DioExceptionType.receiveTimeout ||
      error.type == DioExceptionType.connectionError;

  final String message;
  final int? statusCode;

  /// The API's error code, for example KYC_REQUIRED.
  final String? code;

  @override
  String toString() => message;
}

/// Returns [AppException.message] when [error] is an [AppException], else
/// [fallback]. Never shows raw exception text to the user.
String friendlyError(Object error, String fallback) =>
    error is AppException ? error.message : fallback;
