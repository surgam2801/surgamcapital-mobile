import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/external_links.dart';
import '../../../core/utils/uuid.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_async_view.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../l10n/l10n.dart';
import '../../authentication/data/authentication_repository.dart';
import '../../portfolio/application/portfolio_refresh.dart';
import '../data/invest_repository.dart';
import '../domain/invest_order.dart';

/// One Idempotency-Key per order. Retrying an order sends the same key, so a
/// lost reply never invests twice; a changed order gets its own key.
class OrderKeys {
  final _keys = <String, String>{};

  String of(OrderDraft draft) =>
      _keys.putIfAbsent(jsonEncode(draft.toJson()), newUuid);
}

/// Sends the OTP for [draft], asks for it and places the order. Returns null
/// when the order was not confirmed. The sheet shows the API's errors and
/// stays open, so the investor can correct the OTP or try again.
Future<PlacedOrder?> confirmOrder(
  BuildContext context,
  WidgetRef ref, {
  required OrderDraft draft,
  required String idempotencyKey,
}) async {
  final AuthChallenge challenge;
  try {
    challenge = await ref.read(investRepositoryProvider).sendOtp(draft);
  } catch (error) {
    if (context.mounted) {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          content: Text(errorMessage(dialogContext, error)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(dialogContext.l10n.ok),
            ),
          ],
        ),
      );
    }
    return null;
  }
  if (!context.mounted) return null;
  return showModalBottomSheet<PlacedOrder>(
    context: context,
    isScrollControlled: true,
    // Dragging would close the sheet while the order is being placed.
    enableDrag: false,
    builder: (_) => _OtpSheet(
      draft: draft,
      challenge: challenge,
      idempotencyKey: idempotencyKey,
    ),
  );
}

/// Shows how [order] went. Opens the payment page when the payment still has
/// to be completed.
Future<void> finishOrder(
  BuildContext context,
  WidgetRef ref,
  PlacedOrder order,
) async {
  final l10n = context.l10n;
  final messenger = ScaffoldMessenger.of(context);
  final openLink = ref.read(linkOpenerProvider);
  final payment = order.payment;
  final failed =
      order.status == OrderStatus.failed ||
      payment?.status == PaymentStatus.failed;
  refreshPortfolio(ref);
  context.go(AppRoutes.portfolio);
  if (failed || order.awaitingPayment || order.type == OrderType.redemption) {
    context.push(AppRoutes.portfolioOrders);
  }
  var message = switch (order.type) {
    _ when failed => payment?.failureReason ?? l10n.orderFailed,
    _ when order.awaitingPayment => l10n.completePayment(order.reference),
    OrderType.sip => l10n.sipConfirmed(order.reference),
    _ => l10n.orderPlaced(order.reference),
  };
  if (order.awaitingPayment && payment?.url != null) {
    if (!await openLink(payment!.url!)) message = l10n.linkNotOpened;
  }
  messenger.showSnackBar(SnackBar(content: Text(message)));
}

class _OtpSheet extends ConsumerStatefulWidget {
  const _OtpSheet({
    required this.draft,
    required this.challenge,
    required this.idempotencyKey,
  });

  final OrderDraft draft;
  final AuthChallenge challenge;
  final String idempotencyKey;

  @override
  ConsumerState<_OtpSheet> createState() => _OtpSheetState();
}

class _OtpSheetState extends ConsumerState<_OtpSheet> {
  final _otp = TextEditingController();
  late AuthChallenge _challenge = widget.challenge;
  bool _busy = false;
  String? _error;
  String? _fieldError;

  @override
  void dispose() {
    _otp.dispose();
    super.dispose();
  }

  /// Runs one API call, showing its error in the sheet.
  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
      _fieldError = null;
    });
    try {
      await action();
    } catch (error) {
      if (mounted) setState(() => _error = errorMessage(context, error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _place() async {
    final invalid = Validators.otp(_otp.text);
    if (invalid != null) return setState(() => _fieldError = invalid);
    PlacedOrder? order;
    await _run(
      () async => order = await ref
          .read(investRepositoryProvider)
          .placeOrder(
            draft: widget.draft,
            challengeId: _challenge.challengeId,
            otp: _otp.text,
            idempotencyKey: widget.idempotencyKey,
          ),
    );
    if (order != null && mounted) Navigator.pop(context, order);
  }

  Future<void> _resend() => _run(() async {
    final challenge = await ref
        .read(investRepositoryProvider)
        .sendOtp(widget.draft);
    if (mounted) setState(() => _challenge = challenge);
    _otp.clear();
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PopScope(
      canPop: !_busy,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          0,
          16,
          16 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.enterOtp, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(l10n.otpSentToConfirm(_challenge.maskedDestination)),
            const SizedBox(height: 12),
            TextField(
              key: const ValueKey('invest-otp'),
              controller: _otp,
              autofocus: true,
              enabled: !_busy,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              maxLength: 6,
              decoration: InputDecoration(
                labelText: l10n.sixDigitOtp,
                counterText: '',
                errorText: _fieldError,
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(_error!, style: TextStyle(color: AppColors.error)),
            ],
            const SizedBox(height: 12),
            PrimaryButton(
              key: const ValueKey('invest-otp-confirm'),
              label: l10n.confirm,
              loading: _busy,
              onPressed: _place,
            ),
            TextButton(
              onPressed: _busy ? null : _resend,
              child: Text(l10n.resendOtp),
            ),
          ],
        ),
      ),
    );
  }
}
