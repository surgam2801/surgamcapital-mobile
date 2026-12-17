import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/app_routes.dart';
import '../../../core/widgets/app_async_view.dart';
import '../../../core/widgets/app_shell.dart';
import '../data/mock_education_repository.dart';
import '../domain/article.dart';

class EducationListingScreen extends ConsumerStatefulWidget {
  const EducationListingScreen({super.key});

  @override
  ConsumerState<EducationListingScreen> createState() =>
      _EducationListingScreenState();
}

class _EducationListingScreenState
    extends ConsumerState<EducationListingScreen> {
  late Future<List<EducationArticle>> _articles;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() =>
      _articles = ref.read(educationRepositoryProvider).getArticles();

  @override
  Widget build(BuildContext context) {
    return AppShell(
      title: 'Learn',
      selectedTab: AppTab.learn,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppPageHeader(
            eyebrow: 'Investor learning',
            title: 'Mutual fund education',
            subtitle:
                'Build your understanding before making investment decisions.',
          ),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => context.go(AppRoutes.explore),
              icon: const Icon(Icons.search),
              label: const Text('Browse funds'),
            ),
          ),
          const SizedBox(height: 12),
          FutureBuilder<List<EducationArticle>>(
            future: _articles,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        "Couldn't load articles. Check your connection and retry.",
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      OutlinedButton(
                        onPressed: () => setState(_load),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                );
              }
              final articles = snapshot.data ?? const <EducationArticle>[];
              if (articles.isEmpty) {
                return const Center(
                  child: Text('No educational articles available.'),
                );
              }
              return Column(
                children: [
                  for (final article in articles) ...[
                    AppLinkCard(
                      icon: article.icon,
                      title: article.title,
                      subtitle: article.summary,
                      onTap: () => context.push('/education/${article.slug}'),
                    ),
                    const SizedBox(height: 8),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
