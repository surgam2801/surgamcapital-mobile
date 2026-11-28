import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../data/mutual_fund_providers.dart';
import '../domain/mutual_fund_scheme.dart';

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
          style: Theme.of(context).textTheme.titleLarge,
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
            final capturedAmfi = schemes.every(
              (scheme) => scheme.dataSource?.contains('AMFI') ?? false,
            );
            final note = hasDemoData
                ? 'Illustrative demo data; these are not actual schemes.'
                : capturedAmfi
                ? 'Captured AMFI examples; not popularity-ranked or sponsored.'
                : 'Examples only; not popularity-ranked or sponsored.';
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  note,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.secondaryText,
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 164,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: schemes.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 10),
                    itemBuilder: (context, index) => SizedBox(
                      width: 276,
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
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: () => context.push('${AppRoutes.schemeDetail}/${scheme.id}'),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.show_chart_rounded,
                  color: AppColors.blue,
                  size: 20,
                ),
                const Spacer(),
                const Icon(
                  Icons.arrow_forward_rounded,
                  color: AppColors.blue,
                  size: 16,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              scheme.schemeName,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 4),
            Text(
              scheme.amcName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            Text(
              scheme.subCategory ?? scheme.category,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: AppColors.secondaryText),
            ),
          ],
        ),
      ),
    ),
  );
}
