import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_brand.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_shell.dart';
import '../../education/data/mock_education_repository.dart';

class LandingScreen extends ConsumerWidget {
  const LandingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isMobile = AppTheme.isMobileWidth(MediaQuery.sizeOf(context).width);
    final featureCardHeight = isMobile ? 104.0 : 120.0;
    final repository = ref.watch(educationRepositoryProvider);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const AppBrand(compact: true),
        actions: const [
          AppAuthActions(
            signInKey: ValueKey('landing-sign-in'),
            signUpKey: ValueKey('landing-sign-up'),
            showButtonsOnMobile: true,
          ),
          SizedBox(width: 8),
        ],
      ),
      body: AppAdaptiveBody(
        selectedIndex: -2,
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _HeroSection(),
                  SizedBox(height: isMobile ? 10 : 12),
                  SizedBox(height: isMobile ? 18 : 24),
                  _Section(
                    title: 'Learn Before You Invest',
                    child: FutureBuilder(
                      future: repository.getArticles(),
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
                        final articles = snapshot.data ?? const [];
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
                                child: Card(
                                  margin: EdgeInsets.zero,
                                  child: Padding(
                                    padding: EdgeInsets.all(isMobile ? 8 : 10),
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
                                              .titleSmall
                                              ?.copyWith(
                                                fontSize: isMobile ? 12 : 14,
                                                fontWeight: FontWeight.w700,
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
                                                color: AppColors.secondaryText,
                                                fontSize: isMobile ? 11 : 12,
                                                height: 1.15,
                                              ),
                                        ),
                                        TextButton(
                                          style: TextButton.styleFrom(
                                            minimumSize: const Size(0, 20),
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                            ),
                                            tapTargetSize: MaterialTapTargetSize
                                                .shrinkWrap,
                                          ),
                                          onPressed: () => context.push(
                                            '/education/${article.slug}',
                                          ),
                                          child: const Text('Read More'),
                                        ),
                                      ],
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
                        itemCount: 4,
                        separatorBuilder: (_, _) =>
                            SizedBox(width: isMobile ? 8 : 12),
                        itemBuilder: (context, index) {
                          const cards = [
                            _InfoCard(
                              icon: Icons.person_outline,
                              title: 'Investor-focused',
                              body:
                                  'Clear paths designed around investor understanding.',
                            ),
                            _InfoCard(
                              icon: Icons.visibility_outlined,
                              title: 'Transparent information',
                              body:
                                  'Educational content that distinguishes guidance from execution.',
                            ),
                            _InfoCard(
                              icon: Icons.devices_outlined,
                              title: 'Simple digital experience',
                              body:
                                  'A focused interface for learning and account access.',
                            ),
                            _InfoCard(
                              icon: Icons.menu_book_outlined,
                              title: 'Educational resources',
                              body:
                                  'Plain-language articles for first-time mutual fund investors.',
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
        color: AppColors.navy,
        borderRadius: BorderRadius.circular(20),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth > 700;
          final content = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Invest with Clarity.\nGrow with Confidence.',
                style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                  color: Colors.white,
                  fontSize: isMobile
                      ? 26
                      : isWide
                      ? 36
                      : 28,
                  height: isMobile ? 1.1 : 1.15,
                ),
              ),
              SizedBox(height: isMobile ? 10 : 14),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 550),
                child: Text(
                  'Explore mutual funds, understand your options and take informed steps towards your financial goals with Surgam Capital.',
                  style: TextStyle(
                    color: Color(0xFFDCE5EF),
                    fontSize: isMobile ? 15 : 16,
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
                                child: Text('Explore Mutual Funds'),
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
                                side: const BorderSide(
                                  color: Color(0xFFB5D9CE),
                                ),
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
                      color: const Color(0xFF1D3A54),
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
                        const Column(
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
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Clear information for every step.',
                              style: TextStyle(
                                color: Color(0xFFDCE5EF),
                                fontSize: 14,
                              ),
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
        isMobile ? 24 : 36,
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
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.border),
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
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontSize: isMobile ? 12 : 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: isMobile ? 4 : 6),
            Text(
              body,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: AppColors.secondaryText,
                fontSize: isMobile ? 10 : 12,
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
      color: AppColors.navy,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Mutual fund investments are subject to market risks. Read all scheme-related documents carefully before investing.',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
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
          const Text(
            '© 2026 Surgam Capital',
            style: TextStyle(color: Color(0xFFCBD5E1), fontSize: 12),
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
