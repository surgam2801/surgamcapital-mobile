import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../core/widgets/pressable.dart';
import '../../mutual_funds/presentation/featured_mutual_funds_section.dart';

class ExploreHubScreen extends StatelessWidget {
  const ExploreHubScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Explore'),
      actions: const [AppAuthActions()],
    ),
    body: AppAdaptiveBody(
      selectedTab: AppTab.explore,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1050),
          child: ListView(
            padding: const EdgeInsets.all(AppSpace.lg),
            children: [
              TextField(
                key: const ValueKey('explore-search'),
                textInputAction: TextInputAction.search,
                style: Theme.of(context).textTheme.bodyMedium,
                onSubmitted: (query) {
                  final value = query.trim();
                  if (value.isNotEmpty) {
                    context.push(AppRoutes.schemeDiscovery, extra: value);
                  }
                },
                decoration: InputDecoration(
                  hintText: 'Search mutual funds or schemes',
                  prefixIcon: const Icon(Icons.search_rounded, size: 20),
                  constraints: const BoxConstraints(minHeight: 48),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppSpace.lg,
                    vertical: AppSpace.md,
                  ),
                  hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.secondaryText,
                  ),
                  filled: true,
                  fillColor: AppColors.inputFill,
                ),
              ),
              const SizedBox(height: AppSpace.xl),
              _MutualFundsTile(
                onTap: () =>
                    context.push('${AppRoutes.schemeDiscovery}?group=Equity'),
              ),
              const SizedBox(height: AppSpace.xxl),
              const FeaturedMutualFundsSection(),
              const SizedBox(height: AppSpace.xxl),
              const _ComingSoonNote(),
            ],
          ),
        ),
      ),
    ),
  );
}

/// The one product that is live: a full-width primary tile.
class _MutualFundsTile extends StatelessWidget {
  const _MutualFundsTile({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Pressable(
      child: Card(
        key: const ValueKey('explore-mutual-funds'),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpace.lg),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.blue.withValues(alpha: .1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.show_chart_rounded, color: AppColors.blue),
                ),
                const SizedBox(width: AppSpace.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Mutual funds', style: textTheme.titleMedium),
                      const SizedBox(height: 2),
                      Text(
                        'Browse equity, debt and hybrid schemes',
                        style: textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.secondaryText,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Products that are not live yet: one quiet line, not tappable.
class _ComingSoonNote extends StatelessWidget {
  const _ComingSoonNote();

  @override
  Widget build(BuildContext context) => Row(
    key: const ValueKey('explore-coming-soon'),
    children: [
      Icon(Icons.schedule_rounded, size: 16, color: AppColors.secondaryText),
      const SizedBox(width: AppSpace.sm),
      Expanded(
        child: Text(
          "Insurance and FD/RD aren't available yet",
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ),
    ],
  );
}
