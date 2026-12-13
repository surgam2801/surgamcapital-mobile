import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/l10n.dart';
import '../../authentication/data/authentication_providers.dart';
import '../domain/article.dart';
import 'api_education_repository.dart';
import 'education_repository.dart';
import 'mock_education_repository.dart';

final educationRepositoryProvider = Provider<EducationRepository>((ref) {
  if (authMode == 'mock') return MockEducationRepository();
  return ApiEducationRepository(
    ref.watch(apiDioProvider),
    language: ref.watch(localeProvider).languageCode,
  );
});

final articlesProvider = FutureProvider.autoDispose<List<EducationArticle>>(
  (ref) => ref.watch(educationRepositoryProvider).getArticles(),
);

/// One article with its text, or null when there is no such article.
final articleProvider = FutureProvider.autoDispose
    .family<EducationArticle?, String>(
      (ref, slug) => ref.watch(educationRepositoryProvider).getArticle(slug),
    );
