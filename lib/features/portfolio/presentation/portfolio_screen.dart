import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/external_links.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_async_view.dart';
import '../../../core/widgets/app_financial_widgets.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../l10n/l10n.dart';
import '../../goals/presentation/your_goals_section.dart';
import '../../invest/data/invest_repository.dart';
import '../../invest/domain/invest_order.dart';
import '../../profile/data/profile_repository.dart';
import '../../profile/domain/investor_profile.dart';
import '../application/portfolio_refresh.dart';
import '../data/portfolio_repository.dart';
import '../domain/portfolio.dart';
import 'order_details_sheet.dart';
import 'portfolio_widgets.dart';
import 'redeem_sheet.dart';
import 'tax_report_sheet.dart';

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
        child: RefreshIndicator(
          onRefresh: () async {
            refreshPortfolio(ref);
            ref.invalidate(investorProfileProvider);
            await ref
                .read(portfolioSummaryProvider(_member).future)
                .then<void>((_) {}, onError: (_) {});
          },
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

  Widget _header() => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(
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

  /// Asks which holding to redeem from, then how much. Only the investor's
  /// own holdings can be redeemed, so family members' holdings are left out.
  Future<void> _chooseHolding() async {
    final members =
        ref.read(portfolioSummaryProvider(_member)).value?.members ?? const [];
    final self = members.where((m) => m.isSelf).firstOrNull;
    final HoldingsQuery query = (
      memberId: self?.memberId ?? _member,
      assetClass: null,
      sortByReturn: false,
    );
    final holding = await showModalBottomSheet<Holding>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(sheetContext).height * .7,
          ),
          child: Consumer(
            builder: (context, ref, _) => SingleChildScrollView(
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
                    value: ref.watch(holdingsProvider(query)),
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

  /// Suggests a rebalance when equity is 5 or more points above the target.
  List<Widget> _rebalanceBanner(Allocation allocation) {
    final target = allocation.targetPct?['Equity'];
    if (target == null) return const [];
    final equity = allocation.items
        .where((item) => item.name == 'Equity')
        .fold<double>(0, (sum, item) => sum + item.pct);
    final gap = (equity - target).round();
    if (gap < 5) return const [];
    return [
      const SizedBox(height: 12),
      Container(
        key: const ValueKey('portfolio-rebalance'),
        padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
        decoration: BoxDecoration(
          color: AppColors.warning.withValues(alpha: .1),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: '${context.l10n.rebalanceSuggested} ',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    TextSpan(
                      text: context.l10n.equityAboveTarget(gap, target.round()),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(
              style: _compactButton,
              onPressed: () => context.push(AppRoutes.portfolioAllocation),
              child: Text(context.l10n.review),
            ),
          ],
        ),
      ),
    ];
  }

  Widget _holdingsSection() {
    final l10n = context.l10n;
    final orders =
        ref.watch(ordersProvider((status: null, page: 0))).value?.items ??
        const <PlacedOrder>[];
    final open = [
      for (final order in orders)
        if (order.status == OrderStatus.pending ||
            order.status == OrderStatus.processing)
          order,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeading(
          title: l10n.holdings,
          trailing: TextButton(
            onPressed: () => context.push(AppRoutes.portfolioHoldings),
            child: Text(l10n.seeAll),
          ),
        ),
        AppAsyncView(
          value: ref.watch(holdingsProvider(_holdingsQuery)),
          onRetry: () => ref.invalidate(holdingsProvider),
          builder: (holdings) => holdings.items.isEmpty && open.isEmpty
              ? Card(
                  child: AppMessageState(
                    message: l10n.noHoldings,
                    action: l10n.exploreFunds,
                    onAction: () => context.go(AppRoutes.explore),
                  ),
                )
              : AppRecordCard([
                  for (final order in open)
                    AppRecordRow(
                      title: order.title,
                      subtitle:
                          '${orderTypeLabel(l10n, order.type)} · '
                          '${order.reference}',
                      amount: order.amountLabel,
                      badge: orderStatusBadge(l10n, order.status),
                      onTap: () => showOrderDetails(context, order.reference),
                    ),
                  for (final holding in holdings.items) HoldingRow(holding),
                ]),
        ),
      ],
    );
  }

  Widget _recordLinks() => Wrap(
    spacing: 4,
    children: [
      for (final (label, route) in [
        (context.l10n.holdings, AppRoutes.portfolioHoldings),
        (context.l10n.sips, AppRoutes.portfolioSips),
        (context.l10n.orders, AppRoutes.portfolioOrders),
        (context.l10n.transactions, AppRoutes.portfolioTransactions),
        (context.l10n.allocation, AppRoutes.portfolioAllocation),
      ])
        TextButton(onPressed: () => context.push(route), child: Text(label)),
    ],
  );

  Widget _summaryPanel(PortfolioSummary summary) => Container(
    key: const ValueKey('portfolio-summary-panel'),
    padding: EdgeInsets.all(_isMobile ? 16 : 20),
    decoration: BoxDecoration(
      gradient: LinearGradient(
        colors: AppColors.heroGradient,
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.currentValue,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.heroMuted,
                    ),
                  ),
                  const SizedBox(height: 4),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      formatInr(summary.totals.currentValue),
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(
                            color: Colors.white,
                            height: 1.1,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            _returnToggle(summary),
          ],
        ),
        SizedBox(height: _isMobile ? 12 : 16),
        Row(
          children: [
            for (final (index, (label, value)) in [
              (context.l10n.invested, summary.totals.invested),
              (context.l10n.gain, summary.totals.gain),
              (context.l10n.monthlySip, summary.monthlySip),
            ].indexed) ...[
              if (index > 0) const SizedBox(width: 8),
              Expanded(child: _summaryMetric(label, formatInr(value))),
            ],
          ],
        ),
        SizedBox(height: _isMobile ? 8 : 10),
        Text(
          [
            if (summary.asOf != null)
              context.l10n.navAsOf(formatFullDate(summary.asOf)),
            if (summary.xirr == null) context.l10n.xirrUnavailable,
          ].join(' '),
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: AppColors.heroMuted),
        ),
      ],
    ),
  );

  Widget _summaryMetric(String label, String value) => Container(
    padding: EdgeInsets.all(_isMobile ? 8 : 10),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .14),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(
            context,
          ).textTheme.labelSmall?.copyWith(color: AppColors.heroMuted),
        ),
        SizedBox(height: _isMobile ? 3 : 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    ),
  );

  Widget _returnToggle(PortfolioSummary summary) {
    final l10n = context.l10n;
    final label = _showXirr ? 'XIRR' : l10n.absoluteReturn;
    final percent = _showXirr ? summary.xirr : summary.totals.absoluteReturn;
    final value = percent == null ? '—' : '${percent.toStringAsFixed(1)}%';
    return Tooltip(
      message: l10n.switchReturn,
      child: Material(
        color: Colors.white.withValues(alpha: .2),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(99),
          side: BorderSide(color: Colors.white.withValues(alpha: .35)),
        ),
        child: InkWell(
          key: const ValueKey('portfolio-return-toggle'),
          borderRadius: BorderRadius.circular(99),
          mouseCursor: SystemMouseCursors.click,
          onTap: () => setState(() => _showXirr = !_showXirr),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$label $value',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 6),
                const Icon(
                  Icons.swap_horiz_rounded,
                  color: Colors.white,
                  size: 16,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _advisorCard() {
    final advisor = ref.watch(investorProfileProvider).value?.advisor;
    return advisor == null ? const [] : [_AdvisorCard(advisor)];
  }
}

class _AdvisorCard extends ConsumerWidget {
  const _AdvisorCard(this.advisor);

  final Advisor advisor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final phone = advisor.phone;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: AppColors.surfaceRaised,
              foregroundColor: AppColors.blue,
              child: Text(
                advisor.initials,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.yourAdvisor(advisor.name),
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l10n.nextReview(formatFullDate(advisor.nextReviewOn)),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            if (phone != null) ...[
              const SizedBox(width: 8),
              IconButton.filled(
                key: const ValueKey('advisor-call'),
                tooltip: l10n.callAdvisor,
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.blue,
                  foregroundColor: AppColors.onBlue,
                  shape: const CircleBorder(),
                ),
                onPressed: () async {
                  final opened = await ref.read(linkOpenerProvider)(
                    'tel:${phone.replaceAll(RegExp(r'[^0-9+]'), '')}',
                  );
                  if (!opened && context.mounted) showMessage(context, phone);
                },
                icon: const Icon(Icons.call_outlined),
              ),
            ],
            const SizedBox(width: 8),
            IconButton.outlined(
              key: const ValueKey('advisor-message'),
              tooltip: l10n.messageAdvisor,
              style: IconButton.styleFrom(
                foregroundColor: AppColors.blue,
                side: BorderSide(color: AppColors.blue),
                shape: const CircleBorder(),
              ),
              onPressed: () => context.push(AppRoutes.advisorChat),
              icon: const Icon(Icons.chat_bubble_outline_rounded),
            ),
          ],
        ),
      ),
    );
  }
}
