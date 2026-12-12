import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../core/theme/app_tokens.dart';
import '../data/mock_education_repository.dart';
import '../domain/article.dart';

class ArticleDetailScreen extends ConsumerStatefulWidget {
  const ArticleDetailScreen({super.key, required this.slug});

  final String slug;

  @override
  ConsumerState<ArticleDetailScreen> createState() =>
      _ArticleDetailScreenState();
}

class _ArticleDetailScreenState extends ConsumerState<ArticleDetailScreen> {
  late Future<EducationArticle?> _article;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant ArticleDetailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.slug != widget.slug) _load();
  }

  void _load() =>
      _article = ref.read(educationRepositoryProvider).getArticle(widget.slug);

  @override
  Widget build(BuildContext context) {
    final isMobile = AppTheme.isMobileWidth(MediaQuery.sizeOf(context).width);
    return AppShell(
      title: 'Learn',
      selectedTab: AppTab.learn,
      body: FutureBuilder<EducationArticle?>(
        future: _article,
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
                    "Couldn't load this article. Check your connection and retry.",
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
          final article = snapshot.data;
          if (article == null) {
            return Column(
              children: [
                const Text('Article not found'),
                TextButton(
                  onPressed: () => context.go('/education'),
                  child: const Text('Back to education'),
                ),
              ],
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(article.icon, size: 44, color: AppColors.blue),
              SizedBox(height: isMobile ? 10 : 12),
              Text(
                article.title,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: isMobile ? 6 : 8),
              Text(
                article.summary,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.secondaryText,
                ),
              ),
              SizedBox(height: isMobile ? 18 : 24),
              for (final section in article.sections) ...[
                Text(
                  section.heading,
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                ),
                SizedBox(height: isMobile ? 6 : 8),
                Text(
                  section.body,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                SizedBox(height: isMobile ? 16 : 20),
              ],
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(isMobile ? 12 : 16),
                decoration: BoxDecoration(
                  color: AppColors.warningSurface,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: AppColors.warningBorder),
                ),
                child: Text(
                  'This article is educational only and does not provide personalized investment advice.',
                  style: TextStyle(color: AppColors.warning),
                ),
              ),
              SizedBox(height: isMobile ? 16 : 20),
              TextButton(
                onPressed: () => context.go('/education'),
                child: const Text('View related articles'),
              ),
            ],
          );
        },
      ),
    );
  }
}
