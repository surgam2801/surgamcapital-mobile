import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_haptics.dart';
import '../../../core/widgets/app_financial_widgets.dart';
import '../../../core/widgets/app_shell.dart';
import '../../goals/presentation/your_goals_section.dart';
import '../../invest/data/invest_repository.dart';
import '../../invest/domain/invest_order.dart';
import '../../invest/presentation/invest_screen.dart';
import '../../../l10n/l10n.dart';
import '../data/demo_portfolio_repository.dart';
import '../domain/demo_portfolio.dart';
import '../../../core/utils/formatters.dart';

const _repository = DemoPortfolioRepository();

/// Chart series colours: the theme's own blue, navy and teal first, then a
/// few muted fixed hues for longer lists.
List<Color> get _chartColors => [
  AppColors.blue,
  AppColors.navy,
  AppColors.teal,
  const Color(0xFF8C7BA8),
  const Color(0xFFB59A62),
  const Color(0xFF7D9AA8),
];

/// "2026-11-20" as "20 Nov 2026"; other text is shown as is.
String _isoToDisplay(String value) {
  final date = DateTime.tryParse(value);
  return date == null ? value : formatDate(date);
}

class DemoPortfolioScreen extends StatefulWidget {
  const DemoPortfolioScreen({super.key});

  @override
  State<DemoPortfolioScreen> createState() => _DemoPortfolioScreenState();
}

class _DemoPortfolioScreenState extends State<DemoPortfolioScreen> {
  /// Family member filter; null shows all goals.
  String? _member;
  bool _showXirr = true;

  bool get _isMobile =>
      AppTheme.isMobileWidth(MediaQuery.sizeOf(context).width);

