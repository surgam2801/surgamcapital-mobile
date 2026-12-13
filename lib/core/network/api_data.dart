import 'package:dio/dio.dart';

import '../errors/app_exception.dart';

/// Runs an API call and returns `data` from the response envelope. Failures
/// become an [AppException] with the API's own message, or [fallback].
Future<T> apiData<T>(
  Future<Response<dynamic>> Function() request, {
  required String fallback,
}) async {
  try {
    final body = (await request()).data;
    final data = body is Map && body['success'] == true ? body['data'] : null;
    if (data is! T) throw AppException(fallback);
    return data;
  } on DioException catch (error) {
    throw AppException.fromDio(error, fallback);
  }
}

/// The objects in a JSON list.
List<Map<String, dynamic>> jsonObjects(Object? value) =>
    (value as List<dynamic>? ?? const []).cast<Map<String, dynamic>>();

double? jsonDouble(Object? value) => (value as num?)?.toDouble();

DateTime? jsonDate(Object? value) =>
    value is String ? DateTime.tryParse(value)?.toLocal() : null;

/// One page of a longer list; [page] starts at 0.
class PagedList<T> {
  const PagedList({
    required this.items,
    this.page = 0,
    this.totalPages = 1,
    this.totalElements,
  });

  factory PagedList.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic> json) item,
  ) => PagedList(
    items: jsonObjects(json['items']).map(item).toList(growable: false),
    page: json['page'] as int? ?? 0,
    totalPages: json['totalPages'] as int? ?? 1,
    totalElements: json['totalElements'] as int?,
  );

  final List<T> items;
  final int page;
  final int totalPages;
  final int? totalElements;

  bool get hasNext => page + 1 < totalPages;
}
