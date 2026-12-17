import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/pressable.dart';
import '../data/mutual_fund_providers.dart';
import '../domain/mutual_fund_scheme.dart';
import 'mutual_fund_scheme_card_summary.dart';

class FeaturedMutualFundsSection extends ConsumerWidget {
  const FeaturedMutualFundsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final featured = ref.watch(featuredEquitySchemesProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Featured mutual funds',
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        featured.when(
          loading: () => const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Text('Loading featured schemes...'),
          ),
          error: (error, stackTrace) => const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Text('Unable to load featured schemes.'),
          ),
          data: (schemes) {
            if (schemes.isEmpty) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Text('No featured schemes are available.'),
              );
            }
            final hasDemoData = schemes.any((scheme) => scheme.mockData);
            final hasMockStats = schemes.any(
              (scheme) => scheme.financialStatsAreMock,
            );
            final capturedAmfi = schemes.every(
              (scheme) => scheme.dataSource?.contains('AMFI') ?? false,
            );
            final note = hasDemoData
                ? 'Illustrative sample values. These are not actual schemes.'
                : capturedAmfi && hasMockStats
                ? 'Sample data from AMFI. Returns and fees are sample values. Not ranked or sponsored.'
                : capturedAmfi
                ? 'Sample data from AMFI. Not ranked or sponsored.'
                : 'Examples only. Not ranked or sponsored.';
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  note,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.secondaryText,
                  ),
                ),
                const SizedBox(height: 6),
                SizedBox(
                  key: const ValueKey('featured-funds-carousel'),
                  height: 100,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: schemes.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 6),
                    itemBuilder: (context, index) => SizedBox(
                      width: 310,
                      child: _FeaturedSchemeCard(scheme: schemes[index]),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _FeaturedSchemeCard extends StatelessWidget {
  const _FeaturedSchemeCard({required this.scheme});

  final MutualFundScheme scheme;

  @override
  Widget build(BuildContext context) => Pressable(
    child: Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        side: BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        onTap: () => context.push('${AppRoutes.schemeDetail}/${scheme.id}'),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Align(
            alignment: Alignment.centerLeft,
            child: MutualFundSchemeCardSummary(scheme: scheme),
          ),
        ),
      ),
    ),
  );
}
