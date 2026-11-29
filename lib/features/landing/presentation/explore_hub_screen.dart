import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/app_routes.dart';
import '../../../core/widgets/app_action_tile.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_shell.dart';
import '../../mutual_funds/presentation/featured_mutual_funds_section.dart';

const _exploreScale = 1.3;

class ExploreHubScreen extends StatelessWidget {
  const ExploreHubScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Explore'),
      actions: const [AppAuthActions()],
    ),
    body: AppAdaptiveBody(
      selectedIndex: 0,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1050),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                'Explore investment options',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                'Browse research and learn about available products.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.secondaryText,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                key: const ValueKey('explore-search'),
                textInputAction: TextInputAction.search,
                style: Theme.of(
                  context,
                ).textTheme.labelSmall?.copyWith(fontSize: 11 * _exploreScale),
                onSubmitted: (query) {
                  final value = query.trim();
                  if (value.isNotEmpty) {
                    context.push(AppRoutes.schemeDiscovery, extra: value);
                  }
                },
                decoration: const InputDecoration(
                  hintText: 'Search mutual funds or schemes',
                  isDense: true,
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    size: 16 * _exploreScale,
                  ),
                  prefixIconConstraints: BoxConstraints(
                    minWidth: 34 * _exploreScale,
                    minHeight: 32 * _exploreScale,
                  ),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 10 * _exploreScale,
                    vertical: 7 * _exploreScale,
                  ),
                  hintStyle: TextStyle(fontSize: 10 * _exploreScale),
                  filled: true,
                  fillColor: Colors.white,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Investment options',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth >= 300 ? 3 : 2;
                  const gap = 6.0;
                  final width =
                      (constraints.maxWidth - gap * (columns - 1)) / columns;
                  return Wrap(
                    spacing: gap,
                    runSpacing: gap,
                    children: [
                      SizedBox(
                        key: const ValueKey('explore-mutual-funds'),
                        width: width,
                        height: 44 * _exploreScale,
                        child: AppActionTile(
                          title: 'Mutual Funds',
                          icon: Icons.show_chart_rounded,
                          compact: true,
                          showArrow: false,
                          onTap: () => context.push(AppRoutes.schemeDiscovery),
                        ),
                      ),
                      SizedBox(
                        key: const ValueKey('explore-insurance'),
                        width: width,
                        height: 44 * _exploreScale,
                        child: const AppActionTile(
                          title: 'Insurance',
                          icon: Icons.shield_outlined,
                          status: 'Coming soon',
                          showArrow: false,
                          onTap: null,
                          compact: true,
                        ),
                      ),
                      SizedBox(
                        key: const ValueKey('explore-fd-rd'),
                        width: width,
                        height: 44 * _exploreScale,
                        child: const AppActionTile(
                          title: 'FD/RD',
                          icon: Icons.savings_outlined,
                          status: 'Coming soon',
                          showArrow: false,
                          onTap: null,
                          compact: true,
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 24),
              const FeaturedMutualFundsSection(),
            ],
          ),
        ),
      ),
    ),
  );
}
