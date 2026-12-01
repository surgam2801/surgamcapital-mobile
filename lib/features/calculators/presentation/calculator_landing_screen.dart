import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_action_tile.dart';
import '../../../core/widgets/app_financial_widgets.dart';
import '../../../core/widgets/app_shell.dart';
import '../../goals/presentation/your_goals_section.dart';
import 'calculator_tool_catalog.dart';

class CalculatorLandingScreen extends StatelessWidget {
  const CalculatorLandingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isMobile = AppTheme.isMobileWidth(MediaQuery.sizeOf(context).width);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Goals'),
        actions: const [AppAuthActions()],
      ),
      body: AppAdaptiveBody(
        selectedTab: AppTab.goals,
        child: SingleChildScrollView(
          padding: EdgeInsets.all(isMobile ? 16 : 20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const AppSpotlightPanel(
                    eyebrow: 'Plan with clarity',
                    title: 'Plan your investments',
                    description: 'Free to use · No account required.',
                    icon: Icons.calculate_rounded,
                    compact: true,
                  ),
                  SizedBox(height: isMobile ? 16 : 20),
                  const YourGoalsSection(showSeeAll: false),
                  SizedBox(height: isMobile ? 16 : 20),
                  _section(
                    context,
                    title: 'Goal planning',
                    subtitle:
                        'Start with a milestone. Each goal uses the same editable projection engine.',
                    items: goalCalculatorTools,
                    showTileArrow: false,
                  ),
                  SizedBox(height: isMobile ? 16 : 20),
                  _section(
                    context,
                    title: 'Investment calculators',
                    items: investmentCalculatorTools,
                    showTileArrow: false,
                  ),
                  SizedBox(height: isMobile ? 12 : 16),
                  const _IllustrationDisclaimer(),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _section(
    BuildContext context, {
    required String title,
    String? subtitle,
    required List<CalculatorToolOption> items,
    bool showTileArrow = true,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      AppSectionHeading(title: title, subtitle: subtitle),
      LayoutBuilder(
        builder: (context, constraints) {
          final columns = constraints.maxWidth >= 900
              ? 3
              : constraints.maxWidth >= 300
              ? 3
              : constraints.maxWidth >= 220
              ? 2
              : 1;
          final compact = constraints.maxWidth < 900;
          final gap = AppTheme.isMobileWidth(constraints.maxWidth)
              ? 10.0
              : 12.0;
          final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
          return Wrap(
            spacing: gap,
            runSpacing: gap,
            children: [
              for (final item in items)
                SizedBox(
                  key: ValueKey('calculator-${item.id}'),
                  width: width,
                  child: _CalculatorTile(
                    data: item,
                    compact: compact,
                    showArrow: showTileArrow,
                    onTap: () =>
                        context.push('${AppRoutes.calculator}/${item.id}'),
                  ),
                ),
            ],
          );
        },
      ),
    ],
  );
}

class _CalculatorTile extends StatelessWidget {
  const _CalculatorTile({
    required this.data,
    required this.onTap,
    required this.showArrow,
    this.compact = false,
  });

  final CalculatorToolOption data;
  final VoidCallback onTap;
  final bool showArrow;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return AppActionTile(
        title: data.title,
        icon: data.icon,
        onTap: onTap,
        showArrow: showArrow,
      );
    }
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.blue.withValues(alpha: .11),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Icon(data.icon, color: AppColors.blue, size: 25),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data.title,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 5),
                    Text(
                      data.description,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 10),
                    const Row(
                      children: [
                        Text(
                          'Calculate',
                          style: TextStyle(
                            color: AppColors.blue,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(width: 4),
                        Icon(
                          Icons.arrow_forward_rounded,
                          size: 16,
                          color: AppColors.blue,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IllustrationDisclaimer extends StatelessWidget {
  const _IllustrationDisclaimer();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: AppColors.border),
    ),
    child: const Text(
      'Calculators provide illustrative estimates only. Mutual fund returns are market-linked and are not guaranteed.',
      style: TextStyle(height: 1.4),
    ),
  );
}
