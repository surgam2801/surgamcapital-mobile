import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../l10n/l10n.dart';
import '../../invest/domain/invest_order.dart';
import '../../invest/presentation/order_confirmation.dart';
import '../domain/portfolio.dart';

/// Asks how much of [holding] to redeem and confirms it with an OTP.
Future<void> redeemHolding(
  BuildContext context,
  WidgetRef ref,
  Holding holding,
) async {
  final order = await showModalBottomSheet<PlacedOrder>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _RedeemSheet(holding),
  );
  if (order != null && context.mounted) await finishOrder(context, ref, order);
}

class _RedeemSheet extends ConsumerStatefulWidget {
  const _RedeemSheet(this.holding);

  final Holding holding;

  @override
  ConsumerState<_RedeemSheet> createState() => _RedeemSheetState();
}

class _RedeemSheetState extends ConsumerState<_RedeemSheet> {
  final _amount = TextEditingController();

  /// Kept while the sheet is open, so retrying cannot redeem twice.
  final _keys = OrderKeys();
  bool _all = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    final amount = double.tryParse(_amount.text) ?? 0;
    if (!_all && (amount <= 0 || amount > widget.holding.value)) {
      setState(
        () => _error = context.l10n.redeemAmountError(
          formatInr(widget.holding.value),
        ),
      );
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final draft = _all
        ? RedemptionDraft.all(holdingId: widget.holding.id)
        : RedemptionDraft.amount(holdingId: widget.holding.id, amount: amount);
    final order = await confirmOrder(
      context,
      ref,
      draft: draft,
      idempotencyKey: _keys.of(draft),
    );
    if (!mounted) return;
    if (order != null) {
      Navigator.pop(context, order);
    } else {
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.redeem, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(
              '${widget.holding.schemeName} · '
              '${formatInr(widget.holding.value)}',
            ),
            const SizedBox(height: 12),
            TextField(
              key: const ValueKey('redeem-amount'),
              controller: _amount,
              enabled: !_all && !_busy,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                labelText: l10n.amount,
                prefixText: '₹ ',
                errorText: _error,
              ),
            ),
            SwitchListTile(
              key: const ValueKey('redeem-all'),
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.redeemAll),
              value: _all,
              onChanged: _busy
                  ? null
                  : (value) => setState(() {
                      _all = value;
                      _error = null;
                    }),
            ),
            Text(l10n.redeemNote, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 12),
            PrimaryButton(
              key: const ValueKey('redeem-continue'),
              label: l10n.confirmWithOtp,
              loading: _busy,
              onPressed: _continue,
            ),
          ],
        ),
      ),
    );
  }
}