  @override
  Widget build(BuildContext context) {
    final isMobile = _isMobile;
    final holdings = _repository.holdingsOf(_member);
    final summary = _repository.summaryOf(holdings);
    final monthlySip = holdings.fold<double>(
      0,
      (total, holding) =>
          total +
          (_repository.activeSipFor(holding.schemeName)?.monthlyAmount ?? 0),
    );
    final allocation = _repository.allocation('Asset class', of: holdings);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.navPortfolio),
        actions: const [
          AppAuthActions(),
          AppLanguageToggle(),
          SizedBox(width: 8),
          _DemoHeaderBadge(),
          SizedBox(width: 12),
        ],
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
                  _header(holdings),
                  _memberChips(),
                  const SizedBox(height: 12),
                  _summaryPanel(summary, monthlySip),
                  const SizedBox(height: 16),
                  const YourGoalsSection(),
                  const SizedBox(height: 12),
                  _assetMix(allocation),
                  ..._rebalanceBanner(allocation),
                  const SizedBox(height: 16),
                  _holdingsSection(holdings),
                  const SizedBox(height: 8),
                  _recordLinks(),
                  const SizedBox(height: 12),
                  _advisorCard(),
                  const SizedBox(height: 12),
                  const _DemoDisclaimer(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _header(List<DemoHolding> holdings) => Padding(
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
              Text('Priya Nair', style: Theme.of(context).textTheme.titleLarge),
            ],
          ),
        ),
        OutlinedButton(
          style: _compactButton,
          onPressed: () => _showSampleOnly(context, 'Tax reports'),
          child: _SampleLabel(context.l10n.tax),
        ),
        const SizedBox(width: 8),
        FilledButton(
          key: const ValueKey('portfolio-redeem'),
          style: _compactButton,
          onPressed: () => _redeem(holdings),
          child: _SampleLabel(context.l10n.redeem),
        ),
      ],
    ),
  );

  static const _compactButton = ButtonStyle(
    minimumSize: WidgetStatePropertyAll(Size(0, 44)),
    padding: WidgetStatePropertyAll(
      EdgeInsets.symmetric(horizontal: 14, vertical: 4),
    ),
  );

  Widget _memberChips() => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      children: [
        for (final member in [null, ...DemoPortfolioRepository.members]) ...[
          AppPillTab(
            key: ValueKey('portfolio-member-${member ?? 'all'}'),
            label: switch (member) {
              null => context.l10n.allGoals,
              'Family' => context.l10n.family,
              _ => member,
            },
            selected: _member == member,
            onTap: () => setState(() => _member = member),
          ),
          const SizedBox(width: 8),
        ],
      ],
    ),
  );

  Widget _assetMix(List<DemoAllocation> allocation) =>
      _AllocationCard(allocation, title: context.l10n.assetMixSample);

  /// Suggests a rebalance when equity is 5 or more points above the plan.
  List<Widget> _rebalanceBanner(List<DemoAllocation> allocation) {
    const equityTarget = 55;
    final total = allocation.fold<double>(0, (sum, item) => sum + item.value);
    final equity = allocation
        .where((item) => item.name == 'Equity')
        .fold<double>(0, (sum, item) => sum + item.value);
    final gap = total == 0 ? 0 : (equity / total * 100).round() - equityTarget;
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
                      text: context.l10n.equityAboveTarget(gap, equityTarget),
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

  Widget _holdingsSection(List<DemoHolding> holdings) => Consumer(
    builder: (context, ref, _) {
      final orders = ref.watch(placedOrdersProvider).value ?? const [];
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSectionHeading(
            title: context.l10n.holdings,
            trailing: TextButton(
              onPressed: () => context.push(AppRoutes.portfolioHoldings),
              child: Text(context.l10n.seeAll),
            ),
          ),
          AppRecordCard([
            for (final order in orders.reversed)
              AppRecordRow(
                title: order.goalName ?? order.lines.first.schemeName,
                subtitle: order.mode == InvestMode.sip
                    ? 'New SIP · first debit ${formatDayMonth(order.firstDebit)}'
                    : 'Lump sum',
                amount: formatInr(order.amount),
                badge: _statusBadge('Processing'),
              ),
            for (final holding in holdings) _holdingRow(context, holding),
          ]),
        ],
      );
    },
  );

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

  Future<void> _redeem(List<DemoHolding> holdings) async {
    final holding = await showModalBottomSheet<DemoHolding>(
      context: context,
      useSafeArea: true,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Redeem from',
                    style: Theme.of(sheetContext).textTheme.titleMedium,
                  ),
                  Text(
                    'Sample only. No order will be placed.',
                    style: Theme.of(sheetContext).textTheme.bodySmall?.copyWith(
                      color: AppColors.secondaryText,
                    ),
                  ),
                ],
              ),
            ),
            for (final holding in holdings)
              ListTile(
                dense: true,
                title: Text(holding.schemeName),
                trailing: Text(formatInr(holding.currentValue)),
                onTap: () => Navigator.pop(sheetContext, holding),
              ),
          ],
        ),
      ),
    );
    if (holding != null && mounted) _showDemoNotice(context, 'Redeem');
  }

  Widget _summaryPanel(
    DemoPortfolioSummary summary,
    double monthlySipCommitment,
  ) => Container(
    key: const ValueKey('portfolio-summary-panel'),
    padding: EdgeInsets.all(_isMobile ? 16 : 20),
    decoration: BoxDecoration(
      gradient: LinearGradient(
        colors: AppColors.heroGradient,
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.circular(AppRadius.lg),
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
                    context.l10n.currentValueSample,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.heroMuted,
                    ),
                  ),
                  const SizedBox(height: 4),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      formatInr(summary.currentValue),
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(
                            color: Colors.white,
                            height: 1.1,
                            fontWeight: FontWeight.w700,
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
            Expanded(
              child: _summaryMetric(
                context.l10n.invested,
                formatInr(summary.invested),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _summaryMetric(
                context.l10n.gain,
                formatSignedInr(summary.gain),
                valueColor: summary.gain < 0
                    ? _onHero(AppColors.loss)
                    : _onHero(AppColors.gain),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _summaryMetric(
                context.l10n.monthlySip,
                formatInr(monthlySipCommitment),
              ),
            ),
          ],
        ),
        SizedBox(height: _isMobile ? 8 : 10),
        Text(
          'Updated ${formatDate(summary.lastUpdated)}. '
          '${context.l10n.xirrNote}',
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: AppColors.heroMuted),
        ),
      ],
    ),
  );

  /// [color] lightened so it reads on the dark hero gradient.
  Color _onHero(Color color) => Color.lerp(color, Colors.white, .45)!;

  Widget _summaryMetric(String label, String value, {Color? valueColor}) =>
      Container(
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
                  color: valueColor ?? Colors.white,
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ],
        ),
      );

  Widget _returnToggle(DemoPortfolioSummary summary) {
    final label = _showXirr ? 'XIRR' : 'ABSOLUTE';
    final value = _showXirr
        ? formatSignedPct(summary.xirr)
        : formatSignedPct(summary.absoluteReturn, decimals: 2);
    final reduced = AppMotion.reduced(context);
    return Tooltip(
      message: 'Tap to switch to ${_showXirr ? 'absolute return' : 'XIRR'}',
      child: Material(
        color: Colors.white.withValues(alpha: .2),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          side: BorderSide(color: Colors.white.withValues(alpha: .35)),
        ),
        child: InkWell(
          key: const ValueKey('portfolio-return-toggle'),
          borderRadius: BorderRadius.circular(AppRadius.pill),
          mouseCursor: SystemMouseCursors.click,
          onTap: () {
            AppHaptics.toggle();
            setState(() => _showXirr = !_showXirr);
          },
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedSwitcher(
                    duration: AppMotion.fadeOf(context, AppMotion.medium),
                    switchInCurve: AppMotion.easeOut,
                    switchOutCurve: AppMotion.exit,
                    layoutBuilder: (current, previous) => Stack(
                      alignment: Alignment.centerRight,
                      children: [...previous, ?current],
                    ),
                    transitionBuilder: (child, animation) {
                      final fade = FadeTransition(
                        opacity: animation,
                        child: child,
                      );
                      if (reduced) return fade;
                      return SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0, 4 / 20),
                          end: Offset.zero,
                        ).animate(animation),
                        child: fade,
                      );
                    },
                    child: Text(
                      '$label $value',
                      key: ValueKey(_showXirr),
                      semanticsLabel:
                          '${_showXirr ? 'XIRR' : 'Absolute return'} $value. '
                          'Tap to switch return type.',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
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
      ),
    );
  }

  Widget _advisorCard() => Container(
    padding: EdgeInsets.all(_isMobile ? 14 : 16),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: AppColors.border),
    ),
    child: Row(
      children: [
        CircleAvatar(
          radius: 24,
          backgroundColor: AppColors.surfaceRaised,
          foregroundColor: AppColors.blue,
          child: Text('RK', style: TextStyle(fontWeight: FontWeight.w700)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.yourAdvisor('Rahul Kumar'),
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 2),
              Text(
                context.l10n.nextReview('12 Dec'),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        IconButton.filled(
          key: const ValueKey('advisor-call'),
          tooltip: context.l10n.callAdvisor,
          style: IconButton.styleFrom(
            backgroundColor: AppColors.blue,
            foregroundColor: AppColors.onBlue,
            shape: const CircleBorder(),
          ),
          onPressed: () => _showSampleOnly(context, 'Calling your advisor'),
          icon: const Icon(Icons.call_outlined),
        ),
        const SizedBox(width: 8),
        IconButton.outlined(
          key: const ValueKey('advisor-message'),
          tooltip: context.l10n.messageAdvisor,
          style: IconButton.styleFrom(
            foregroundColor: AppColors.blue,
            side: BorderSide(color: AppColors.blue),
            shape: const CircleBorder(),
          ),
          onPressed: () => _showSampleOnly(context, 'Messaging your advisor'),
          icon: const Icon(Icons.chat_bubble_outline_rounded),
        ),
      ],
    ),
  );
}

