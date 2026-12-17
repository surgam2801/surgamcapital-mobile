import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_async_view.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../l10n/l10n.dart';
import '../../goals/data/goal_repository.dart';
import '../../goals/domain/investment_goal.dart';
import '../../onboarding/presentation/onboarding_screen.dart';
import '../../portfolio/presentation/portfolio_widgets.dart';
import '../data/invest_repository.dart';
import '../domain/invest_order.dart';
import 'order_confirmation.dart';

/// Opens the confirm page after the KYC check.
Future<void> startInvesting(
  BuildContext context,
  WidgetRef ref,
  InvestRequest request,
) async {
  if (await ensureKycComplete(context, ref) && context.mounted) {
    context.push(AppRoutes.invest, extra: request);
  }
}

/// Confirm a SIP or lump sum: funds and amounts, goal, SIP date, yearly
/// step-up, payment method and nominee, then confirm with an OTP.
class InvestScreen extends ConsumerStatefulWidget {
  const InvestScreen({super.key, required this.request});

  final InvestRequest request;

  @override
  ConsumerState<InvestScreen> createState() => _InvestScreenState();
}

class _InvestScreenState extends ConsumerState<InvestScreen> {
  late double _amount = widget.request.amount;
  late String? _goalId = widget.request.goalId;
  int _sipDay = 5;
  bool _stepUp = true;
  String? _paymentId;
  bool _placing = false;

  /// Kept while this page is open, so retrying cannot invest twice.
  final _keys = OrderKeys();

  bool get _isSip => widget.request.mode == InvestMode.sip;

  /// The request with the amount and goal chosen here.
  InvestRequest get _request => InvestRequest(
    mode: widget.request.mode,
    lines: widget.request.lines,
    amount: _amount,
    goalId: _goalId,
  );

  List<PaymentOption> _options(InvestSetup setup) =>
      _isSip ? setup.sipMandates : setup.paymentMethods;

  bool _allowsAmount(PaymentOption option) =>
      option.maxAmount == null || option.maxAmount! >= _amount;

  /// The chosen way to pay; otherwise the first that allows the amount.
  PaymentOption? _payment(InvestSetup setup) {
    final options = _options(setup);
    return options.where((option) => option.id == _paymentId).firstOrNull ??
        options.where(_allowsAmount).firstOrNull ??
        options.firstOrNull;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final setup = ref.watch(investSetupProvider);
    final goals = ref.watch(goalsProvider).value ?? const <InvestmentGoal>[];
    final goal = goals.where((goal) => goal.id == _goalId).firstOrNull;
    return Scaffold(
      appBar: AppBar(
        title: Text(_isSip ? l10n.confirmYourSip : l10n.confirmYourInvestment),
      ),
      body: AppAdaptiveBody(
        bottomAction: _confirmBar(setup.value),
        child: setup.value == null
            ? Center(
                child: AppAsyncView(
                  value: setup,
                  onRetry: () => ref.invalidate(investSetupProvider),
                  builder: (_) => const SizedBox.shrink(),
                ),
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                children: [
                  if (setup.value!.exchange.needsProfile) _profileNote(),
                  if (goals.isNotEmpty) _goalRow(goal, goals),
                  _fundsCard(setup.value!),
                  const SizedBox(height: 12),
                  _optionsCard(setup.value!),
                  const SizedBox(height: 12),
                  _summaryNote(setup.value!),
                ],
              ),
      ),
    );
  }

  /// Whether the exchange applies a yearly increase; read when the order is built.
  bool get _stepUpAllowed =>
      ref.read(investSetupProvider).value?.exchange.sip.stepUp ?? true;

