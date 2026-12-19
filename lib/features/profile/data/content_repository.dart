import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_data.dart';
import '../../../l10n/l10n.dart';
import '../../authentication/data/authentication_providers.dart';

/// Text of the public pages: about, contact, privacy, terms and risk.
abstract interface class ContentRepository {
  Future<String> pageBody(String slug);
}

final contentRepositoryProvider = Provider<ContentRepository>(
  (ref) => ApiContentRepository(
    ref.watch(apiDioProvider),
    language: ref.watch(localeProvider).languageCode,
  ),
);

final pageBodyProvider = FutureProvider.autoDispose.family<String, String>(
  (ref, slug) => ref.watch(contentRepositoryProvider).pageBody(slug),
);

class ApiContentRepository implements ContentRepository {
  ApiContentRepository(this._dio, {required this._language});

  final Dio _dio;
  final String _language;

  @override
  Future<String> pageBody(String slug) async {
    final page = await apiData<Map<String, dynamic>>(
      () => _dio.get<dynamic>(
        '/api/v1/content/pages/$slug',
        queryParameters: {'lang': _language},
      ),
      fallback: 'Unable to load this page. Please retry.',
    );
    return page['body'] as String? ?? '';
  }
}
