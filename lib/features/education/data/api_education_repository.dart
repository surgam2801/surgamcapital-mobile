import 'package:dio/dio.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/network/api_data.dart';
import '../domain/article.dart';
import 'education_repository.dart';

class ApiEducationRepository implements EducationRepository {
  ApiEducationRepository(this._dio, {required this._language});

  static const _path = '/api/v1/content/articles';

  final Dio _dio;

  /// 'en', 'hi' or 'mr'.
  final String _language;

  Future<T> _get<T>(String path) => apiData(
    () => _dio.get<dynamic>(path, queryParameters: {'lang': _language}),
    fallback: 'Unable to load articles. Please retry.',
  );

  @override
  Future<List<EducationArticle>> getArticles() async => jsonObjects(
    await _get<List<dynamic>>(_path),
  ).map(EducationArticle.fromJson).toList();

  @override
  Future<EducationArticle?> getArticle(String slug) async {
    try {
      return EducationArticle.fromJson(
        await _get('$_path/${Uri.encodeComponent(slug)}'),
      );
    } on AppException catch (error) {
      if (error.statusCode == 404) return null;
      rethrow;
    }
  }
}