  /// Shown when the exchange needs About you and it is not filled in yet.
  Widget _profileNote() => Card(
    key: const ValueKey('invest-profile-needed'),
    margin: const EdgeInsets.only(bottom: 12),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.l10n.aboutYouNeededToInvest),
          const SizedBox(height: 8),
          OutlinedButton(
            key: const ValueKey('invest-complete-about-you'),
            onPressed: () => _openSetupPage(AppRoutes.aboutYou),
            child: Text(context.l10n.completeAboutYou),
          ),
        ],
      ),
    ),
  );

  String _withPeriod(String amount) =>
      _isSip ? context.l10n.perMonth(amount) : amount;

  /// Opens a page that changes the options here, then reloads them.
  Future<void> _openSetupPage(String route) async {
    await context.push(route);
    if (mounted) ref.invalidate(investSetupProvider);
  }

  Widget _goalRow(InvestmentGoal? goal, List<InvestmentGoal> goals) => Row(
    children: [
      Expanded(
        child: Text.rich(
          TextSpan(
            text: '${context.l10n.forGoal} ',
            children: [
              TextSpan(
                text: goal?.name ?? context.l10n.noGoal,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
      ),
      TextButton(
        onPressed: () => _pick<String?>(
          title: context.l10n.investFor,
          options: {
            for (final goal in goals) goal.id: goal.name,
            null: context.l10n.noGoal,
          },
          onPicked: (id) => _goalId = id,
        ),
        child: Text(context.l10n.change),
      ),
    ],
  );

  Widget _fundsCard(InvestSetup setup) => Card(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
      child: Column(
        children: [
          for (final (index, line) in widget.request.lines.indexed) ...[
            if (index > 0) const Divider(),
            _row(
              title: line.schemeName,
              subtitle: '${line.assetClass} · ${(line.share * 100).round()}%',
              trailing: Text(
                formatInr(_request.lineAmounts[index].toDouble()),
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ],
          const Divider(),
          _row(
            title: _isSip ? context.l10n.monthlyTotal : context.l10n.total,
            trailing: TextButton(
              key: const ValueKey('invest-edit-amount'),
              onPressed: () =>
                  _editAmount(_isSip ? setup.minimumSip : setup.minimumLumpsum),
              child: Text(
                '${_withPeriod(formatInr(_amount))} · ${context.l10n.edit}',
              ),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _optionsCard(InvestSetup setup) => Card(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
      child: Column(
        children: [
          if (_isSip) ...[
            _row(
              title: context.l10n.sipDate,
              subtitle: context.l10n.debitedMonthly,
              trailing: ActionChip(
                key: const ValueKey('invest-sip-day'),
                label: Text(context.l10n.dayOfMonth(ordinalDay(_sipDay))),
                onPressed: () => _pick<int>(
                  title: context.l10n.sipDate,
                  options: {
                    for (var day = 1; day <= 28; day++) day: ordinalDay(day),
                  },
                  onPicked: (day) => _sipDay = day,
                ),
              ),
            ),
            if (setup.exchange.sip.stepUp)
              _row(
                title: context.l10n.raiseSip,
                subtitle: context.l10n.raiseSipNote,
                trailing: Switch(
                  value: _stepUp,
                  onChanged: (value) => setState(() => _stepUp = value),
                ),
              ),
          ],
          ..._paymentRows(setup),
          _row(
            title: context.l10n.nominee,
            subtitle: setup.nominee,
            trailing: TextButton(
              key: const ValueKey('invest-nominee'),
              onPressed: () => _openSetupPage(AppRoutes.nominees),
              child: Text(context.l10n.edit),
            ),
          ),
        ],
      ),
    ),
  );

  /// The way to pay, or a link to set one up when there is none yet or its
  /// monthly limit is too low.
  List<Widget> _paymentRows(InvestSetup setup) {
    final l10n = context.l10n;
    final payment = _payment(setup);
    final setUp = TextButton(
      key: const ValueKey('invest-set-up-payment'),
      onPressed: () =>
          _openSetupPage(_isSip ? AppRoutes.mandates : AppRoutes.bankAccounts),
      child: Text(_isSip ? l10n.setUpMandate : l10n.addBankAccount),
    );
    if (payment == null) {
      return [
        _row(
          title: l10n.payWith,
          subtitle: _isSip ? l10n.needMandate : l10n.needBankAccount,
          trailing: setUp,
        ),
      ];
    }
    return [
      _row(
        title: l10n.payWith,
        subtitle: payment.label,
        trailing: TextButton(
          onPressed: () => _pick<String>(
            title: l10n.payWith,
            options: {
              for (final option in _options(setup)) option.id: option.label,
            },
            onPicked: (id) => _paymentId = id,
          ),
          child: Text(l10n.change),
        ),
      ),
      if (!_allowsAmount(payment))
        _row(
          title: l10n.mandateTooLow(formatInr(payment.maxAmount!)),
          trailing: setUp,
        ),
    ];
  }

  Widget _summaryNote(InvestSetup setup) {
    final l10n = context.l10n;
    final first = _isSip
        ? l10n.firstInstalmentNote(
            formatInr(_amount),
            formatDayMonth(nextSipDate(_sipDay)),
          )
        : l10n.lumpSumNote(formatInr(_amount));
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        '$first ${l10n.advisorServices(setup.advisorName, setup.advisorArn)}',
      ),
    );
  }

  Widget _confirmBar(InvestSetup? setup) => SafeArea(
    top: false,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ElevatedButton(
            key: const ValueKey('invest-confirm'),
            onPressed:
                setup == null ||
                    setup.exchange.needsProfile ||
                    _placing ||
                    _payment(setup) == null
                ? null
                : () => _confirm(_payment(setup)!),
            child: Text(
              '${context.l10n.confirmWithOtp} · '
              '${_withPeriod(formatInr(_amount))}',
            ),
          ),
          const SizedBox(height: 6),
          Text(
            context.l10n.marketRisk,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    ),
  );

  /// A compact two-line row with an action on the right.
  Widget _row({
    required String title,
    String? subtitle,
    required Widget trailing,
  }) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleSmall),
              if (subtitle != null)
                Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
        const SizedBox(width: 8),
        trailing,
      ],
    ),
  );

  Future<void> _pick<T>({
    required String title,
    required Map<T, String> options,
    required void Function(T value) onPicked,
  }) async {
    final picked = await showModalBottomSheet<(T,)>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(sheetContext).height * .6,
          ),
          child: ListView(
            shrinkWrap: true,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Text(
                  title,
                  style: Theme.of(sheetContext).textTheme.titleMedium,
                ),
              ),
              for (final MapEntry(:key, :value) in options.entries)
                ListTile(
                  dense: true,
                  title: Text(value),
                  onTap: () => Navigator.pop(sheetContext, (key,)),
                ),
            ],
          ),
        ),
      ),
    );
    if (picked != null) setState(() => onPicked(picked.$1));
  }

  Future<void> _editAmount(double minimum) async {
    final controller = TextEditingController(text: _amount.round().toString());
    final amount = await showDialog<double>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(_isSip ? context.l10n.monthlyAmount : context.l10n.amount),
        content: TextField(
          key: const ValueKey('invest-amount-field'),
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(
            prefixText: '₹ ',
            helperText: context.l10n.minimumAmount(formatInr(minimum)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(context.l10n.cancel),
          ),
          TextButton(
            onPressed: () {
              final value = double.tryParse(controller.text) ?? 0;
              if (value >= minimum) Navigator.pop(dialogContext, value);
            },
            child: Text(context.l10n.save),
          ),
        ],
      ),
    );
    controller.dispose();
    if (amount != null) setState(() => _amount = amount);
  }

  Future<void> _confirm(PaymentOption payment) async {
    final draft = PurchaseDraft(
      request: _request,
      paymentMethodId: payment.id,
      sipDay: _isSip ? _sipDay : null,
      annualStepUpPercent: _isSip && _stepUp && _stepUpAllowed ? 10 : 0,
    );
    setState(() => _placing = true);
    final order = await confirmOrder(
      context,
      ref,
      draft: draft,
      idempotencyKey: _keys.of(draft),
    );
    if (!mounted) return;
    setState(() => _placing = false);
    if (order != null) await finishOrder(context, ref, order);
  }
}
