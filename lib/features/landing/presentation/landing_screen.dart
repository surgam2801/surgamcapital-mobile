import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_async_view.dart';
import '../../../core/widgets/app_brand.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/pressable.dart';
import '../../education/data/mock_education_repository.dart';
import '../../education/domain/article.dart';

class LandingScreen extends ConsumerStatefulWidget {
  const LandingScreen({super.key});

  @override
  ConsumerState<LandingScreen> createState() => _LandingScreenState();
}

class _LandingScreenState extends ConsumerState<LandingScreen> {
  late Future<List<EducationArticle>> _articles;

  @override
  void initState() {
    super.initState();
    _articles = ref.read(educationRepositoryProvider).getArticles();
  }

  void _retryArticles() => setState(
    () => _articles = ref.read(educationRepositoryProvider).getArticles(),
  );

  @override
  Widget build(BuildContext context) {
    final isMobile = AppTheme.isMobileWidth(MediaQuery.sizeOf(context).width);
    final featureCardHeight = isMobile ? 104.0 : 120.0;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const AppBrand(compact: true),
        actions: [
          IconButton(
            tooltip: 'Language',
            onPressed: () => context.push(AppRoutes.language),
            icon: const Icon(Icons.translate),
          ),
          const AppAuthActions(
            signInKey: ValueKey('landing-sign-in'),
            signUpKey: ValueKey('landing-sign-up'),
            showButtonsOnMobile: true,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: AppAdaptiveBody(
        selectedTab: AppTab.home,
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _HeroSection(),
                  _Section(
                    title: 'Learn before you invest',
                    child: FutureBuilder<List<EducationArticle>>(
                      future: _articles,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                            child: Padding(
                              padding: EdgeInsets.all(24),
                              child: CircularProgressIndicator(),
                            ),
                          );
                        }
                        if (snapshot.hasError) {
                          return _ArticlesRetryLine(onRetry: _retryArticles);
                        }
                        final articles =
                            snapshot.data ?? const <EducationArticle>[];
                        return SizedBox(
                          key: const ValueKey('landing-article-carousel'),
                          height: featureCardHeight,
                          child: ListView.separated(
                            key: const ValueKey('landing-article-list'),
                            scrollDirection: Axis.horizontal,
                            itemCount: articles.length,
                            separatorBuilder: (_, _) =>
                                SizedBox(width: isMobile ? 10 : 12),
                            itemBuilder: (_, index) {
                              final article = articles[index];
                              return SizedBox(
                                width: isMobile ? 250 : 300,
                                height: featureCardHeight,
                                child: Pressable(
                                  child: Card(
                                    margin: EdgeInsets.zero,
                                    clipBehavior: Clip.antiAlias,
                                    child: InkWell(
                                      onTap: () => context.push(
                                        '/education/${article.slug}',
                                      ),
                                      child: ConstrainedBox(
                                        constraints: const BoxConstraints(
                                          minHeight: 48,
                                        ),
                                        child: Padding(
                                          padding: EdgeInsets.all(
                                            isMobile ? 8 : 10,
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Icon(
                                                article.icon,
                                                color: AppColors.blue,
                                                size: isMobile ? 20 : 22,
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                article.title,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .labelLarge
                                                    ?.copyWith(
                                                      fontWeight:
                                                          FontWeight.w700,
                                                    ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                article.summary,
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .bodySmall
                                                    ?.copyWith(
                                                      color: AppColors
                                                          .secondaryText,
                                                      height: 1.15,
                                                    ),
                                              ),
                                              ExcludeSemantics(
                                                child: Text(
                                                  'Read more',
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .labelLarge
                                                      ?.copyWith(
                                                        color: AppColors.blue,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        fontSize: 13,
                                                        height: 1.15,
                                                      ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),
                  ),
                  _Section(
                    title: 'Why Surgam Capital',
                    child: SizedBox(
                      key: const ValueKey('landing-why-carousel'),
                      height: featureCardHeight,
                      child: ListView.separated(
                        key: const ValueKey('landing-why-list'),
                        scrollDirection: Axis.horizontal,
                        itemCount: 3,
                        separatorBuilder: (_, _) =>
                            SizedBox(width: isMobile ? 8 : 12),
                        itemBuilder: (context, index) {
                          const cards = [
                            _InfoCard(
                              icon: Icons.fact_check_outlined,
                              title: 'Scheme data from AMFI',
                              body:
                                  'Scheme names, categories and NAV dates come from AMFI records.',
                            ),
                            _InfoCard(
                              icon: Icons.menu_book_outlined,
                              title:
                                  'Plain-language articles for first-time investors',
                              body: 'Short reads on SIPs, risk and costs.',
                            ),
                            _InfoCard(
                              icon: Icons.calculate_outlined,
                              title: 'Calculators for SIP and goals',
                              body:
                                  'Estimate a monthly SIP or a goal amount before you invest.',
                            ),
                          ];
                          return Align(
                            alignment: Alignment.topLeft,
                            child: SizedBox(
                              width: isMobile ? 250 : 300,
                              height: featureCardHeight,
                              child: cards[index],
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  _RiskFooter(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isMobile = AppTheme.isMobileWidth(MediaQuery.sizeOf(context).width);
    return Container(
      margin: EdgeInsets.fromLTRB(
        isMobile ? 16 : 20,
        isMobile ? 16 : 20,
        isMobile ? 16 : 20,
        0,
      ),
      padding: EdgeInsets.all(isMobile ? 20 : 36),
      decoration: BoxDecoration(
        color: AppColors.hero,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth > 700;
          final content = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Mutual funds, researched in one app',
                style:
                    (isMobile
                            ? Theme.of(context).textTheme.headlineSmall
                            : isWide
                            ? Theme.of(context).textTheme.headlineLarge
                            : Theme.of(context).textTheme.headlineMedium)
                        ?.copyWith(
                          color: Colors.white,
                          height: isMobile ? 1.1 : 1.15,
                        ),
              ),
              SizedBox(height: isMobile ? 10 : 14),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 550),
                child: Text(
                  "Compare schemes on NAV, expense ratio and risk. Learn the basics, then start KYC when you're ready.",
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.heroMuted,
                    height: isMobile ? 1.4 : 1.6,
                  ),
                ),
              ),
              SizedBox(height: isMobile ? 16 : 22),
              LayoutBuilder(
                builder: (context, actionConstraints) {
                  final actionSpacing = isMobile ? 8.0 : 12.0;
                  final actionWidth =
                      (actionConstraints.maxWidth - actionSpacing) / 2;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: actionWidth,
                        child: PrimaryButton(
                          key: const ValueKey('landing-sign-up-hero'),
                          label: 'Sign up',
                          onPressed: () => context.push(AppRoutes.registration),
                        ),
                      ),
                      SizedBox(height: isMobile ? 8 : 10),
                      Row(
                        key: const ValueKey('landing-primary-actions-row'),
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => context.push(AppRoutes.explore),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.white,
                                side: const BorderSide(color: Colors.white),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
                              ),
                              child: const FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text('Browse funds'),
                              ),
                            ),
                          ),
                          SizedBox(width: actionSpacing),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () =>
                                  context.push(AppRoutes.calculators),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.white,
                                side: BorderSide(color: AppColors.heroAccent),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
                              ),
                              icon: const Icon(Icons.calculate_outlined),
                              label: const Text('Goals'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ],
          );
          if (isWide) {
            return Row(
              children: [
                Expanded(child: content),
                const SizedBox(width: 28),
                Expanded(
                  child: Container(
                    height: 250,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: .06),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Positioned(
                          right: 24,
                          top: 24,
                          child: Icon(
                            Icons.auto_graph_rounded,
                            color: AppColors.teal.withValues(alpha: .24),
                            size: 150,
                          ),
                        ),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.account_balance_rounded,
                              size: 42,
                              color: AppColors.teal,
                            ),
                            SizedBox(height: 20),
                            Text(
                              'Research. Learn. Decide.',
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(color: Colors.white),
                            ),
                            SizedBox(height: 8),
                            Text(
                              'NAV, costs and risk for each scheme.',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(color: AppColors.heroMuted),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          }
          return content;
        },
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isMobile = AppTheme.isMobileWidth(MediaQuery.sizeOf(context).width);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        isMobile ? 16 : 20,
        isMobile ? 16 : 24,
        isMobile ? 16 : 20,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppSectionHeading(title: title),
          child,
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final isMobile = AppTheme.isMobileWidth(MediaQuery.sizeOf(context).width);
    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        side: BorderSide(color: AppColors.border),
      ),
      child: Padding(
        padding: EdgeInsets.all(isMobile ? 10 : 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Icon(icon, color: AppColors.teal, size: isMobile ? 20 : 22),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: isMobile ? 4 : 6),
            Text(
              body,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.secondaryText,
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RiskFooter extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isMobile = AppTheme.isMobileWidth(MediaQuery.sizeOf(context).width);
    return Container(
      margin: EdgeInsets.only(top: isMobile ? 24 : 36),
      padding: EdgeInsets.fromLTRB(
        isMobile ? 16 : 20,
        isMobile ? 18 : 24,
        isMobile ? 16 : 20,
        isMobile ? 16 : 20,
      ),
      color: AppColors.hero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Mutual fund investments are subject to market risks. Read all scheme-related documents carefully before investing.',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
          ),
          SizedBox(height: isMobile ? 8 : 10),
          // TODO(owner): replace with the registered distributor name, ARN and
          // AMFI registration details once confirmed. Do not invent numbers.
          Text(
            'Mutual fund distributor details will be shown here.',
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: AppColors.heroMuted),
          ),
          SizedBox(height: isMobile ? 12 : 16),
          Wrap(
            spacing: isMobile ? 12 : 16,
            runSpacing: isMobile ? 6 : 8,
            children: [
              _FooterLink(label: 'About Us', route: AppRoutes.about),
              _FooterLink(label: 'Contact Us', route: AppRoutes.contact),
              _FooterLink(label: 'Privacy Policy', route: AppRoutes.privacy),
              _FooterLink(
                label: 'Terms and Conditions',
                route: AppRoutes.terms,
              ),
              _FooterLink(label: 'Risk Disclosure', route: AppRoutes.risk),
            ],
          ),
          SizedBox(height: isMobile ? 12 : 16),
          Text(
            '© 2026 Surgam Capital',
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: AppColors.heroMuted),
          ),
        ],
      ),
    );
  }
}

class _FooterLink extends StatelessWidget {
  const _FooterLink({required this.label, required this.route});

  final String label;
  final String route;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: () => context.push(route),
      style: TextButton.styleFrom(foregroundColor: Colors.white),
      child: Text(label),
    );
  }
}

class _ArticlesRetryLine extends StatelessWidget {
  const _ArticlesRetryLine({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          "Couldn't load articles.",
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: AppColors.secondaryText),
        ),
      ),
      TextButton(onPressed: onRetry, child: const Text('Retry')),
    ],
  );
}