/// Holdings, holding details, SIPs, orders, transactions and allocation.
/// They share the portfolio page's building blocks: a summary strip, pill
/// filters and compact record lists.
class DemoPortfolioFeatureScreen extends StatefulWidget {
  const DemoPortfolioFeatureScreen({
    super.key,
    required this.title,
    this.schemeId,
  });

  final String title;
  final String? schemeId;

  @override
  State<DemoPortfolioFeatureScreen> createState() =>
      _DemoPortfolioFeatureScreenState();
}

class _DemoPortfolioFeatureScreenState
    extends State<DemoPortfolioFeatureScreen> {
  String _filter = 'All';
  String _allocationBy = 'Asset class';
  bool _sortByReturn = false;

  @override
  Widget build(BuildContext context) {
    final holding = widget.title == 'Holding details'
        ? _repository.holding(widget.schemeId ?? '')
        : null;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: const [
          AppAuthActions(),
          _DemoHeaderBadge(),
          SizedBox(width: 12),
        ],
      ),
      body: AppAdaptiveBody(
        selectedTab: AppTab.portfolio,
        bottomAction: holding == null ? null : _holdingActions(holding),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            ...switch (widget.title) {
              'Holding details' => _holdingDetails(holding),
              'My holdings' => _holdings(),
              'My SIPs' => _sips(),
              'Order history' => _orders(),
              'Transaction history' => _transactions(),
              _ => _allocation(),
            },
            const SizedBox(height: 12),
            const _DemoDisclaimer(),
          ],
        ),
      ),
    );
  }

  Widget _filters(List<String> values) => _PillRow(
    values: values,
    selected: _filter,
    onSelected: (value) => setState(() => _filter = value),
  );

  List<Widget> _holdings() {
    final holdings =
        _repository.holdings
            .where((h) => _filter == 'All' || h.assetClass == _filter)
            .toList()
          ..sort(
            (a, b) => _sortByReturn
                ? b.returnPercent.compareTo(a.returnPercent)
                : b.currentValue.compareTo(a.currentValue),
          );
    final summary = _repository.summaryOf(holdings);
    return [
      AppSummaryStrip([
        ('Current value', formatInr(summary.currentValue)),
        ('Invested', formatInr(summary.invested)),
        ('Gain', formatSignedInr(summary.gain)),
      ]),
      const SizedBox(height: 12),
      Row(
        children: [
          Expanded(child: _filters(const ['All', 'Equity', 'Debt', 'Hybrid'])),
          TextButton.icon(
            onPressed: () => setState(() => _sortByReturn = !_sortByReturn),
            icon: const Icon(Icons.sort_rounded, size: 18),
            label: Text(_sortByReturn ? 'Return' : 'Value'),
          ),
        ],
      ),
      const SizedBox(height: 8),
      AppRecordCard([
        for (final holding in holdings) _holdingRow(context, holding),
      ]),
    ];
  }

  List<Widget> _holdingDetails(DemoHolding? holding) {
    if (holding == null) {
      return const [Text('This sample holding is not available.')];
    }
    return [
      Text(holding.schemeName, style: Theme.of(context).textTheme.titleMedium),
      Text(
        '${holding.amcName} · ${holding.category}',
        style: Theme.of(context).textTheme.bodySmall,
      ),
      const SizedBox(height: 12),
      AppSummaryStrip([
        ('Current value', formatInr(holding.currentValue)),
        ('Invested', formatInr(holding.invested)),
        ('Return', formatSignedPct(holding.returnPercent)),
      ]),
      const SizedBox(height: 12),
      Card(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Value vs invested (sample)',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 120,
                child: Semantics(
                  label:
                      'Sample chart. Value grows to '
                      '${formatInr(holding.currentValue)} against '
                      '${formatInr(holding.invested)} invested.',
                  excludeSemantics: true,
                  child: CustomPaint(
                    painter: _PortfolioLinePainter([
                      for (var month = 0; month <= 12; month++)
                        DemoPerformancePoint(
                          date: DateTime(2025, month + 1, 1),
                          invested: holding.invested * (.2 + .8 * month / 12),
                          value:
                              holding.currentValue * (.18 + .82 * month / 12),
                        ),
                    ]),
                    child: const SizedBox.expand(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 12),
      AppRecordCard([
        for (final (label, value) in [
          ('Gain', formatSignedInr(holding.gain)),
          ('Units', holding.units.toStringAsFixed(3)),
          ('Average NAV', formatNav(holding.averagePurchaseNav)),
          (
            'Latest NAV',
            '${formatNav(holding.latestNav)} · ${_isoToDisplay(holding.navDate)}',
          ),
          ('XIRR (illustrative)', formatSignedPct(holding.xirr)),
          ('Folio', holding.folio),
          ('Plan · option', '${holding.plan} · ${holding.option}'),
          (
            'SIP',
            switch (_repository.activeSipFor(holding.schemeName)) {
              final sip? =>
                '${formatInr(sip.monthlyAmount)} · ${sip.status.toLowerCase()}',
              null => 'None',
            },
          ),
        ])
          AppFactRow(label, value),
      ]),
    ];
  }

  Widget _holdingActions(DemoHolding holding) => SafeArea(
    top: false,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () => _showDemoNotice(context, 'Redeem'),
              child: _SampleLabel(context.l10n.redeem),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Consumer(
              builder: (context, ref, _) => ElevatedButton(
                onPressed: () => startInvesting(
                  context,
                  ref,
                  InvestRequest.single(
                    mode: InvestMode.lumpsum,
                    schemeId: holding.id,
                    schemeName: holding.schemeName,
                    assetClass: holding.assetClass,
                    amount: 25000,
                  ),
                ),
                child: const Text('Invest more'),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  List<Widget> _sips() {
    final sips = _repository.sips
        .where((sip) => _filter == 'All' || sip.status == _filter)
        .toList();
    return [
      AppSummaryStrip([
        ('Monthly total', formatInr(_repository.monthlySipCommitment)),
        ('Running', '${_repository.scheduledSipCount}'),
        ('All SIPs', '${_repository.sips.length}'),
      ]),
      const SizedBox(height: 12),
      _filters(const ['All', 'Active', 'Upcoming', 'Paused', 'Completed']),
      const SizedBox(height: 8),
      AppRecordCard([
        for (final sip in sips)
          AppRecordRow(
            title: sip.schemeName,
            subtitle:
                '${_ordinal(sip.sipDay)} of month · next ${_isoToDisplay(sip.nextInstallment)} · '
                '${sip.successfulInstallments}/${sip.installments} paid',
            amount: '${formatInr(sip.monthlyAmount)}/mo',
            badge: _statusBadge(sip.status),
            onTap: () => _showSipDetails(sip),
          ),
      ]),
    ];
  }

  List<Widget> _orders() => [
    _filters(const ['All', 'Pending', 'Processing', 'Successful', 'Failed']),
    const SizedBox(height: 8),
    Consumer(
      builder: (context, ref, _) {
        final placed = _filter == 'All' || _filter == 'Processing'
            ? ref.watch(placedOrdersProvider).value ?? const <PlacedOrder>[]
            : const <PlacedOrder>[];
        return AppRecordCard([
          for (final order in placed.reversed)
            AppRecordRow(
              title: order.goalName ?? order.lines.first.schemeName,
              subtitle:
                  '${order.mode == InvestMode.sip ? 'SIP' : 'Lump sum'} · '
                  '${order.reference}',
              amount: formatInr(order.amount),
              badge: _statusBadge('Processing'),
            ),
          for (final order in _repository.orders)
            if (_filter == 'All' || order.status == _filter)
              AppRecordRow(
                title: order.schemeName,
                subtitle: '${order.type} · ${_isoToDisplay(order.date)}',
                amount: formatInr(order.amount),
                badge: _statusBadge(order.status),
              ),
        ]);
      },
    ),
  ];

  List<Widget> _transactions() {
    final types = {for (final t in _repository.transactions) t.type};
    return [
      _filters(['All', ...types]),
      const SizedBox(height: 8),
      AppRecordCard([
        for (final transaction in _repository.transactions)
          if (_filter == 'All' || transaction.type == _filter)
            AppRecordRow(
              title: transaction.schemeName,
              subtitle:
                  '${transaction.type} · ${_isoToDisplay(transaction.date)} · '
                  '${transaction.units.toStringAsFixed(2)} units',
              amount: formatInr(transaction.amount),
              badge: _statusBadge('Confirmed'),
            ),
      ]),
    ];
  }

  List<Widget> _allocation() => [
    _PillRow(
      values: const ['Asset class', 'Category', 'AMC', 'Scheme'],
      selected: _allocationBy,
      onSelected: (value) => setState(() => _allocationBy = value),
    ),
    const SizedBox(height: 8),
    _AllocationCard(
      _repository.allocation(_allocationBy),
      title: 'By ${_allocationBy.toLowerCase()} (sample)',
      showAmounts: true,
    ),
  ];

  Future<void> _showSipDetails(DemoSip sip) => showModalBottomSheet<void>(
    context: context,
    useSafeArea: true,
    showDragHandle: true,
    builder: (sheetContext) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              sip.schemeName,
              style: Theme.of(sheetContext).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            for (final (label, value) in [
              ('Amount', '${formatInr(sip.monthlyAmount)} every month'),
              ('SIP date', '${_ordinal(sip.sipDay)} of month'),
              ('Started', _isoToDisplay(sip.startDate)),
              ('Next instalment', _isoToDisplay(sip.nextInstallment)),
              ('Status', sip.status),
              ('Mandate', sip.mandateStatus),
            ])
              AppFactRow(label, value),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () {
                Navigator.pop(sheetContext);
                _showDemoNotice(context, 'Pause or stop SIP');
              },
              child: const Text('Pause or stop SIP'),
            ),
          ],
        ),
      ),
    ),
  );
}

