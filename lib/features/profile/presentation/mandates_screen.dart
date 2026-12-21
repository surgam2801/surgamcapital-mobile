import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/external_links.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_async_view.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_financial_widgets.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../l10n/l10n.dart';
import '../../invest/data/invest_repository.dart';
import '../../onboarding/presentation/onboarding_screen.dart';
import '../data/profile_repository.dart';
import '../domain/investor_profile.dart';

/// Auto-debit mandates for SIPs, and a form to set one up. Needs a verified
/// bank account, and links there when there is none.
class MandatesScreen extends ConsumerWidget {
  const MandatesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    void reload() {
      ref
        ..invalidate(mandatesProvider)
        ..invalidate(bankAccountsProvider);
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.mandates)),
      body: AppAdaptiveBody(
        selectedTab: AppTab.profile,
        child: RefreshIndicator(
          onRefresh: () async => reload(),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: [
              Text(l10n.mandatesIntro),
              const SizedBox(height: 12),
              AppAsyncView(
                value: ref.watch(mandatesProvider),
                onRetry: reload,
                builder: (mandates) => mandates.isEmpty
                    ? Card(child: AppMessageState(message: l10n.noMandates))
                    : Card(
                        child: Column(
                          children: [
                            for (final mandate in mandates)
                              _mandateTile(context, ref, mandate),
                          ],
                        ),
                      ),
              ),
              const SizedBox(height: 16),
              AppAsyncView(
                value: ref.watch(bankAccountsProvider),
                onRetry: reload,
                builder: (accounts) => _setUp(context, ref, [
                  for (final account in accounts)
                    if (account.status == BankStatus.verified) account,
                ]),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _mandateTile(BuildContext context, WidgetRef ref, Mandate mandate) {
    final l10n = context.l10n;
    final url = mandate.authorisationUrl;
    final pending = mandate.status == MandateStatus.pending;
    final (label, tone) = switch (mandate.status) {
      MandateStatus.pending => (l10n.statusPending, AppStatusTone.warning),
      MandateStatus.active => (l10n.sipStatusActive, AppStatusTone.success),
      MandateStatus.paused => (l10n.sipStatusPaused, AppStatusTone.warning),
      MandateStatus.rejected => (l10n.mandateRejected, AppStatusTone.error),
      MandateStatus.cancelled => (l10n.mandateCancelled, AppStatusTone.neutral),
    };
    return ListTile(
      key: ValueKey('mandate-${mandate.id}'),
      title: Text(mandate.label),
      subtitle: Text(
        pending && url != null
            ? l10n.tapToApprove
            : l10n.mandateLimit(formatInr(mandate.maxAmount)),
      ),
      trailing: AppStatusBadge(label: label, tone: tone),
      onTap: pending && url != null ? () => _approve(context, ref, url) : null,
    );
  }

  Widget _setUp(
    BuildContext context,
    WidgetRef ref,
    List<BankAccount> verified,
  ) {
    final l10n = context.l10n;
    if (verified.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.mandateNeedsBank),
          const SizedBox(height: 12),
          ElevatedButton(
            key: const ValueKey('mandate-add-bank'),
            onPressed: () async {
              await context.push(AppRoutes.bankAccounts);
              ref.invalidate(bankAccountsProvider);
            },
            child: Text(l10n.addBankAccount),
          ),
        ],
      );
    }
    return ElevatedButton(
      key: const ValueKey('mandate-add'),
      onPressed: () => _add(context, ref, verified),
      child: Text(l10n.setUpMandate),
    );
  }

  Future<void> _add(
    BuildContext context,
    WidgetRef ref,
    List<BankAccount> accounts,
  ) async {
    if (!await ensureKycComplete(context, ref) || !context.mounted) return;
    final mandate = await showModalBottomSheet<Mandate>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _AddMandateSheet(accounts),
    );
    if (mandate == null) return;
    ref.invalidate(mandatesProvider);
    final url = mandate.authorisationUrl;
    if (mandate.status == MandateStatus.pending &&
        url != null &&
        context.mounted) {
      await _approve(context, ref, url);
    }
  }

  /// Opens the bank or UPI page where the investor approves the mandate.
  Future<void> _approve(BuildContext context, WidgetRef ref, String url) async {
    final opened = await ref.read(linkOpenerProvider)(url);
    if (!opened && context.mounted) {
      showMessage(context, context.l10n.linkNotOpened);
    }
  }
}

