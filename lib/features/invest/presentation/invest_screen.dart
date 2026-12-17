import 'dart:async';

import 'package:flutter/cupertino.dart' show CupertinoDialogAction;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_haptics.dart';
import '../../../core/widgets/app_shell.dart';
import '../../authentication/application/auth_state.dart';
import '../../goals/data/goal_repository.dart';
import '../../goals/domain/investment_goal.dart';
import '../../onboarding/data/onboarding_providers.dart';
import '../../onboarding/presentation/onboarding_screen.dart';
import '../../portfolio/presentation/portfolio_widgets.dart';
import '../data/invest_repository.dart';
import '../domain/invest_order.dart';
import 'order_confirmation.dart';

/// Sheet motion shared by every bottom sheet on this screen.
const investSheetAnimation = AnimationStyle(
  duration: AppMotion.sheetIn,
  reverseDuration: AppMotion.sheetOut,
  curve: AppMotion.easeOut,
  reverseCurve: AppMotion.exit,
);

const _tabular = [FontFeature.tabularFigures()];

const _kycCheckFailed = "We couldn't check your KYC status. Please try again.";

/// Opens the confirm page after sign-in and the KYC check.
Future<void> startInvesting(
  BuildContext context,
  WidgetRef ref,
  InvestRequest request,
) async {
  if (!ref.read(authenticatedProvider)) {
    context.push(AppRoutes.login);
    return;
  }
  final messenger = ScaffoldMessenger.of(context);
  final navigator = Navigator.of(context, rootNavigator: true);
  var dialogOpen = true;
  unawaited(
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      useRootNavigator: true,
      builder: (_) => const PopScope(
        canPop: false,
        child: Center(child: CircularProgressIndicator.adaptive()),
      ),
    ).whenComplete(() => dialogOpen = false),
  );
  try {
    await ref.read(kycApplicationProvider.future);
  } catch (_) {
    messenger.showSnackBar(const SnackBar(content: Text(_kycCheckFailed)));
    return;
  } finally {
    if (dialogOpen && navigator.mounted) navigator.pop();
  }
  if (!context.mounted) return;
  final bool canInvest;
  try {
    canInvest = await ensureKycComplete(context, ref);
  } catch (_) {
    messenger.showSnackBar(const SnackBar(content: Text(_kycCheckFailed)));
    return;
  }
  if (canInvest && context.mounted) {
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
  bool _stepUp = false;
  String? _payment;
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
                formatInr(_amount * line.share),
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontFeatures: _tabular),
              ),
            ),
          ],
          const Divider(),
          _row(
            title: _isSip ? context.l10n.monthlyTotal : context.l10n.total,
            trailing: TextButton(
              key: const ValueKey('invest-edit-amount'),
              onPressed: _editAmount,
              child: Text(
                '${formatInr(_amount)}$perMonth · Edit',
                style: const TextStyle(fontFeatures: _tabular),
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
            SwitchListTile.adaptive(
              key: const ValueKey('invest-step-up'),
              contentPadding: const EdgeInsets.only(right: 8),
              title: Text(
                'Raise SIP 10% every year',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              subtitle: Text(
                'Keeps pace with your income and cost inflation',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              value: _stepUp,
              onChanged: (value) {
                AppHaptics.toggle();
                setState(() => _stepUp = value);
              },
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
        ? 'First instalment of ${formatInr(_amount)} is debited on '
              '${formatDayMonth(nextSipDate(_sipDay))}.'
        : '${formatInr(_amount)} is debited now. Units are allotted at the '
              'NAV of the day the money reaches the fund house.';
    return Container(
      padding: const EdgeInsets.all(AppSpace.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: BorderRadius.circular(AppRadius.md),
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
          if (_stepUpLine case final line?) ...[
            Text(
              line,
              key: const ValueKey('invest-step-up-note'),
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(fontFeatures: _tabular),
            ),
            const SizedBox(height: 6),
          ],
          ElevatedButton(
            key: const ValueKey('invest-confirm'),
            onPressed: setup == null || _placing || _payment(setup) == null
                ? null
                : () => _confirmWithOtp(payment!, goal),
            child: Text(
              'Confirm with OTP · ${formatInr(_amount)}$perMonth',
              style: const TextStyle(fontFeatures: _tabular),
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

  /// What a yearly step-up means in rupees, when it is on.
  String? get _stepUpLine => _isSip && _stepUp
      ? 'Rises 10% every year: ${formatInr(_amount * 1.1)}/mo from year 2.'
      : null;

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
      useSafeArea: true,
      sheetAnimationStyle: investSheetAnimation,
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
    String? error;
    final amount = await showAdaptiveDialog<double>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) {
          void save() {
            final value = double.tryParse(controller.text) ?? 0;
            if (value >= _minimum) {
              Navigator.pop(dialogContext, value);
            } else {
              AppHaptics.error();
              setDialogState(
                () => error = 'Enter at least ${formatInr(_minimum)}',
              );
            }
          }

          return AlertDialog.adaptive(
            title: Text(_isSip ? 'Monthly amount' : 'Amount'),
            content: Material(
              type: MaterialType.transparency,
              child: TextField(
                key: const ValueKey('invest-amount-field'),
                controller: controller,
                autofocus: true,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                style: const TextStyle(fontFeatures: _tabular),
                onChanged: (_) {
                  if (error != null) setDialogState(() => error = null);
                },
                onSubmitted: (_) => save(),
                decoration: InputDecoration(
                  prefixText: '₹ ',
                  helperText: 'Minimum ${formatInr(_minimum)}',
                  errorText: error,
                ),
              ),
            ),
            actions: [
              _adaptiveAction(
                context: dialogContext,
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Cancel'),
              ),
              _adaptiveAction(
                context: dialogContext,
                onPressed: save,
                child: const Text('Save'),
              ),
            ],
          );
        },
      ),
    );
    controller.dispose();
    if (amount != null) setState(() => _amount = amount);
  }

  Future<void> _confirmWithOtp(String payment, InvestmentGoal? goal) async {
    if (_placing) return;
    setState(() => _placing = true);
    final repository = ref.read(investRepositoryProvider);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final sentTo = await repository.sendOtp();
      if (!mounted) return;
      PlacedOrder? placed;
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        sheetAnimationStyle: investSheetAnimation,
        builder: (sheetContext) => _OtpSheet(
          sentTo: sentTo,
          summary: _stepUpLine,
          onResend: repository.sendOtp,
          onSubmit: (otp) async {
            try {
              placed = await repository.placeOrder(
                request: InvestRequest(
                  mode: widget.request.mode,
                  lines: widget.request.lines,
                  amount: _amount,
                  goalId: _goalId,
                ),
                sipDay: _sipDay,
                annualStepUp: _isSip && _stepUp,
                payment: payment,
                otp: otp,
                goalName: goal?.name,
              );
              return null;
            } on AppException catch (error) {
              final status = error.statusCode;
              if (status == 400 || status == 401 || status == 422) {
                return "That OTP didn't match. Check the code and try again.";
              }
              return error.message;
            } catch (_) {
              return "We couldn't place your order. Please try again.";
            }
          },
        ),
      );
      final order = placed;
      if (order == null || !mounted) return;
      AppHaptics.commit();
      ref.invalidate(placedOrdersProvider);
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            '${_isSip ? 'SIP' : 'Order'} confirmed · ${order.reference}',
          ),
        ),
      );
      context.go(AppRoutes.portfolio);
    } catch (error) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            friendlyError(error, "We couldn't send the OTP. Please try again."),
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _placing = false);
    }
  }

  static String _ordinal(int day) => switch (day) {
    1 || 21 => '${day}st',
    2 || 22 => '${day}nd',
    3 || 23 => '${day}rd',
    _ => '${day}th',
  };
}

