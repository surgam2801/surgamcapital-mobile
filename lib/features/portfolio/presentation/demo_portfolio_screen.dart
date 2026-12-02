import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_financial_widgets.dart';
import '../../../core/widgets/app_shell.dart';
import '../../goals/presentation/your_goals_section.dart';
import '../../invest/data/invest_repository.dart';
import '../../invest/domain/invest_order.dart';
import '../../invest/presentation/invest_screen.dart';
import '../data/demo_portfolio_repository.dart';
import '../domain/demo_portfolio.dart';
import '../../../core/utils/formatters.dart';

const _repository = DemoPortfolioRepository();
const _chartColors = [
  AppColors.blue,
  AppColors.navy,
  Color(0xFF5EB49B),
  Color(0xFF8A6FAF),
  Color(0xFFE0A448),
  Color(0xFF5B91B8),
];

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
        title: const Text('Portfolio'),
        actions: const [
          AppAuthActions(),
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
                'Good morning',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              Text('Priya Nair', style: Theme.of(context).textTheme.titleLarge),
            ],
          ),
        ),
        OutlinedButton(
          style: _compactButton,
          onPressed: () => _showSampleOnly(context, 'Tax reports'),
          child: const Text('Tax'),
        ),
        const SizedBox(width: 8),
        FilledButton(
          key: const ValueKey('portfolio-redeem'),
          style: _compactButton,
          onPressed: () => _redeem(holdings),
          child: const Text('Redeem'),
        ),
      ],
    ),
  );

  static const _compactButton = ButtonStyle(
    minimumSize: WidgetStatePropertyAll(Size(0, 40)),
    padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 16)),
  );

  Widget _memberChips() => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      children: [
        for (final member in [null, ...DemoPortfolioRepository.members]) ...[
          AppPillTab(
            key: ValueKey('portfolio-member-${member ?? 'all'}'),
            label: member ?? 'All goals',
            selected: _member == member,
            onTap: () => setState(() => _member = member),
          ),
          const SizedBox(width: 8),
        ],
      ],
    ),
  );

  Widget _assetMix(List<DemoAllocation> allocation) {
    final total = allocation.fold<double>(0, (sum, item) => sum + item.value);
    Color color(DemoAllocation item) =>
        _chartColors[item.colorIndex % _chartColors.length];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            SizedBox.square(
              dimension: 96,
              child: CustomPaint(
                painter: _DonutPainter(
                  values: [for (final item in allocation) item.value],
                  colors: [for (final item in allocation) color(item)],
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Asset mix (sample)',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 4),
                  for (final item in allocation)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        children: [
                          Container(width: 10, height: 10, color: color(item)),
                          const SizedBox(width: 8),
                          Expanded(child: Text(item.name)),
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
                    const TextSpan(
                      text: 'Rebalance suggested. ',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    TextSpan(
                      text: 'Equity is $gap% above your $equityTarget% target.',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(
              style: _compactButton,
              onPressed: () => context.push(AppRoutes.portfolioAllocation),
              child: const Text('Review'),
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
          const AppSectionHeading(title: 'Holdings'),
          Card(
            child: Column(
              children: [
                for (final order in orders.reversed)
                  ListTile(
                    dense: true,
                    title: Text(order.goalName ?? order.lines.first.schemeName),
                    subtitle: Text(
                      order.mode == InvestMode.sip
                          ? 'New SIP ${formatInr(order.amount)}/mo · '
                                'first debit ${formatDayMonth(order.firstDebit)}'
                          : 'Lump sum ${formatInr(order.amount)}',
                    ),
                    trailing: const AppStatusBadge(
                      label: 'Processing',
                      tone: AppStatusTone.info,
                    ),
                  ),
                for (final holding in holdings)
                  ListTile(
                    dense: true,
                    onTap: () => context.push(
                      '${AppRoutes.portfolioHolding}/${holding.id}',
                    ),
                    title: Text(
                      holding.schemeName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    subtitle: Text(switch (_repository.activeSipFor(
                      holding.schemeName,
                    )) {
                      final sip? =>
                        'SIP ${formatInr(sip.monthlyAmount)} · '
                            '${sip.status.toLowerCase()}',
                      null => 'No active SIP',
                    }),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          formatInr(holding.currentValue),
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        Text(
                          '${holding.gain >= 0 ? '+' : ''}'
                          '${holding.returnPercent.toStringAsFixed(1)}%',
                          style: TextStyle(
                            color: holding.gain >= 0
                                ? AppColors.success
                                : AppColors.error,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      );
    },
  );

  Widget _recordLinks() => Wrap(
    spacing: 4,
    children: [
      for (final (label, route) in const [
        ('SIPs', AppRoutes.portfolioSips),
        ('Orders', AppRoutes.portfolioOrders),
        ('Transactions', AppRoutes.portfolioTransactions),
        ('Allocation', AppRoutes.portfolioAllocation),
      ])
        TextButton(onPressed: () => context.push(route), child: Text(label)),
    ],
  );

  Future<void> _redeem(List<DemoHolding> holdings) async {
    final holding = await showModalBottomSheet<DemoHolding>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                'Redeem from',
                style: Theme.of(sheetContext).textTheme.titleMedium,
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
      gradient: const LinearGradient(
        colors: [Color(0xFF08796F), Color(0xFF066B63)],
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
                    'Current value · SAMPLE DATA',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: const Color(0xFFDCEDEA),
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
            Expanded(
              child: _summaryMetric('Invested', formatInr(summary.invested)),
            ),
            const SizedBox(width: 8),
            Expanded(child: _summaryMetric('Gain', formatInr(summary.gain))),
            const SizedBox(width: 8),
            Expanded(
              child: _summaryMetric(
                'Monthly SIP',
                formatInr(monthlySipCommitment),
              ),
            ),
          ],
        ),
        SizedBox(height: _isMobile ? 8 : 10),
        Text(
          'Updated ${summary.lastUpdated.day.toString().padLeft(2, '0')} '
          '${_month(summary.lastUpdated.month)} ${summary.lastUpdated.year}. '
          '*XIRR is an illustrative demo assumption, not computed performance.',
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: const Color(0xFFDCE5EF)),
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
          ).textTheme.labelSmall?.copyWith(color: const Color(0xFFDCEDEA)),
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

  Widget _returnToggle(DemoPortfolioSummary summary) {
    final label = _showXirr ? 'XIRR' : 'ABSOLUTE';
    final value = _showXirr
        ? summary.xirr.toStringAsFixed(1)
        : summary.absoluteReturn.toStringAsFixed(2);
    return Tooltip(
      message: 'Tap to switch to ${_showXirr ? 'absolute return' : 'XIRR'}',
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
                  '$label $value%',
                  semanticsLabel:
                      '${_showXirr ? 'XIRR' : 'Absolute return'} $value percent. '
                      'Tap to switch return type.',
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

  Widget _advisorCard() => Container(
    padding: EdgeInsets.all(_isMobile ? 14 : 16),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: AppColors.border),
    ),
    child: Row(
      children: [
        const CircleAvatar(
          radius: 24,
          backgroundColor: AppColors.surfaceRaised,
          foregroundColor: AppColors.blue,
          child: Text('RK', style: TextStyle(fontWeight: FontWeight.w800)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Your advisor: Rahul Kumar',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 2),
              Text(
                'Next review: 12 Dec',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        IconButton.filled(
          key: const ValueKey('advisor-call'),
          tooltip: 'Call your advisor',
          style: IconButton.styleFrom(
            backgroundColor: AppColors.blue,
            foregroundColor: Colors.white,
            shape: const CircleBorder(),
          ),
          onPressed: () => _showSampleOnly(context, 'Calling your advisor'),
          icon: const Icon(Icons.call_outlined),
        ),
        const SizedBox(width: 8),
        IconButton.outlined(
          key: const ValueKey('advisor-message'),
          tooltip: 'Message your advisor',
          style: IconButton.styleFrom(
            foregroundColor: AppColors.blue,
            side: const BorderSide(color: AppColors.blue),
            shape: const CircleBorder(),
          ),
          onPressed: () => _showSampleOnly(context, 'Messaging your advisor'),
          icon: const Icon(Icons.chat_bubble_outline_rounded),
        ),
      ],
    ),
  );
}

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
  String _allocationBy = 'Asset class';
  String _statusFilter = 'All';

  @override
  Widget build(BuildContext context) {
    final holding = _repository.holding(widget.schemeId ?? '');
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
        child: SingleChildScrollView(
          padding: EdgeInsets.all(
            AppTheme.isMobileWidth(MediaQuery.sizeOf(context).width) ? 16 : 20,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 900),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppPageHeader(
                    eyebrow: 'Sample portfolio',
                    title: widget.title,
                    subtitle:
                        'Fictional records only. No real investor data or orders.',
                  ),
                  if (widget.title == 'Holding details')
                    _holdingDetails(context, holding)
                  else if (widget.title == 'My SIPs')
                    _sipList(context)
                  else if (widget.title == 'Transaction history')
                    _transactionList()
                  else if (widget.title == 'Order history')
                    _orderList()
                  else
                    _allocationDetails(),
                  const SizedBox(height: 20),
                  const _DemoDisclaimer(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _holdingDetails(BuildContext context, DemoHolding? holding) {
    if (holding == null) {
      return const _DemoPanel(child: Text('This demo holding is unavailable.'));
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _DemoPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                holding.schemeName,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 6),
              Text('${holding.amcName} · ${holding.category}'),
              const SizedBox(height: 16),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _smallMetric(
                    'Current value',
                    formatInr(holding.currentValue),
                  ),
                  _smallMetric('Invested', formatInr(holding.invested)),
                  _smallMetric('Gain', formatInr(holding.gain)),
                  _smallMetric(
                    'Return',
                    '${holding.returnPercent.toStringAsFixed(2)}%',
                  ),
                  _smallMetric('Units', holding.units.toStringAsFixed(3)),
                  _smallMetric(
                    'Avg NAV',
                    formatInr(holding.averagePurchaseNav),
                  ),
                  _smallMetric('Latest NAV', formatInr(holding.latestNav)),
                  _smallMetric('XIRR*', '${holding.xirr.toStringAsFixed(1)}%'),
                  _smallMetric('Folio', holding.folio),
                  _smallMetric(
                    'Plan / option',
                    '${holding.plan} · ${holding.option}',
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text('Sample NAV date: ${holding.navDate}'),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _DemoPanel(
          title: 'Investment history',
          child: Column(
            children: [
              _TransactionRow(
                title: 'Initial investment (demo)',
                subtitle: '2022-04-15 · Confirmed sample record',
                amount: 'Illustrative cash flow',
              ),
              SizedBox(
                height: 190,
                width: double.infinity,
                child: CustomPaint(
                  painter: _PortfolioLinePainter([
                    for (var index = 0; index <= 12; index++)
                      DemoPerformancePoint(
                        date: DateTime(2025, index + 1, 1),
                        invested: holding.invested * (.2 + .8 * index / 12),
                        value: holding.currentValue * (.18 + .82 * index / 12),
                      ),
                  ]),
                ),
              ),
              _TransactionRow(
                title: 'Recurring investment (demo)',
                subtitle: 'Monthly installments · Sample history',
                amount: 'Illustrative cash flow',
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            Consumer(
              builder: (context, ref, _) => FilledButton.icon(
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
                icon: const Icon(Icons.add_rounded),
                label: const Text('Invest more'),
              ),
            ),
            OutlinedButton.icon(
              onPressed: () => _showDemoNotice(context, 'Redeem'),
              icon: const Icon(Icons.south_west_rounded),
              label: const Text('Redeem · demo'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          '*Holding XIRR values are illustrative placeholders, not actual cash-flow calculations.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }

  Widget _sipList(BuildContext context) {
    final sips = _repository.sips.where(
      (sip) => _statusFilter == 'All' || sip.status == _statusFilter,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _DemoPanel(
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _smallMetric(
                'Monthly total',
                formatInr(_repository.monthlySipCommitment),
              ),
              _smallMetric(
                'Scheduled SIPs',
                '${_repository.scheduledSipCount}',
              ),
              _smallMetric('All SIP records', '${_repository.sips.length}'),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          children: [
            for (final status in const [
              'All',
              'Active',
              'Upcoming',
              'Paused',
              'Completed',
            ])
              ChoiceChip(
                label: Text(status),
                selected: _statusFilter == status,
                onSelected: (_) => setState(() => _statusFilter = status),
              ),
          ],
        ),
        const SizedBox(height: 8),
        for (final sip in sips)
          _DemoPanel(
            child: InkWell(
              onTap: () => _showSipDetails(context, sip),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            sip.schemeName,
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                        ),
                        _StatusChip(sip.status),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${formatInr(sip.monthlyAmount)} monthly · ${sip.sipDay}th of month',
                    ),
                    Text(
                      'Started ${sip.startDate} · Next: ${sip.nextInstallment}',
                    ),
                    Text(
                      '${sip.successfulInstallments}/${sip.installments} installments · ${sip.mandateStatus}',
                    ),
                    TextButton(
                      onPressed: () => _showDemoNotice(context, 'Manage SIP'),
                      child: const Text('Manage · demo only'),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _transactionList() => _DemoPanel(
    title: 'Confirmed transaction examples',
    child: Column(
      children: [
        for (final transaction in _repository.transactions)
          _TransactionRow(
            title: '${transaction.type} · ${transaction.schemeName}',
            subtitle:
                '${transaction.date} · ${transaction.units.toStringAsFixed(2)} units · ${transaction.status}',
            amount: formatInr(transaction.amount),
          ),
      ],
    ),
  );

  Widget _orderList() => _DemoPanel(
    title: 'Order examples · kept separate from holdings',
    child: Column(
      children: [
        for (final order in _repository.orders)
          _TransactionRow(
            title: '${order.type} · ${order.schemeName}',
            subtitle: '${order.date} · ${order.status}',
            amount: formatInr(order.amount),
          ),
      ],
    ),
  );

  Widget _allocationDetails() {
    final group = switch (_allocationBy) {
      'Category' => 'Category',
      'AMC' => 'AMC',
      'Scheme' => 'Scheme',
      _ => 'Asset class',
    };
    final items = _repository.allocation(group);
    return Column(
      children: [
        _DemoPanel(
          child: Wrap(
            spacing: 8,
            children: [
              for (final mode in const [
                'Asset class',
                'Category',
                'AMC',
                'Scheme',
              ])
                ChoiceChip(
                  label: Text(mode),
                  selected: _allocationBy == mode,
                  onSelected: (_) => setState(() => _allocationBy = mode),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _DemoPanel(
          title: 'Allocation by $group',
          child: Column(
            children: [
              SizedBox(
                height: 230,
                child: CustomPaint(
                  painter: _DonutPainter(
                    values: [for (final item in items) item.value],
                    colors: [
                      for (final item in items)
                        _chartColors[item.colorIndex % _chartColors.length],
                    ],
                  ),
                  child: const SizedBox.expand(),
                ),
              ),
              for (final item in items)
                _AllocationRow(
                  item: item,
                  total: _repository.summary.currentValue,
                ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _showSipDetails(
    BuildContext context,
    DemoSip sip,
  ) => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(sip.schemeName, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            Text(
              '${formatInr(sip.monthlyAmount)} every month on the ${sip.sipDay}th',
            ),
            Text('Start date: ${sip.startDate}'),
            Text('Next installment: ${sip.nextInstallment}'),
            Text('Status: ${sip.status}'),
            Text('Mandate: ${sip.mandateStatus}'),
            const SizedBox(height: 12),
            const _DemoDisclaimer(),
          ],
        ),
      ),
    ),
  );

  Widget _smallMetric(String label, String value) => SizedBox(
    width: 145,
    child: AppMetricTile(label: label, value: value),
  );
}

class _DemoPanel extends StatelessWidget {
  const _DemoPanel({required this.child, this.title});

  final Widget child;
  final String? title;

  @override
  Widget build(BuildContext context) {
    final isMobile = AppTheme.isMobileWidth(MediaQuery.sizeOf(context).width);
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: EdgeInsets.all(isMobile ? 14 : 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null) ...[
            Text(title!, style: Theme.of(context).textTheme.titleMedium),
            SizedBox(height: isMobile ? 10 : 12),
          ],
          child,
        ],
      ),
    );
  }
}

class _DemoHeaderBadge extends StatelessWidget {
  const _DemoHeaderBadge();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: const Color(0xFFFFF1D6),
      borderRadius: BorderRadius.circular(99),
    ),
    child: const Text(
      'SAMPLE',
      style: TextStyle(color: Color(0xFF805400), fontWeight: FontWeight.w800),
    ),
  );
}

class _DemoDisclaimer extends StatelessWidget {
  const _DemoDisclaimer();

  @override
  Widget build(BuildContext context) {
    final isMobile = AppTheme.isMobileWidth(MediaQuery.sizeOf(context).width);
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? 12 : 14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8E8),
        border: Border.all(color: const Color(0xFFF0D89C)),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        'Sample portfolio only. All scheme names, folios, units, transactions, NAVs and returns shown here are fictional examples. Values are not connected to investor records or live market data. Sample actions never submit real investment orders.',
        style: Theme.of(
          context,
        ).textTheme.bodySmall?.copyWith(height: isMobile ? 1.35 : 1.4),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip(this.status);
  final String status;

  @override
  Widget build(BuildContext context) => AppStatusBadge(
    label: status,
    tone: status == 'Active' || status == 'Upcoming'
        ? AppStatusTone.success
        : AppStatusTone.neutral,
  );
}

class _TransactionRow extends StatelessWidget {
  const _TransactionRow({
    required this.title,
    required this.subtitle,
    required this.amount,
  });

  final String title;
  final String subtitle;
  final String amount;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    title: Text(title, maxLines: 2, overflow: TextOverflow.ellipsis),
    subtitle: Text(subtitle),
    trailing: Text(amount, style: const TextStyle(fontWeight: FontWeight.w700)),
  );
}

class _AllocationRow extends StatelessWidget {
  const _AllocationRow({required this.item, required this.total});

  final DemoAllocation item;
  final double total;

  @override
  Widget build(BuildContext context) {
    final percent = total == 0 ? 0 : item.value / total * 100;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: _chartColors[item.colorIndex % _chartColors.length],
              shape: BoxShape.circle,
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
          Text(formatInr(item.value)),
          const SizedBox(width: 10),
          SizedBox(
            width: 52,
            child: Text(
              '${percent.toStringAsFixed(1)}%',
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }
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
          ..strokeWidth = 3
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round,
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
  const _DonutPainter({required this.values, required this.colors});
  final List<double> values;
  final List<Color> colors;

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
      text: const TextSpan(
        text: 'DEMO',
        style: TextStyle(
          color: AppColors.navy,
          fontSize: 15,
          fontWeight: FontWeight.w800,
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
      oldDelegate.values != values || oldDelegate.colors != colors;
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

String _month(int number) => const [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
][number - 1];
