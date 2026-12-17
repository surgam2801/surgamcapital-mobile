import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/app_financial_widgets.dart';
import '../../../core/widgets/app_shell.dart';
import '../../authentication/data/authentication_providers.dart';
import '../../goals/presentation/your_goals_section.dart';
import '../data/demo_portfolio_repository.dart';
import 'demo_portfolio_screen.dart';
import 'server_records.dart';

/// The investor's portfolio: value and returns, goals, asset mix, holdings,
/// orders in progress and advisor.
class PortfolioScreen extends ConsumerStatefulWidget {
  const PortfolioScreen({super.key});

  @override
  ConsumerState<PortfolioScreen> createState() => _PortfolioScreenState();
}

class _PortfolioScreenState extends ConsumerState<PortfolioScreen> {
  /// Family member filter; null shows the whole family.
  String? _member;
  bool _showXirr = true;

  bool get _isMobile =>
      AppTheme.isMobileWidth(MediaQuery.sizeOf(context).width);

  HoldingsQuery get _holdingsQuery =>
      (memberId: _member, assetClass: null, sortByReturn: false);

  @override
  Widget build(BuildContext context) {
    final summary = ref.watch(portfolioSummaryProvider(_member));
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.navPortfolio),
        actions: const [AppLanguageToggle(), SizedBox(width: 12)],
      ),
      body: AppAdaptiveBody(
        selectedTab: AppTab.portfolio,
        child: SingleChildScrollView(
          padding: EdgeInsets.all(isMobile ? 16 : 20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const AppPageHeader(
                    eyebrow: 'Investor home',
                    title: 'Investor profile',
                    subtitle:
                        'Your name and advisor details will appear when profile data is connected.',
                  ),
                  const _PortfolioSummary(),
                  SizedBox(height: isMobile ? 16 : 20),
                  const YourGoalsSection(),
                  SizedBox(height: isMobile ? 10 : 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final section in const [
                          'Overview',
                          'Holdings',
                          'SIPs',
                          'Orders',
                          'Transactions',
                          'Allocation',
                        ]) ...[
                          AppPillTab(
                            label: section,
                            selected: _section == section,
                            onTap: () => setState(() => _section = section),
                          ),
                          const SizedBox(width: 8),
                        ],
                      ],
                    ),
                  ),
                  SizedBox(height: isMobile ? 11 : 14),
                  if (_section == 'Overview') ...[
                    const AppSectionHeading(
                      title: 'Portfolio performance',
                      subtitle:
                          'Dated cash flows and valuations are required for returns.',
                    ),
                    const _UnavailablePanel(
                      icon: Icons.show_chart_rounded,
                      title: 'Performance history is not available yet',
                      description:
                          'No confirmed portfolio cash flows or holding valuations are synchronized, so there is no chart or return figure to display.',
                      child: _PerformanceRanges(),
                    ),
                    SizedBox(height: isMobile ? 11 : 14),
                    const AppSectionHeading(
                      title: 'Portfolio status',
                      subtitle: 'No verified investor holdings are available.',
                    ),
                    const _UnavailablePanel(
                      icon: Icons.inventory_2_outlined,
                      title: 'No synchronized holdings',
                      description:
                          'Only confirmed allotments and applicable current NAVs can be shown here.',
                    ),
                  ] else if (_section == 'Holdings') ...[
                    const AppSectionHeading(title: 'My holdings'),
                    const _UnavailablePanel(
                      icon: Icons.inventory_2_outlined,
                      title: 'No synchronized holdings',
                      description:
                          'Holdings require confirmed folio/allotment records, adjusted units and current applicable NAVs.',
                    ),
                  ] else if (_section == 'Allocation') ...[
                    const AppSectionHeading(title: 'Portfolio allocation'),
                    const _UnavailablePanel(
                      icon: Icons.donut_large_rounded,
                      title:
                          'Allocation will appear when holdings are synchronized',
                      description:
                          'Equity, debt, hybrid and other values and percentages are currently unavailable.',
                    ),
                  ] else ...[
                    AppSectionHeading(
                      title: switch (_section) {
                        'SIPs' => 'My SIPs',
                        'Orders' => 'Order history',
                        _ => 'Transactions',
                      },
                      subtitle: switch (_section) {
                        'SIPs' => 'Recurring schedules and instalments.',
                        'Orders' =>
                          'Order acknowledgements are not allotments.',
                        _ => 'Confirmed investment activity.',
                      },
                    ),
                    if (authMode != 'mock' && _section != 'Transactions')
                      ServerRecordsList(
                        kind: _section == 'SIPs'
                            ? ServerRecordKind.sips
                            : ServerRecordKind.orders,
                      )
                    else
                      _PortfolioShortcut(
                        icon: _section == 'SIPs'
                            ? Icons.autorenew_rounded
                            : _section == 'Orders'
                            ? Icons.receipt_long_outlined
                            : Icons.swap_horiz_rounded,
                        title: switch (_section) {
                          'SIPs' => 'No synchronized SIP records',
                          'Orders' => 'No order records available',
                          _ => 'No confirmed transactions available',
                        },
                        subtitle:
                            'Portfolio records are unavailable until verified data is synchronized.',
                        onTap: () => context.push(
                          _section == 'SIPs'
                              ? AppRoutes.portfolioSips
                              : _section == 'Orders'
                              ? AppRoutes.portfolioOrders
                              : AppRoutes.portfolioTransactions,
                        ),
                      ),
                  ],
                  if (_section == 'Overview')
                    SizedBox(height: isMobile ? 11 : 14),
                  if (_section == 'Overview')
                    AppSectionHeading(
                      title: 'Quick access',
                      subtitle: 'Portfolio activity and recurring plans.',
                    ),
                  if (_section == 'Overview')
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final columns = constraints.maxWidth >= 1000
                            ? 4
                            : constraints.maxWidth >= 440
                            ? 2
                            : 1;
                        return GridView.count(
                          crossAxisCount: columns,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: columns == 1 ? 2.2 : 1.65,
                          children: [
                            _PortfolioShortcut(
                              icon: Icons.autorenew_rounded,
                              title: 'My SIPs',
                              subtitle: 'Schedules and instalments',
                              onTap: () =>
                                  context.push(AppRoutes.portfolioSips),
                            ),
                            _PortfolioShortcut(
                              icon: Icons.swap_horiz_rounded,
                              title: 'Transactions',
                              subtitle: 'Confirmed activity',
                              onTap: () =>
                                  context.push(AppRoutes.portfolioTransactions),
                            ),
                            _PortfolioShortcut(
                              icon: Icons.receipt_long_outlined,
                              title: 'Order history',
                              subtitle: 'Order lifecycle status',
                              onTap: () =>
                                  context.push(AppRoutes.portfolioOrders),
                            ),
                            _PortfolioShortcut(
                              icon: Icons.donut_large_rounded,
                              title: 'Allocation',
                              subtitle: 'Category breakdown',
                              onTap: () =>
                                  context.push(AppRoutes.portfolioAllocation),
                            ),
                          ],
                        );
                      },
                    ),
                  SizedBox(height: isMobile ? 10 : 12),
                  const AppSourceNote(
                    source: 'Data status',
                    caption:
                        'Portfolio APIs and BSE/RTA allotment synchronization are not configured in this application yet.',
                    tone: AppStatusTone.warning,
                  ),
                  SizedBox(height: isMobile ? 10 : 12),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class PortfolioFeatureScreen extends StatelessWidget {
  const PortfolioFeatureScreen({
    super.key,
    required this.title,
    required this.description,
    required this.icon,
    required this.contextLabel,
    this.sections = const [],
    this.fields = const [],
    this.schemeId,
  });

  final String title;
  final String description;
  final IconData icon;
  final String contextLabel;
  final List<String> sections;
  final List<String> fields;
  final String? schemeId;

  @override
  Widget build(BuildContext context) {
    if (portfolioDemoMode) {
      return DemoPortfolioFeatureScreen(title: title, schemeId: schemeId);
    }
    final records = switch (title) {
      'My SIPs' => ServerRecordKind.sips,
      'Order history' => ServerRecordKind.orders,
      _ => null,
    };
    if (authMode != 'mock' && records != null) {
      return Scaffold(
        appBar: AppBar(title: Text(title), actions: const [AppAuthActions()]),
        body: AppAdaptiveBody(
          selectedTab: AppTab.portfolio,
          contentMaxWidth: 720,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [ServerRecordsList(kind: records)],
          ),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text(title), actions: const [AppAuthActions()]),
      body: AppAdaptiveBody(
        selectedTab: AppTab.portfolio,
        child: Center(
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.all(_isMobile ? 16 : 20),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1120),
                child: AppAsyncView(
                  value: summary,
                  onRetry: () => refreshPortfolio(ref),
                  builder: (summary) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _header(),
                      if (summary.members.length > 1) ...[
                        _memberChips(summary.members),
                        const SizedBox(height: 12),
                      ],
                      _summaryPanel(summary),
                      const SizedBox(height: 16),
                      const YourGoalsSection(),
                      const SizedBox(height: 12),
                      ..._assetMix(),
                      _holdingsSection(),
                      const SizedBox(height: 8),
                      _recordLinks(),
                      const SizedBox(height: 12),
                      ..._advisorCard(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String get _sectionTitle => switch (title) {
    'My SIPs' => 'SIP status',
    'Transaction history' => 'Transaction types',
    'Order history' => 'Order status',
    'Portfolio allocation' => 'Allocation categories',
    _ => 'Sections',
  };
}

class _PortfolioSummary extends StatelessWidget {
  const _PortfolioSummary();

  static const _metrics = [
    (
      'Current value',
      'Requires confirmed units × latest NAV',
      Icons.account_balance_wallet_outlined,
    ),
    (
      'Total invested',
      'Requires reconciled transaction history',
      Icons.savings_outlined,
    ),
    (
      'Total returns',
      'Current value less current cost basis',
      Icons.trending_up_rounded,
    ),
    (
      'Absolute return',
      'Unavailable until cost basis is verified',
      Icons.percent_rounded,
    ),
    (
      'Portfolio XIRR',
      'Requires dated investor cash flows',
      Icons.show_chart_rounded,
    ),
    ('Last updated', 'No portfolio sync has completed', Icons.sync_outlined),
  ];

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.all(
      AppTheme.isMobileWidth(MediaQuery.sizeOf(context).width) ? 16 : 20,
    ),
    decoration: BoxDecoration(
      color: AppColors.hero,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      border: Border.all(color: Colors.white.withValues(alpha: .1)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.goodMorning,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              Text(
                ref.watch(investorProfileProvider).value?.fullName ?? '—',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ],
          ),
        ),
        OutlinedButton(
          key: const ValueKey('portfolio-tax'),
          style: _compactButton,
          onPressed: () => showTaxReportSheet(context),
          child: Text(context.l10n.tax),
        ),
        const SizedBox(width: 8),
        FilledButton(
          key: const ValueKey('portfolio-redeem'),
          style: _compactButton,
          onPressed: () => _chooseHolding(),
          child: Text(context.l10n.redeem),
        ),
      ],
    ),
  );

  static const _compactButton = ButtonStyle(
    minimumSize: WidgetStatePropertyAll(Size(0, 40)),
    padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 16)),
  );

class _UnavailablePanel extends StatelessWidget {
  const _UnavailablePanel({
    required this.icon,
    required this.title,
    required this.description,
    this.child,
  });

  final IconData icon;
  final String title;
  final String description;
  final Widget? child;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: EdgeInsets.all(
      AppTheme.isMobileWidth(MediaQuery.sizeOf(context).width) ? 14 : 18,
    ),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      border: Border.all(color: AppColors.border),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: AppColors.surfaceRaised,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Icon(icon, color: AppColors.blue),
            ),
            SizedBox(
              width: AppTheme.isMobileWidth(MediaQuery.sizeOf(context).width)
                  ? 8
                  : 12,
            ),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    child: Text(
                      context.l10n.redeemFrom,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  AppAsyncView(
                    value: ref.watch(holdingsProvider(_holdingsQuery)),
                    onRetry: () => ref.invalidate(holdingsProvider),
                    builder: (holdings) => holdings.items.isEmpty
                        ? AppMessageState(message: context.l10n.noHoldings)
                        : Column(
                            children: [
                              for (final holding in holdings.items)
                                ListTile(
                                  dense: true,
                                  title: Text(holding.schemeName),
                                  trailing: Text(formatInr(holding.value)),
                                  onTap: () =>
                                      Navigator.pop(sheetContext, holding),
                                ),
                            ],
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    if (holding != null && mounted) {
      await redeemHolding(context, ref, holding);
    }
  }

  Widget _memberChips(List<PortfolioMember> members) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      children: [
        for (final (id, name) in [
          (null, context.l10n.family),
          for (final member in members) (member.memberId, member.name),
        ]) ...[
          AppPillTab(
            key: ValueKey('portfolio-member-${id ?? 'all'}'),
            label: name,
            selected: _member == id,
            onTap: () => setState(() => _member = id),
          ),
          const SizedBox(width: 8),
        ],
      ],
    ),
  );

  /// Asset mix, and a rebalance hint when the advisor has set a target mix.
  List<Widget> _assetMix() {
    final allocation = ref
        .watch(
          allocationProvider((by: AllocationBy.assetClass, memberId: _member)),
        )
        .value;
    if (allocation == null || allocation.items.isEmpty) return const [];
    return [
      AllocationCard(allocation.items, title: context.l10n.assetMix),
      ..._rebalanceBanner(allocation),
      const SizedBox(height: 16),
    ];
  }

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    child: Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(
            AppTheme.isMobileWidth(MediaQuery.sizeOf(context).width) ? 14 : 16,
          ),
          child: Row(
            children: [
              Icon(icon, color: AppColors.blue, size: 24),
              SizedBox(
                width: AppTheme.isMobileWidth(MediaQuery.sizeOf(context).width)
                    ? 10
                    : 12,
              ),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleSmall),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 14,
                color: AppColors.secondaryText,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