/// A dialog action that looks native on iOS and Material elsewhere.
Widget _adaptiveAction({
  required BuildContext context,
  required VoidCallback onPressed,
  required Widget child,
}) => switch (Theme.of(context).platform) {
  TargetPlatform.iOS || TargetPlatform.macOS => CupertinoDialogAction(
    onPressed: onPressed,
    child: child,
  ),
  _ => TextButton(onPressed: onPressed, child: child),
};

/// Takes the OTP and places the order from inside the sheet, so a wrong
/// code keeps the sheet open with the reason underneath.
class _OtpSheet extends StatefulWidget {
  const _OtpSheet({
    required this.sentTo,
    required this.onSubmit,
    required this.onResend,
    this.summary,
  });

  final String sentTo;
  final String? summary;

  /// Returns an error to show, or null when the order went through.
  final Future<String?> Function(String otp) onSubmit;
  final Future<String> Function() onResend;

  @override
  State<_OtpSheet> createState() => _OtpSheetState();
}

class _OtpSheetState extends State<_OtpSheet> {
  static const _resendAfter = 30;

  final _otp = TextEditingController();
  late String _sentTo = widget.sentTo;
  String? _error;
  bool _submitting = false;
  int _secondsLeft = _resendAfter;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startCountdown();
  }

  void _startCountdown() {
    _timer?.cancel();
    _secondsLeft = _resendAfter;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return timer.cancel();
      setState(() => _secondsLeft--);
      if (_secondsLeft <= 0) timer.cancel();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _otp.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting) return;
    final invalid = Validators.otp(_otp.text);
    if (invalid != null) {
      AppHaptics.error();
      return setState(() => _error = invalid);
    }
    setState(() {
      _submitting = true;
      _error = null;
    });
    final error = await widget.onSubmit(_otp.text);
    if (!mounted) return;
    if (error == null) {
      Navigator.pop(context);
      return;
    }
    AppHaptics.error();
    setState(() {
      _submitting = false;
      _error = error;
    });
  }

  Future<void> _resend() async {
    setState(() => _error = null);
    try {
      final sentTo = await widget.onResend();
      if (!mounted) return;
      setState(() {
        _sentTo = sentTo;
        _startCountdown();
      });
    } catch (error) {
      if (!mounted) return;
      setState(
        () => _error = friendlyError(
          error,
          "We couldn't resend the OTP. Please try again.",
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final seconds = _secondsLeft.clamp(0, _resendAfter);
    return Padding(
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
          Text('Enter OTP', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          Text('Sent to $_sentTo to confirm this order.'),
          if (widget.summary case final summary?) ...[
            const SizedBox(height: 4),
            Text(
              summary,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(fontFeatures: _tabular),
            ),
          ],
          const SizedBox(height: 12),
          TextField(
            key: const ValueKey('invest-otp'),
            controller: _otp,
            autofocus: true,
            enabled: !_submitting,
            keyboardType: TextInputType.number,
            autofillHints: const [AutofillHints.oneTimeCode],
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            maxLength: 6,
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              labelText: 'Six-digit OTP',
              counterText: '',
              errorText: _error,
              errorMaxLines: 2,
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: seconds > 0 || _submitting ? null : _resend,
              child: Text(
                seconds > 0
                    ? 'Resend in 0:${seconds.toString().padLeft(2, '0')}'
                    : 'Resend OTP',
                style: const TextStyle(fontFeatures: _tabular),
              ),
            ),
          ),
          const SizedBox(height: 4),
          ElevatedButton(
            onPressed: _submitting ? null : _submit,
            child: Text(_submitting ? 'Confirming…' : 'Confirm'),
          ),
        ],
      ),
    );
  }
}
