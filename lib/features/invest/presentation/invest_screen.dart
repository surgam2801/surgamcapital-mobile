import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_shell.dart';
import '../../goals/data/goal_repository.dart';
import '../../goals/domain/investment_goal.dart';
import '../../onboarding/presentation/onboarding_screen.dart';
import '../data/invest_repository.dart';
import '../domain/invest_order.dart';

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
  String? _payment;
  bool _placing = false;

  bool get _isSip => widget.request.mode == InvestMode.sip;
  double get _minimum => _isSip ? 500 : 1000;

  @override
  Widget build(BuildContext context) {
    final setup = ref.watch(investSetupProvider).value;
    final goals = ref.watch(goalsProvider).value ?? const <InvestmentGoal>[];
    final goal = goals.where((goal) => goal.id == _goalId).firstOrNull;
    final payment =
        _payment ??
        (_isSip ? setup?.sipMandates.first : setup?.paymentMethods.first);
    final perMonth = _isSip ? '/mo' : '';
    return Scaffold(
      appBar: AppBar(
        title: Text(_isSip ? 'Confirm your SIP' : 'Confirm your investment'),
      ),
      body: AppAdaptiveBody(
        bottomAction: _confirmBar(setup, payment, goal, perMonth),
        child: setup == null
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                children: [
                  if (goals.isNotEmpty) _goalRow(goal, goals),
                  _fundsCard(perMonth),
                  const SizedBox(height: 12),
                  _optionsCard(setup, payment!),
                  const SizedBox(height: 12),
                  _summaryNote(setup),
                ],
              ),
      ),
    );
  }

  Widget _goalRow(InvestmentGoal? goal, List<InvestmentGoal> goals) => Row(
    children: [
      Expanded(
        child: Text.rich(
          TextSpan(
            text: 'For goal: ',
            children: [
              TextSpan(
                text: goal?.name ?? 'No goal',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
      ),
      TextButton(
        onPressed: () => _pick<String?>(
          title: 'Invest for',
          options: {
            for (final goal in goals) goal.id: goal.name,
            null: 'No goal',
          },
          onPicked: (id) => _goalId = id,
        ),
        child: const Text('Change'),
      ),
    ],
  );

  Widget _fundsCard(String perMonth) => Card(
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
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ],
          const Divider(),
          _row(
            title: _isSip ? 'Monthly total' : 'Total',
            trailing: TextButton(
              key: const ValueKey('invest-edit-amount'),
              onPressed: _editAmount,
              child: Text('${formatInr(_amount)}$perMonth · Edit'),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _optionsCard(InvestSetup setup, String payment) => Card(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
      child: Column(
        children: [
          if (_isSip) ...[
            _row(
              title: 'SIP date',
              subtitle: 'Debited every month',
              trailing: ActionChip(
                key: const ValueKey('invest-sip-day'),
                label: Text('${_ordinal(_sipDay)} of month'),
                onPressed: () => _pick<int>(
                  title: 'SIP date',
                  options: {
                    for (var day = 1; day <= 28; day++) day: _ordinal(day),
                  },
                  onPicked: (day) => _sipDay = day,
                ),
              ),
            ),
            _row(
              title: 'Raise SIP 10% every year',
              subtitle: 'Keeps pace with your income and cost inflation',
              trailing: Switch(
                value: _stepUp,
                onChanged: (value) => setState(() => _stepUp = value),
              ),
            ),
          ],
          _row(
            title: 'Pay with',
            subtitle: payment,
            trailing: TextButton(
              onPressed: () => _pick<String>(
                title: 'Pay with',
                options: {
                  for (final method
                      in _isSip ? setup.sipMandates : setup.paymentMethods)
                    method: method,
                },
                onPicked: (method) => _payment = method,
              ),
              child: const Text('Change'),
            ),
          ),
          _row(
            title: 'Nominee',
            subtitle: setup.nominee,
            trailing: TextButton(
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Nominee changes are not available in the sample app.',
                  ),
                ),
              ),
              child: const Text('Edit'),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _summaryNote(InvestSetup setup) {
    final first = _isSip
        ? 'First instalment of ${formatInr(_amount)} is debited on '
              '${formatDayMonth(nextSipDate(_sipDay))}. You can pause or stop '
              'any time from Portfolio.'
        : '${formatInr(_amount)} is debited now. Units are allotted at the '
              'NAV of the day the money reaches the fund house.';
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        '$first Your advisor ${setup.advisorName} (${setup.advisorArn}) '
        'services this account.',
      ),
    );
  }

  Widget _confirmBar(
    InvestSetup? setup,
    String? payment,
    InvestmentGoal? goal,
    String perMonth,
  ) => SafeArea(
    top: false,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ElevatedButton(
            key: const ValueKey('invest-confirm'),
            onPressed: setup == null || _placing
                ? null
                : () => _confirmWithOtp(payment!, goal),
            child: Text('Confirm with OTP · ${formatInr(_amount)}$perMonth'),
          ),
          const SizedBox(height: 6),
          Text(
            'Mutual fund investments are subject to market risks.',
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

  Future<void> _editAmount() async {
    final controller = TextEditingController(text: _amount.round().toString());
    final amount = await showDialog<double>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(_isSip ? 'Monthly amount' : 'Amount'),
        content: TextField(
          key: const ValueKey('invest-amount-field'),
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(
            prefixText: '₹ ',
            helperText: 'Minimum ${formatInr(_minimum)}',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final value = double.tryParse(controller.text) ?? 0;
              if (value >= _minimum) Navigator.pop(dialogContext, value);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (amount != null) setState(() => _amount = amount);
  }

  Future<void> _confirmWithOtp(String payment, InvestmentGoal? goal) async {
    final repository = ref.read(investRepositoryProvider);
    final messenger = ScaffoldMessenger.of(context);
    final sentTo = await repository.sendOtp();
    if (!mounted) return;
    final otp = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => _OtpSheet(sentTo: sentTo),
    );
    if (otp == null || !mounted) return;
    setState(() => _placing = true);
    try {
      final order = await repository.placeOrder(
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
      ref.invalidate(placedOrdersProvider);
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            '${_isSip ? 'SIP' : 'Order'} confirmed · ${order.reference}',
          ),
        ),
      );
      if (mounted) context.go(AppRoutes.portfolio);
    } on AppException catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(error.message)));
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

class _OtpSheet extends StatefulWidget {
  const _OtpSheet({required this.sentTo});

  final String sentTo;

  @override
  State<_OtpSheet> createState() => _OtpSheetState();
}

class _OtpSheetState extends State<_OtpSheet> {
  final _otp = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _otp.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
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
        Text('Sent to ${widget.sentTo} to confirm this order.'),
        const SizedBox(height: 12),
        TextField(
          key: const ValueKey('invest-otp'),
          controller: _otp,
          autofocus: true,
          keyboardType: TextInputType.number,
          maxLength: 6,
          decoration: InputDecoration(
            labelText: 'Six-digit OTP',
            counterText: '',
            errorText: _error,
          ),
        ),
        const SizedBox(height: 12),
        ElevatedButton(
          onPressed: () {
            final error = Validators.otp(_otp.text);
            if (error != null) return setState(() => _error = error);
            Navigator.pop(context, _otp.text);
          },
          child: const Text('Confirm'),
        ),
      ],
    ),
  );
}
