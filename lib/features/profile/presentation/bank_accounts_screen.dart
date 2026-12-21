import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_async_view.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_financial_widgets.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../l10n/l10n.dart';
import '../../onboarding/presentation/onboarding_screen.dart';
import '../data/profile_repository.dart';
import '../domain/investor_profile.dart';

AppStatusBadge bankStatusBadge(AppLocalizations l10n, BankStatus status) =>
    switch (status) {
      BankStatus.pending => AppStatusBadge(
        label: l10n.bankChecking,
        tone: AppStatusTone.info,
      ),
      BankStatus.verified => AppStatusBadge(
        label: l10n.bankVerified,
        tone: AppStatusTone.success,
      ),
      BankStatus.failed => AppStatusBadge(
        label: l10n.bankNotVerified,
        tone: AppStatusTone.error,
      ),
      BankStatus.mismatch => AppStatusBadge(
        label: l10n.bankNameMismatch,
        tone: AppStatusTone.error,
      ),
    };

/// The investor's bank accounts, and a form to add one.
class BankAccountsScreen extends ConsumerWidget {
  const BankAccountsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.bankAccounts)),
      body: AppAdaptiveBody(
        selectedTab: AppTab.profile,
        child: RefreshIndicator(
          onRefresh: () async => ref.invalidate(bankAccountsProvider),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: [
              Text(l10n.bankAccountsIntro),
              const SizedBox(height: 12),
              AppAsyncView(
                value: ref.watch(bankAccountsProvider),
                onRetry: () => ref.invalidate(bankAccountsProvider),
                builder: (accounts) => accounts.isEmpty
                    ? Card(child: AppMessageState(message: l10n.noBankAccounts))
                    : Card(
                        child: Column(
                          children: [
                            for (final account in accounts)
                              ListTile(
                                key: ValueKey('bank-${account.id}'),
                                leading: Icon(
                                  Icons.account_balance_outlined,
                                  color: AppColors.blue,
                                ),
                                title: Text(account.label),
                                subtitle: Text(
                                  [
                                    account.ifsc,
                                    bankAccountTypeLabel(
                                      l10n,
                                      account.accountType,
                                    ),
                                    if (account.isPrimary) l10n.primaryAccount,
                                  ].join(' · '),
                                ),
                                trailing: bankStatusBadge(l10n, account.status),
                              ),
                          ],
                        ),
                      ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                key: const ValueKey('bank-add'),
                onPressed: () => _add(context, ref),
                child: Text(l10n.addBankAccount),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    if (!await ensureKycComplete(context, ref) || !context.mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _AddBankAccountSheet(),
    );
    // Also after a failed check: the account is listed with its status.
    ref.invalidate(bankAccountsProvider);
  }
}

String bankAccountTypeLabel(AppLocalizations l10n, BankAccountType type) =>
    switch (type) {
      BankAccountType.savings => l10n.accountSavings,
      BankAccountType.current => l10n.accountCurrent,
      BankAccountType.nre => 'NRE',
      BankAccountType.nro => 'NRO',
    };

class _AddBankAccountSheet extends ConsumerStatefulWidget {
  const _AddBankAccountSheet();

  @override
  ConsumerState<_AddBankAccountSheet> createState() =>
      _AddBankAccountSheetState();
}

class _AddBankAccountSheetState extends ConsumerState<_AddBankAccountSheet> {
  final _formKey = GlobalKey<FormState>();
  final _number = TextEditingController();
  final _confirmNumber = TextEditingController();
  final _ifsc = TextEditingController();
  BankAccountType _type = BankAccountType.savings;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _number.dispose();
    _confirmNumber.dispose();
    _ifsc.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final l10n = context.l10n;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final account = await ref
          .read(profileRepositoryProvider)
          .addBankAccount(
            accountNumber: _number.text,
            ifsc: _ifsc.text.toUpperCase(),
            accountType: _type,
          );
      if (!mounted) return;
      // The account is saved even when the check fails.
      final problem = switch (account.status) {
        BankStatus.failed => l10n.bankFailedNote,
        BankStatus.mismatch => l10n.bankMismatchNote,
        BankStatus.verified || BankStatus.pending => null,
      };
      if (problem == null) {
        Navigator.pop(context);
      } else {
        setState(() => _error = problem);
      }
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
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.addBankAccount,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              _numberField(
                key: const ValueKey('bank-number'),
                controller: _number,
                label: l10n.accountNumber,
                hidden: true,
                validator: (value) =>
                    RegExp(r'^\d{9,18}$').hasMatch(value ?? '')
                    ? null
                    : l10n.accountNumberError,
              ),
              const SizedBox(height: 12),
              _numberField(
                key: const ValueKey('bank-number-confirm'),
                controller: _confirmNumber,
                label: l10n.confirmAccountNumber,
                validator: (value) =>
                    value == _number.text ? null : l10n.accountNumberMismatch,
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const ValueKey('bank-ifsc'),
                controller: _ifsc,
                textCapitalization: TextCapitalization.characters,
                autocorrect: false,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp('[A-Za-z0-9]')),
                  LengthLimitingTextInputFormatter(11),
                ],
                decoration: const InputDecoration(
                  labelText: 'IFSC',
                  hintText: 'HDFC0001234',
                ),
                validator: (value) =>
                    RegExp(
                      r'^[A-Z]{4}0[A-Z0-9]{6}$',
                    ).hasMatch((value ?? '').toUpperCase())
                    ? null
                    : l10n.ifscError,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<BankAccountType>(
                style: Theme.of(context).textTheme.bodyLarge,
                borderRadius: BorderRadius.circular(12),
                initialValue: _type,
                decoration: InputDecoration(labelText: l10n.accountType),
                items: [
                  for (final type in BankAccountType.values)
                    DropdownMenuItem(
                      value: type,
                      child: Text(bankAccountTypeLabel(l10n, type)),
                    ),
                ],
                onChanged: (type) => _type = type ?? _type,
              ),
              const SizedBox(height: 8),
              Text(
                l10n.bankCheckNote,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(_error!, style: TextStyle(color: AppColors.error)),
              ],
              const SizedBox(height: 12),
              PrimaryButton(
                key: const ValueKey('bank-save'),
                label: l10n.verifyAccount,
                loading: _busy,
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Digits only, kept out of keyboard suggestions and autofill.
  Widget _numberField({
    required Key key,
    required TextEditingController controller,
    required String label,
    required FormFieldValidator<String> validator,
    bool hidden = false,
  }) => TextFormField(
    key: key,
    controller: controller,
    obscureText: hidden,
    autocorrect: false,
    enableSuggestions: false,
    keyboardType: TextInputType.number,
    inputFormatters: [
      FilteringTextInputFormatter.digitsOnly,
      LengthLimitingTextInputFormatter(18),
    ],
    decoration: InputDecoration(labelText: label),
    validator: validator,
  );
}