class _AddMandateSheet extends ConsumerStatefulWidget {
  const _AddMandateSheet(this.accounts);

  final List<BankAccount> accounts;

  @override
  ConsumerState<_AddMandateSheet> createState() => _AddMandateSheetState();
}

class _AddMandateSheetState extends ConsumerState<_AddMandateSheet> {
  final _amount = TextEditingController();
  late String _accountId =
      (widget.accounts.where((account) => account.isPrimary).firstOrNull ??
              widget.accounts.first)
          .id;
  late MandateType _type;
  bool _busy = false;
  String? _amountError;
  String? _error;

  /// Mandate types the exchange can register; both until the setup is known.
  Set<String> get _allowed => {
    ...?ref.read(investSetupProvider).value?.exchange.mandateTypes,
  };

  bool _offers(MandateType type) {
    final allowed = _allowed;
    return allowed.isEmpty ||
        allowed.contains(type == MandateType.enach ? 'ENACH' : 'UPI_AUTOPAY');
  }

  @override
  void initState() {
    super.initState();
    _type = _offers(MandateType.upiAutopay)
        ? MandateType.upiAutopay
        : MandateType.enach;
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final amount = int.tryParse(_amount.text) ?? 0;
    if (amount < MandateType.minAmount || amount > _type.maxAmount) {
      setState(
        () => _amountError = context.l10n.mandateAmountError(
          formatInr(MandateType.minAmount.toDouble()),
          formatInr(_type.maxAmount.toDouble()),
        ),
      );
      return;
    }
    setState(() {
      _busy = true;
      _amountError = null;
      _error = null;
    });
    try {
      final mandate = await ref
          .read(profileRepositoryProvider)
          .addMandate(
            bankAccountId: _accountId,
            type: _type,
            maxAmount: amount,
          );
      if (mounted) Navigator.pop(context, mandate);
    } catch (error) {
      if (mounted) setState(() => _error = errorMessage(context, error));
    } finally {
      if (mounted) setState(() => _busy = false);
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
            Text(
              l10n.setUpMandate,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (type, label) in const [
                  (MandateType.upiAutopay, 'UPI AutoPay'),
                  (MandateType.enach, 'eNACH'),
                ])
                  if (_offers(type))
                    AppPillTab(
                      key: ValueKey('mandate-type-${type.name}'),
                      label: label,
                      selected: type == _type,
                      onTap: () => setState(() {
                        _type = type;
                        _amountError = null;
                      }),
                    ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              _type == MandateType.upiAutopay
                  ? l10n.upiAutopayNote
                  : l10n.enachNote,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              style: Theme.of(context).textTheme.bodyLarge,
              borderRadius: BorderRadius.circular(12),
              initialValue: _accountId,
              isExpanded: true,
              decoration: InputDecoration(labelText: l10n.bankAccount),
              items: [
                for (final account in widget.accounts)
                  DropdownMenuItem(
                    value: account.id,
                    child: Text(account.label),
                  ),
              ],
              onChanged: (id) => _accountId = id ?? _accountId,
            ),
            const SizedBox(height: 12),
            TextField(
              key: const ValueKey('mandate-amount'),
              controller: _amount,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(8),
              ],
              decoration: InputDecoration(
                labelText: l10n.monthlyLimit,
                prefixText: '₹ ',
                helperText: l10n.monthlyLimitNote,
                helperMaxLines: 3,
                errorText: _amountError,
                errorMaxLines: 2,
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(_error!, style: TextStyle(color: AppColors.error)),
            ],
            const SizedBox(height: 12),
            PrimaryButton(
              key: const ValueKey('mandate-save'),
              label: l10n.setUpMandate,
              loading: _busy,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}