String _ordinal(int day) => switch (day) {
  1 || 21 => '${day}st',
  2 || 22 => '${day}nd',
  3 || 23 => '${day}rd',
  _ => '${day}th',
};

AppStatusBadge _statusBadge(String status) => AppStatusBadge(
  label: status.replaceAll(' (demo)', ''),
  tone: switch (status.toLowerCase()) {
    'active' || 'successful' || 'confirmed' => AppStatusTone.success,
    'upcoming' || 'processing' || 'pending' => AppStatusTone.info,
    'paused' => AppStatusTone.warning,
    'failed' => AppStatusTone.error,
    _ => AppStatusTone.neutral,
  },
);

/// A holding as one compact row; opens the holding details.
Widget _holdingRow(BuildContext context, DemoHolding holding) => AppRecordRow(
  title: holding.schemeName,
  subtitle: switch (_repository.activeSipFor(holding.schemeName)) {
    final sip? => context.l10n.sipWithStatus(
      formatInr(sip.monthlyAmount),
      switch (sip.status) {
        'Active' => context.l10n.statusActive,
        'Upcoming' => context.l10n.statusUpcoming,
        _ => sip.status.toLowerCase(),
      },
    ),
    null => context.l10n.noActiveSip,
  },
  amount: formatInr(holding.currentValue),
  below: Text(
    formatSignedPct(holding.returnPercent),
    style: TextStyle(
      color: holding.gain < 0 ? AppColors.loss : AppColors.gain,
      fontSize: 12,
      fontWeight: FontWeight.w700,
    ),
  ),
  onTap: () => context.push('${AppRoutes.portfolioHolding}/${holding.id}'),
);

