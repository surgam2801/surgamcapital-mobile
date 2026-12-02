import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/app_routes.dart';
import '../../../core/widgets/app_shell.dart';
import '../data/mock_education_repository.dart';

class EducationListingScreen extends ConsumerWidget {
  const EducationListingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repository = ref.watch(educationRepositoryProvider);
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
              label: const Text('Explore funds'),
            ),
          ),
          const SizedBox(height: 12),
          FutureBuilder(
            future: repository.getArticles(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              final articles = snapshot.data ?? [];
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
