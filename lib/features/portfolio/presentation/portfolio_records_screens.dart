import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_data.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_async_view.dart';
import '../../../core/widgets/app_financial_widgets.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../l10n/l10n.dart';
import '../../invest/data/invest_repository.dart';
import '../../invest/domain/invest_order.dart';
import '../application/portfolio_refresh.dart';
import '../data/portfolio_repository.dart';
import '../domain/portfolio.dart';
import 'order_details_sheet.dart';
import 'portfolio_widgets.dart';
import 'sip_details_sheet.dart';

/// Shared layout of the portfolio's record pages; pull down to refresh.
class _RecordsPage extends ConsumerWidget {
  const _RecordsPage({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: Text(title)),
    body: AppAdaptiveBody(
      selectedTab: AppTab.portfolio,
      child: RefreshIndicator(
        onRefresh: () async => refreshPortfolio(ref),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: children,
        ),
      ),
    ),
  );
}

class HoldingsScreen extends ConsumerStatefulWidget {
  const HoldingsScreen({super.key});

  @override
  ConsumerState<HoldingsScreen> createState() => _HoldingsScreenState();
}

class _HoldingsScreenState extends ConsumerState<HoldingsScreen> {
  /// The API's asset classes.
  static const _assetClasses = [
    'Equity',
    'ELSS',
    'Debt',
    'Liquid',
    'Hybrid',
    'Index',
    'Gold',
    'International',
  ];

  String? _assetClass;
  bool _sortByReturn = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final query = (
      memberId: null,
      assetClass: _assetClass,
      sortByReturn: _sortByReturn,
    );
    return _RecordsPage(
      title: l10n.myHoldings,
      children: [
        Row(
          children: [
            Expanded(
              child: PillRow<String?>(
                options: {
                  null: l10n.filterAll,
                  for (final name in _assetClasses) name: name,
                },
                selected: _assetClass,
                onSelected: (value) => setState(() => _assetClass = value),
              ),
            ),
            TextButton.icon(
              onPressed: () => setState(() => _sortByReturn = !_sortByReturn),
              icon: const Icon(Icons.sort_rounded, size: 18),
              label: Text(_sortByReturn ? l10n.returns : l10n.value),
            ),
          ],
        ),
        const SizedBox(height: 8),
        AppAsyncView(
          value: ref.watch(holdingsProvider(query)),
          onRetry: () => ref.invalidate(holdingsProvider),
          builder: (holdings) => holdings.items.isEmpty
              ? AppMessageState(
                  message: _assetClass == null
                      ? l10n.noHoldings
                      : l10n.nothingForFilter,
                )
              : Column(
                  children: [
                    AppSummaryStrip([
                      (
                        l10n.currentValue,
                        formatInr(holdings.totals.currentValue),
                      ),
                      (l10n.invested, formatInr(holdings.totals.invested)),
                      (l10n.gain, formatInr(holdings.totals.gain)),
                    ]),
                    const SizedBox(height: 12),
                    AppRecordCard([
                      for (final holding in holdings.items) HoldingRow(holding),
                    ]),
                  ],
                ),
        ),
      ],
    );
  }
}

class SipsScreen extends ConsumerStatefulWidget {
  const SipsScreen({super.key});

  @override
  ConsumerState<SipsScreen> createState() => _SipsScreenState();
}

class _SipsScreenState extends ConsumerState<SipsScreen> {
  SipStatus? _status;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _RecordsPage(
      title: l10n.mySips,
      children: [
        PillRow<SipStatus?>(
          options: {
            null: l10n.filterAll,
            SipStatus.active: l10n.sipStatusActive,
            SipStatus.paused: l10n.sipStatusPaused,
            SipStatus.stopped: l10n.sipStatusStopped,
          },
          selected: _status,
          onSelected: (value) => setState(() => _status = value),
        ),
        const SizedBox(height: 8),
        AppAsyncView(
          value: ref.watch(sipsProvider(_status)),
          onRetry: () => ref.invalidate(sipsProvider),
          builder: (sips) => sips.items.isEmpty
              ? AppMessageState(
                  message: _status == null
                      ? l10n.noSips
                      : l10n.nothingForFilter,
                )
              : Column(
                  children: [
                    AppSummaryStrip([
                      (l10n.monthlyTotal, formatInr(sips.monthlyTotal)),
                      (l10n.runningSips, '${sips.runningCount}'),
                    ]),
                    const SizedBox(height: 12),
                    AppRecordCard([
                      for (final sip in sips.items)
                        AppRecordRow(
                          key: ValueKey('sip-${sip.id}'),
                          title: sip.schemeName,
                          subtitle: _subtitle(l10n, sip),
                          amount: l10n.perMonth(formatInr(sip.amount)),
                          badge: sipStatusBadge(l10n, sip.status),
                          onTap: () => showSipDetails(context, sip.id),
                        ),
                    ]),
                  ],
                ),
        ),
      ],
    );
  }

  String _subtitle(AppLocalizations l10n, Sip sip) => switch (sip.status) {
    SipStatus.active => l10n.sipNext(formatFullDate(sip.nextInstalment)),
    SipStatus.paused => l10n.sipPausedUntil(formatFullDate(sip.pausedUntil)),
    SipStatus.stopped => l10n.instalmentsPaid(sip.paidInstalments),
  };
}

class OrdersScreen extends ConsumerStatefulWidget {
  const OrdersScreen({super.key});