/// Horizontal row of pill filters.
class _PillRow extends StatelessWidget {
  const _PillRow({
    required this.values,
    required this.selected,
    required this.onSelected,
  });

  final List<String> values;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      children: [
        for (final value in values) ...[
          AppPillTab(
            label: value,
            selected: value == selected,
            onTap: () => onSelected(value),
          ),
          const SizedBox(width: 8),
        ],
      ],
    ),
  );
}

/// Donut with a legend of shares (and amounts), as on the portfolio page.
class _AllocationCard extends StatelessWidget {
  const _AllocationCard(
    this.items, {
    required this.title,
    this.showAmounts = false,
  });

  final List<DemoAllocation> items;
  final String title;
  final bool showAmounts;

  @override
  Widget build(BuildContext context) {
    final total = items.fold<double>(0, (sum, item) => sum + item.value);
    Color color(DemoAllocation item) =>
        _chartColors[item.colorIndex % _chartColors.length];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox.square(
              dimension: 96,
              child: Semantics(
                label:
                    '$title. ${[for (final item in items) '${item.name} ${total == 0 ? 0 : (item.value / total * 100).round()}%'].join(', ')}.',
                excludeSemantics: true,
                child: CustomPaint(
                  painter: _DonutPainter(
                    values: [for (final item in items) item.value],
                    colors: [for (final item in items) color(item)],
                    centerLabel: formatInrShort(total),
                    labelColor: AppColors.primaryText,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: 4),
                  for (final item in items)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: color(item),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              item.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (showAmounts) ...[
                            Text(
                              formatInrShort(item.value),
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(width: 8),
                          ],
                          Text(
                            total == 0
                                ? '—'
                                : '${(item.value / total * 100).round()}%',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One-line reminder that every figure here is sample data.
class _DemoDisclaimer extends StatelessWidget {
  const _DemoDisclaimer();

  @override
  Widget build(BuildContext context) => AppSourceNote(
    source: context.l10n.samplePortfolio,
    caption: context.l10n.samplePortfolioNote,
    tone: AppStatusTone.warning,
    compact: true,
  );
}

class _DemoHeaderBadge extends StatelessWidget {
  const _DemoHeaderBadge();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: AppColors.warningSurface,
      borderRadius: BorderRadius.circular(99),
    ),
    child: Text(
      'SAMPLE',
      style: TextStyle(color: AppColors.warning, fontWeight: FontWeight.w700),
    ),
  );
}

class _PortfolioLinePainter extends CustomPainter {
  const _PortfolioLinePainter(this.points);
  final List<DemoPerformancePoint> points;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;
    const pad = 12.0;
    final maxValue = points.fold<double>(
      0,
      (value, point) => math.max(value, point.value),
    );
    if (maxValue <= 0) return;
    final chartHeight = size.height - pad * 2;
    final chartWidth = size.width - pad * 2;
    final grid = Paint()
      ..color = AppColors.border
      ..strokeWidth = 1;
    for (var index = 0; index <= 3; index++) {
      final y = pad + chartHeight * index / 3;
      canvas.drawLine(Offset(pad, y), Offset(size.width - pad, y), grid);
    }
    List<Offset> linePoints(double Function(DemoPerformancePoint) select) => [
      for (var index = 0; index < points.length; index++)
        Offset(
          pad +
              (points.length <= 1
                  ? chartWidth
                  : chartWidth * index / (points.length - 1)),
          pad + chartHeight * (1 - select(points[index]) / maxValue),
        ),
    ];
    void draw(List<Offset> values, Color color) {
      final path = Path()..moveTo(values.first.dx, values.first.dy);
      for (final point in values.skip(1)) {
        path.lineTo(point.dx, point.dy);
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = color
          ..strokeWidth = 2
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }

    draw(linePoints((point) => point.invested), AppColors.navy);
    draw(linePoints((point) => point.value), AppColors.blue);
  }

  @override
  bool shouldRepaint(covariant _PortfolioLinePainter oldDelegate) =>
      oldDelegate.points != points;
}

class _DonutPainter extends CustomPainter {
  const _DonutPainter({
    required this.values,
    required this.colors,
    required this.centerLabel,
    required this.labelColor,
  });
  final List<double> values;
  final List<Color> colors;
  final String centerLabel;
  final Color labelColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    final total = values.fold<double>(0, (sum, value) => sum + value);
    if (total <= 0) return;
    final side = math.min(size.width, size.height) * .78;
    final rect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: side,
      height: side,
    );
    var start = -math.pi / 2;
    for (var index = 0; index < values.length; index++) {
      final sweep = values[index] / total * math.pi * 2;
      canvas.drawArc(
        rect,
        start,
        sweep,
        false,
        Paint()
          ..color = colors[index % colors.length]
          ..style = PaintingStyle.stroke
          ..strokeWidth = side * .19,
      );
      start += sweep;
    }
    final text = TextPainter(
      text: TextSpan(
        text: centerLabel,
        style: TextStyle(
          color: labelColor,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    text.paint(
      canvas,
      Offset(
        size.width / 2 - text.width / 2,
        size.height / 2 - text.height / 2,
      ),
    );
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) =>
      oldDelegate.values != values ||
      oldDelegate.colors != colors ||
      oldDelegate.centerLabel != centerLabel ||
      oldDelegate.labelColor != labelColor;
}

void _showSampleOnly(BuildContext context, String action) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text('$action is not available in the sample app.')),
  );
}

void _showDemoNotice(BuildContext context, String action) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        '$action is a demo interaction. No real order was submitted.',
      ),
    ),
  );
}

/// Button label with "Sample" shown before the tap, not only after it.
class _SampleLabel extends StatelessWidget {
  const _SampleLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '$label, sample only',
    excludeSemantics: true,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, maxLines: 1),
        const Text(
          'Sample',
          maxLines: 1,
          style: TextStyle(
            fontSize: 11,
            height: 1.1,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    ),
  );
}
