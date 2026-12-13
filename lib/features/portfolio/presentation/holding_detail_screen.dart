import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_async_view.dart';
import '../../../core/widgets/app_financial_widgets.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../l10n/l10n.dart';
import '../../invest/domain/invest_order.dart';
import '../../invest/presentation/invest_screen.dart';
import '../application/portfolio_refresh.dart';
import '../data/portfolio_repository.dart';
import '../domain/portfolio.dart';
import 'portfolio_widgets.dart';
import 'redeem_sheet.dart';

/// One holding: value, history, units and folio, with Redeem and Invest more.
class HoldingDetailScreen extends ConsumerStatefulWidget {
  const HoldingDetailScreen({super.key, required this.holdingId});

  final String holdingId;

  @override
  ConsumerState<HoldingDetailScreen> createState() =>
      _HoldingDetailScreenState();
}

class _HoldingDetailScreenState extends ConsumerState<HoldingDetailScreen> {
  PerformanceRange _range = PerformanceRange.oneYear;

  @override
  Widget build(BuildContext context) {
    final details = ref.watch(holdingProvider(widget.holdingId));
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.holdingDetails)),
      body: AppAdaptiveBody(
        selectedTab: AppTab.portfolio,
        bottomAction: details.value == null
            ? null
            : _actions(details.value!.holding),
        child: RefreshIndicator(
          onRefresh: () async => refreshPortfolio(ref),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: [
              AppAsyncView(
                value: details,
                onRetry: () => ref.invalidate(holdingProvider),
                builder: _details,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _details(HoldingDetails details) {
    final l10n = context.l10n;
    final holding = details.holding;
    String nav(double? value) =>
        value == null ? '—' : '₹${value.toStringAsFixed(4)}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          holding.schemeName,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        Text(
          '${holding.amcName ?? '—'} · ${holding.category ?? '—'}',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 12),
        AppSummaryStrip([
          (l10n.currentValue, formatInr(holding.value)),
          (l10n.invested, formatInr(holding.invested)),
          (l10n.returns, formatSignedPercent(holding.returnPct)),
        ]),
        const SizedBox(height: 12),
        _performance(),
        const SizedBox(height: 12),
        AppRecordCard([
          for (final (label, value) in [
            (l10n.gain, formatInr(holding.gain)),
            (l10n.units, details.units.toStringAsFixed(4)),
            (l10n.averageNav, nav(details.averageNav)),
            (
              l10n.latestNav,
              '${nav(details.latestNav)} · ${formatFullDate(details.navDate)}',
            ),
            (
              'XIRR',
              details.xirr == null
                  ? '—'
                  : '${details.xirr!.toStringAsFixed(1)}%',
            ),
            (l10n.folio, details.folio ?? '—'),
            (
              l10n.planAndOption,
              '${details.plan ?? '—'} · ${details.option ?? '—'}',
            ),
            (
              'SIP',
              holding.sipAmount == null
                  ? l10n.noActiveSip
                  : l10n.perMonth(formatInr(holding.sipAmount!)),
            ),
          ])
            AppFactRow(label, value),
        ]),
      ],
    );
  }

  Widget _performance() {
    final l10n = context.l10n;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.valueVsInvested,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            AppAsyncView(
              value: ref.watch(
                holdingPerformanceProvider((
                  holdingId: widget.holdingId,
                  range: _range,
                )),
              ),
              onRetry: () => ref.invalidate(holdingPerformanceProvider),
              builder: (points) => points.length < 2
                  ? AppMessageState(
                      icon: Icons.show_chart_rounded,
                      message: l10n.noHistoryYet,
                    )
                  : PerformanceChart(points),
            ),
            const SizedBox(height: 10),
            PillRow<PerformanceRange>(
              options: {
                for (final range in PerformanceRange.values)
                  range: range == PerformanceRange.all
                      ? l10n.filterAll
                      : range.code,
              },
              selected: _range,
              onSelected: (range) => setState(() => _range = range),
            ),
          ],
        ),
      ),
    );
  }

  Widget _actions(Holding holding) => SafeArea(
    top: false,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              key: const ValueKey('holding-redeem'),
              onPressed: () => redeemHolding(context, ref, holding),
              child: Text(context.l10n.redeem),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton(
              onPressed: () => startInvesting(
                context,
                ref,
                InvestRequest.single(
                  mode: InvestMode.lumpsum,
                  schemeId: holding.schemeId,
                  schemeName: holding.schemeName,
                  assetClass: holding.assetClass,
                  amount: 25000,
                ),
              ),
              child: Text(context.l10n.investMore),
            ),
          ),
        ],
      ),
    ),
  );
}