  @override
  ConsumerState<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends ConsumerState<OrdersScreen> {
  OrderStatus? _status;
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _RecordsPage(
      title: l10n.orderHistory,
      children: [
        PillRow<OrderStatus?>(
          options: {
            null: l10n.filterAll,
            OrderStatus.pending: l10n.statusPending,
            OrderStatus.processing: l10n.statusProcessing,
            OrderStatus.successful: l10n.statusSuccessful,
            OrderStatus.failed: l10n.statusFailed,
          },
          selected: _status,
          onSelected: (value) => setState(() {
            _status = value;
            _page = 0;
          }),
        ),
        const SizedBox(height: 8),
        AppAsyncView(
          value: ref.watch(ordersProvider((status: _status, page: _page))),
          onRetry: () => ref.invalidate(ordersProvider),
          builder: (orders) => orders.items.isEmpty
              ? AppMessageState(
                  message: _status == null
                      ? l10n.noOrders
                      : l10n.nothingForFilter,
                )
              : Column(
                  children: [
                    AppRecordCard([
                      for (final order in orders.items)
                        AppRecordRow(
                          key: ValueKey('order-${order.reference}'),
                          title: order.title,
                          subtitle:
                              '${orderTypeLabel(l10n, order.type)} · '
                              '${formatFullDate(order.createdAt)}',
                          amount: order.amountLabel,
                          badge: orderStatusBadge(l10n, order.status),
                          onTap: () =>
                              showOrderDetails(context, order.reference),
                        ),
                    ]),
                    _PageControls(
                      orders,
                      onPage: (page) => setState(() => _page = page),
                    ),
                  ],
                ),
        ),
      ],
    );
  }
}

class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key});

  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  TransactionType? _type;
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final types = {
      TransactionType.purchase: l10n.purchase,
      TransactionType.sip: 'SIP',
      TransactionType.redemption: l10n.redemption,
      TransactionType.switchIn: l10n.switchIn,
      TransactionType.switchOut: l10n.switchOut,
    };
    return _RecordsPage(
      title: l10n.transactionHistory,
      children: [
        PillRow<TransactionType?>(
          options: {null: l10n.filterAll, ...types},
          selected: _type,
          onSelected: (value) => setState(() {
            _type = value;
            _page = 0;
          }),
        ),
        const SizedBox(height: 8),
        AppAsyncView(
          value: ref.watch(transactionsProvider((type: _type, page: _page))),
          onRetry: () => ref.invalidate(transactionsProvider),
          builder: (transactions) => transactions.items.isEmpty
              ? AppMessageState(
                  message: _type == null
                      ? l10n.noTransactions
                      : l10n.nothingForFilter,
                )
              : Column(
                  children: [
                    AppRecordCard([
                      for (final transaction in transactions.items)
                        AppRecordRow(
                          title: transaction.schemeName,
                          subtitle:
                              '${types[transaction.type]} · '
                              '${formatFullDate(transaction.date)} · '
                              '${l10n.unitsCount(transaction.units?.toStringAsFixed(3) ?? '—')}',
                          amount: transaction.amount == null
                              ? '—'
                              : formatInr(transaction.amount!),
                        ),
                    ]),
                    _PageControls(
                      transactions,
                      onPage: (page) => setState(() => _page = page),
                    ),
                  ],
                ),
        ),
      ],
    );
  }
}

class AllocationScreen extends ConsumerStatefulWidget {
  const AllocationScreen({super.key});

  @override
  ConsumerState<AllocationScreen> createState() => _AllocationScreenState();
}

class _AllocationScreenState extends ConsumerState<AllocationScreen> {
  AllocationBy _by = AllocationBy.assetClass;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final labels = {
      AllocationBy.assetClass: l10n.assetClass,
      AllocationBy.category: l10n.category,
      AllocationBy.amc: l10n.fundHouse,
      AllocationBy.scheme: l10n.fund,
    };
    return _RecordsPage(
      title: l10n.allocation,
      children: [
        PillRow<AllocationBy>(
          options: labels,
          selected: _by,
          onSelected: (value) => setState(() => _by = value),
        ),
        const SizedBox(height: 8),
        AppAsyncView(
          value: ref.watch(allocationProvider((by: _by, memberId: null))),
          onRetry: () => ref.invalidate(allocationProvider),
          builder: (allocation) => allocation.items.isEmpty
              ? AppMessageState(message: l10n.noHoldings)
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AllocationCard(
                      allocation.items,
                      title: labels[_by]!,
                      showAmounts: true,
                    ),
                    if (_by == AllocationBy.assetClass &&
                        allocation.targetPct != null) ...[
                      const SizedBox(height: 16),
                      AppSectionHeading(title: l10n.targetMix),
                      AppRecordCard([
                        for (final MapEntry(key: name, value: pct)
                            in allocation.targetPct!.entries)
                          AppFactRow(name, '${pct.round()}%'),
                      ]),
                    ],
                  ],
                ),
        ),
      ],
    );
  }
}

/// Previous and next buttons, shown when there is more than one page.
class _PageControls extends StatelessWidget {
  const _PageControls(this.list, {required this.onPage});

  final PagedList<Object?> list;
  final ValueChanged<int> onPage;

  @override
  Widget build(BuildContext context) => list.totalPages <= 1
      ? const SizedBox.shrink()
      : Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            IconButton(
              tooltip: context.l10n.previousPage,
              onPressed: list.page == 0 ? null : () => onPage(list.page - 1),
              icon: const Icon(Icons.arrow_back),
            ),
            Text('${list.page + 1} / ${list.totalPages}'),
            IconButton(
              tooltip: context.l10n.nextPage,
              onPressed: list.hasNext ? () => onPage(list.page + 1) : null,
              icon: const Icon(Icons.arrow_forward),
            ),
          ],
        );
}
