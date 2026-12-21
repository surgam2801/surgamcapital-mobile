import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/external_links.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_async_view.dart';
import '../../../core/widgets/app_financial_widgets.dart';
import '../../../l10n/l10n.dart';
import '../../invest/data/invest_repository.dart';
import '../../invest/domain/invest_order.dart';
import '../application/portfolio_refresh.dart';
import 'portfolio_widgets.dart';

/// Status, funds and payment of one order, with a way to finish paying.
Future<void> showOrderDetails(BuildContext context, String reference) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(sheetContext).height * .8,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: _OrderDetails(reference),
          ),
        ),
      ),
    );

class _OrderDetails extends ConsumerStatefulWidget {
  const _OrderDetails(this.reference);

  final String reference;

  @override
  ConsumerState<_OrderDetails> createState() => _OrderDetailsState();
}

class _OrderDetailsState extends ConsumerState<_OrderDetails> {
  bool _linkFailed = false;

  Future<void> _pay(String url) async {
    final opened = await ref.read(linkOpenerProvider)(url);
    if (mounted) setState(() => _linkFailed = !opened);
  }

  @override
  Widget build(BuildContext context) => AppAsyncView(
    value: ref.watch(orderProvider(widget.reference)),
    onRetry: () => ref.invalidate(orderProvider),
    builder: _details,
  );

  Widget _details(PlacedOrder order) {
    final l10n = context.l10n;
    final payment = order.payment;
    final open =
        order.status == OrderStatus.pending ||
        order.status == OrderStatus.processing;
    // Money was taken but some funds were not bought: that part goes back.
    final refund =
        payment?.status == PaymentStatus.success &&
            order.type != OrderType.redemption
        ? order.lines
              .where((l) => l.reason != null && l.allottedUnits == null)
              .fold<double>(0, (sum, l) => sum + (l.amount ?? 0))
        : 0.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                order.reference,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            orderStatusBadge(l10n, order.status),
          ],
        ),
        const SizedBox(height: 8),
        for (final (label, value) in [
          (l10n.orderType, orderTypeLabel(l10n, order.type)),
          (l10n.amount, order.amountLabel),
          (l10n.orderedOn, formatFullDate(order.createdAt)),
          if (order.goalName != null) (l10n.goal, order.goalName!),
          if (order.type == OrderType.sip)
            (l10n.firstDebit, formatFullDate(order.firstDebit)),
          if (order.type == OrderType.redemption)
            (l10n.expectedPayout, formatFullDate(order.expectedPayoutDate)),
          if (payment != null)
            (
              l10n.payment,
              switch (payment.status) {
                PaymentStatus.pending => l10n.statusPending,
                PaymentStatus.success => l10n.paymentReceived,
                PaymentStatus.failed => l10n.statusFailed,
              },
            ),
        ])
          AppFactRow(label, value),
        if (payment?.failureReason != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Text(
              payment!.failureReason!,
              style: TextStyle(color: AppColors.error),
            ),
          ),
        if (refund > 0)
          Padding(
            key: const ValueKey('order-refund-note'),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Text(l10n.refundPending(formatInr(refund))),
          ),
        const Divider(),
        for (final line in order.lines) _line(line),
        if (order.awaitingPayment) ...[
          const SizedBox(height: 12),
          if (payment?.url != null)
            ElevatedButton(
              key: const ValueKey('order-pay'),
              onPressed: () => _pay(payment!.url!),
              child: Text(l10n.payNow),
            )
          else
            Text(l10n.approvePayment),
          if (_linkFailed) ...[
            const SizedBox(height: 8),
            Text(l10n.linkNotOpened, style: TextStyle(color: AppColors.error)),
          ],
        ],
        if (open)
          TextButton.icon(
            onPressed: () => refreshPortfolio(ref),
            icon: const Icon(Icons.refresh_rounded),
            label: Text(l10n.refreshStatus),
          ),
      ],
    );
  }

  Widget _line(OrderLine line) {
    final l10n = context.l10n;
    final ordered = line.amount != null
        ? formatInr(line.amount!)
        : line.units != null
        ? l10n.unitsCount(line.units!.toStringAsFixed(3))
        : '—';
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(line.schemeName, style: Theme.of(context).textTheme.titleSmall),
          Text(
            line.allottedUnits == null
                ? ordered
                : '$ordered · '
                      '${l10n.unitsCount(line.allottedUnits!.toStringAsFixed(3))}'
                      ' · NAV ₹${line.allottedNav?.toStringAsFixed(4) ?? '—'}'
                      ' · ${formatFullDate(line.allottedOn)}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          if (line.reason != null)
            Text(line.reason!, style: TextStyle(color: AppColors.error)),
          if (line.authUrl != null)
            TextButton(
              key: const ValueKey('order-confirm-fund-house'),
              onPressed: () async {
                final opened = await ref.read(linkOpenerProvider)(
                  line.authUrl!,
                );
                if (!opened && mounted) {
                  showMessage(context, l10n.linkNotOpened);
                }
              },
              child: Text(l10n.confirmWithFundHouse),
            ),
        ],
      ),
    );
  }
}
