import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_haptics.dart';
import '../../../core/widgets/app_shell.dart';
import '../domain/calculator_engine.dart';
import '../../../core/errors/app_exception.dart';
import '../../authentication/application/auth_state.dart';
import '../../goals/data/goal_repository.dart';
import '../../goals/domain/investment_goal.dart';
import 'calculator_tool_catalog.dart';
import '../../../core/utils/formatters.dart';

class CalculatorToolScreen extends StatefulWidget {
  const CalculatorToolScreen({super.key, required this.calculatorId});

  final String calculatorId;

  @override
  State<CalculatorToolScreen> createState() => _CalculatorToolScreenState();
}

class _CalculatorToolScreenState extends State<CalculatorToolScreen> {
  late final TextEditingController _amount;
  late final TextEditingController _years;
  late final TextEditingController _rate;
  late final TextEditingController _inflation;
  late final TextEditingController _stepUp;
  final GlobalKey _selectedToolTabKey = GlobalKey();
  bool _targetMode = false;
  bool _stepUpEnabled = false;

  bool get _isGoal =>
      !const {'sip', 'step-up-sip', 'lumpsum'}.contains(widget.calculatorId);
  bool get _isLumpsum => widget.calculatorId == 'lumpsum';
  bool get _isSip =>
      widget.calculatorId == 'sip' || widget.calculatorId == 'step-up-sip';

  @override
  void initState() {
    super.initState();
    _amount = TextEditingController(
      text: _isLumpsum
          ? '250000'
          : _isGoal
          ? '2500000'
          : '15000',
    );
    _years = TextEditingController(text: _isGoal ? '15' : '10');
    _rate = TextEditingController(text: '12');
    _inflation = TextEditingController(text: '6');
    _stepUp = TextEditingController(text: '10');
    _stepUpEnabled = widget.calculatorId == 'step-up-sip';
    _ensureSelectedToolVisible();
  }

  @override
  void didUpdateWidget(covariant CalculatorToolScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.calculatorId != widget.calculatorId) {
      _restoreDefaults();
      _ensureSelectedToolVisible();
    }
  }

  @override
  void dispose() {
    _amount.dispose();
    _years.dispose();
    _rate.dispose();
    _inflation.dispose();
    _stepUp.dispose();
    super.dispose();
  }

  double _number(TextEditingController controller, double fallback) =>
      double.tryParse(controller.text.replaceAll(',', '').trim()) ?? fallback;

  double _verticalSpace(BuildContext context, double value) =>
      AppTheme.isMobileWidth(MediaQuery.sizeOf(context).width)
      ? value * .8
      : value;

  String? _yearsError(double typed) =>
      typed < 1 || typed > 50 ? 'Enter 1–50 years. Using $_yearValue.' : null;

  String? _rateError(double typed) => typed < 0 || typed > 100
      ? 'Enter 0–100%. Using ${_returnRate.round()}%.'
      : null;

  int get _yearValue => _number(_years, 10).round().clamp(1, 50);
  double get _returnRate => _number(_rate, 12).clamp(0, 100);
  double get _investmentAmount => _number(_amount, 0).clamp(0, 1000000000);

  void _updateNumber(TextEditingController controller, double value) {
    final text = value.round().toString();
    if (text == controller.text) return;
    AppHaptics.select();
    controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    setState(() {});
  }

  void _reset() {
    setState(_restoreDefaults);
  }

  void _restoreDefaults() {
    _amount.text = _isLumpsum
        ? '250000'
        : _isGoal
        ? '2500000'
        : '15000';
    _years.text = _isGoal ? '15' : '10';
    _rate.text = '12';
    _inflation.text = '6';
    _stepUp.text = '10';
    _targetMode = false;
    _stepUpEnabled = widget.calculatorId == 'step-up-sip';
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = AppTheme.isMobileWidth(MediaQuery.sizeOf(context).width);
    final body = LayoutBuilder(
      builder: (context, outerConstraints) {
        return SingleChildScrollView(
          padding: EdgeInsets.all(isMobile ? 16 : 20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Explore an estimate by changing the assumptions below.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  SizedBox(height: _verticalSpace(context, 18)),
                  if (outerConstraints.maxWidth >= 900)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 4, child: _inputs(context)),
                        const SizedBox(width: 18),
                        Expanded(flex: 6, child: _results(context)),
                      ],
                    )
                  else ...[
                    _inputs(context),
                    SizedBox(height: _verticalSpace(context, 16)),
                    _results(context),
                  ],
                  SizedBox(height: _verticalSpace(context, 16)),
                  const _ExactDisclaimer(),
                ],
              ),
            ),
          ),
        );
      },
    );
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: IconButton(
          tooltip: 'All goals and calculators',
          onPressed: () => context.go(AppRoutes.calculators),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: Text(
          _isGoal ? 'Plan a goal' : 'Investment calculators',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          TextButton.icon(
            onPressed: _reset,
            icon: const Icon(Icons.restart_alt_rounded),
            label: const Text('Reset'),
          ),
          const AppAuthActions(),
          const SizedBox(width: 8),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: _toolTabs(),
        ),
      ),
      body: AppAdaptiveBody(
        selectedTab: AppTab.goals,
        bottomAction: _isGoal ? _goalActions(context) : null,
        child: body,
      ),
    );
  }

  Widget _goalActions(BuildContext context) => SafeArea(
    top: false,
    bottom: false,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              key: const ValueKey('goal-ask-advisor'),
              onPressed: () => context.push(AppRoutes.assistant),
              child: const Text('Talk to our team'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Consumer(
              builder: (context, ref, _) => ElevatedButton(
                key: const ValueKey('goal-build-plan'),
                onPressed: () => _buildPlan(ref),
                child: const Text('Build my plan'),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  GoalProjection _goalProjection() => CalculatorEngine.goal(
    amountToday: _investmentAmount,
    years: _yearValue,
    inflationPercent: _number(_inflation, 6).clamp(0, 100),
    annualReturnPercent: _returnRate,
  );

  /// Saves this goal to the investor's goals and shows it on the portfolio.
  Future<void> _buildPlan(WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    if (!ref.read(authenticatedProvider)) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Sign in to save your plan.')),
      );
      context.push(AppRoutes.login);
      return;
    }
    final tool = goalCalculatorTools.firstWhere(
      (tool) => tool.id == widget.calculatorId,
    );
    try {
      final projection = _goalProjection();
      await ref
          .read(goalRepositoryProvider)
          .addGoal(
            InvestmentGoal(
              id: 'goal-${DateTime.now().microsecondsSinceEpoch}',
              name: tool.title,
              targetYear: DateTime.now().year + projection.years,
              targetAmount: projection.futureAmount,
              savedAmount: projection.existingSavings,
              // Nothing is invested yet; the card shows the SIP to start.
              monthlySip: 0,
              requiredMonthlySip: projection.requiredMonthlySip,
            ),
          );
      ref.invalidate(goalsProvider);
      AppHaptics.commit();
      messenger.showSnackBar(
        SnackBar(content: Text('${tool.title} added to your goals.')),
      );
      if (mounted) context.go(AppRoutes.portfolio);
    } on RangeError {
      messenger.showSnackBar(
        const SnackBar(content: Text('Check the values above and try again.')),
      );
    } catch (error) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            friendlyError(
              error,
              "We couldn't save your goal. Please try again.",
            ),
          ),
        ),
      );
    }
  }

  void _switchCalculator(String calculatorId) {
    if (calculatorId != widget.calculatorId) {
      context.go('${AppRoutes.calculator}/$calculatorId');
    }
  }

  void _ensureSelectedToolVisible() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final selectedContext = _selectedToolTabKey.currentContext;
      if (selectedContext != null) {
        Scrollable.ensureVisible(
          selectedContext,
          alignment: 0.5,
          duration: Duration.zero,
        );
      }
    });
  }

  Widget _toolTabs() {
    final tools = [...goalCalculatorTools, ...investmentCalculatorTools];
    return SizedBox(
      height: 56,
      child: SingleChildScrollView(
        key: const ValueKey('calculator-tool-tabs'),
        scrollDirection: Axis.horizontal,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          child: Row(
            children: [
              for (var index = 0; index < tools.length; index++) ...[
                if (index == goalCalculatorTools.length)
                  Container(
                    width: 1,
                    height: 26,
                    margin: const EdgeInsets.symmetric(horizontal: 8),
                    color: AppColors.border,
                  ),
                _toolTab(tools[index]),
                if (index < tools.length - 1) const SizedBox(width: 8),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _toolTab(CalculatorToolOption option) {
    final selected = option.id == widget.calculatorId;
    return KeyedSubtree(
      key: selected ? _selectedToolTabKey : null,
      child: AppPillTab(
        key: ValueKey('calculator-tool-tab-${option.id}'),
        label: _toolTabLabel(option),
        semanticLabel: option.title,
        selected: selected,
        onTap: () => _switchCalculator(option.id),
      ),
    );
  }

  String _toolTabLabel(CalculatorToolOption option) => switch (option.id) {
    'education' => 'Education',
    'home' => 'Home',
    'retirement' => 'Retirement',
    'car' => 'Car',
    'wedding' => 'Wedding',
    'travel' => 'Travel',
    'emergency' => 'Emergency',
    'custom' => 'Custom',
    'sip' => 'SIP',
    'step-up-sip' => 'Step-up SIP',
    'lumpsum' => 'Lumpsum',
    _ => option.title,
  };

  Widget _inputs(BuildContext context) {
    if (_isGoal) {
      return _CalculatorPanel(
        title: null,
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
        child: SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: AppColors.blue,
            inactiveTrackColor: AppColors.track,
            thumbColor: AppColors.blue,
            overlayColor: AppColors.blue.withValues(alpha: .12),
            trackHeight: 4,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 12),
          ),
          child: Column(
            children: [
              _sliderInput(
                context,
                label: 'Goal amount today',
                controller: _amount,
                min: 10000,
                max: 100000000,
                prefix: '₹',
                divisions: 100,
                compact: true,
              ),
              _sliderInput(
                context,
                label: 'Time horizon',
                controller: _years,
                min: 1,
                max: 50,
                suffix: ' years',
                divisions: 49,
                integer: true,
                rangeError: _yearsError,
                compact: true,
              ),
              _sliderInput(
                context,
                label: 'Expected annual return',
                controller: _rate,
                rangeError: _rateError,
                min: 0,
                max: 30,
                suffix: '%',
                divisions: 60,
                decimals: true,
                compact: true,
              ),
              _sliderInput(
                context,
                label: 'Expected annual inflation',
                controller: _inflation,
                min: 0,
                max: 15,
                suffix: '%',
                divisions: 30,
                decimals: true,
                compact: true,
              ),
            ],
          ),
        ),
      );
    }

    return _CalculatorPanel(
      title: 'Your assumptions',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_isSip) ...[
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: false, label: Text('Monthly amount')),
                  ButtonSegment(value: true, label: Text('Target amount')),
                ],
                selected: {_targetMode},
                showSelectedIcon: false,
                onSelectionChanged: (value) => setState(() {
                  _targetMode = value.first;
                  _amount.text = _targetMode ? '5000000' : '15000';
                }),
              ),
            ),
            SizedBox(height: _verticalSpace(context, 18)),
            _sliderInput(
              context,
              label: _targetMode ? 'Target corpus' : 'Monthly SIP',
              controller: _amount,
              min: _targetMode ? 100000 : 500,
              max: _targetMode ? 50000000 : 200000,
              prefix: '₹',
              divisions: 100,
            ),
          ] else
            _sliderInput(
              context,
              label: 'Initial investment',
              controller: _amount,
              min: 10000,
              max: 10000000,
              prefix: '₹',
              divisions: 100,
            ),
          SizedBox(height: _verticalSpace(context, 10)),
          _shortInputPair(
            context,
            _sliderInput(
              context,
              label: 'Time horizon',
              controller: _years,
              min: 1,
              max: 50,
              suffix: ' years',
              divisions: 49,
              integer: true,
              rangeError: _yearsError,
            ),
            _sliderInput(
              context,
              label: 'Expected annual return',
              controller: _rate,
              rangeError: _rateError,
              min: 0,
              max: 30,
              suffix: '%',
              divisions: 60,
              decimals: true,
            ),
          ),
          if (_isSip) ...[
            SizedBox(height: _verticalSpace(context, 14)),
            Material(
              color: AppColors.surface,
              child: SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: const Text('Increase SIP every year'),
                subtitle: const Text(
                  'Compare annual step-up with a regular SIP',
                ),
                value: _stepUpEnabled,
                onChanged: (value) => setState(() => _stepUpEnabled = value),
              ),
            ),
            if (_stepUpEnabled)
              _sliderInput(
                context,
                label: 'Annual step-up',
                controller: _stepUp,
                min: 0,
                max: 50,
                suffix: '%',
                divisions: 50,
                decimals: true,
              ),
          ],
          SizedBox(height: _verticalSpace(context, 12)),
          Text(
            _isLumpsum
                ? 'Lumpsum uses annual compounding. SIPs use a nominal annual rate divided by 12, with contributions at each month end.'
                : 'SIP projections use a nominal annual rate divided by 12, with contributions at each month end. Step-ups apply once per year.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  Widget _shortInputPair(BuildContext context, Widget first, Widget second) =>
      LayoutBuilder(
        builder: (context, constraints) {
          final columns = constraints.maxWidth >= 360 ? 2 : 1;
          final gap = _verticalSpace(context, 10);
          final width = columns == 2
              ? (constraints.maxWidth - gap) / 2
              : constraints.maxWidth;
          return Wrap(
            spacing: gap,
            runSpacing: _verticalSpace(context, 10),
            children: [
              SizedBox(width: width, child: first),
              SizedBox(width: width, child: second),
            ],
          );
        },
      );

  Widget _sliderInput(
    BuildContext context, {
    required String label,
    required TextEditingController controller,
    required double min,
    required double max,
    required int divisions,
    String prefix = '',
    String suffix = '',
    bool integer = false,
    bool decimals = false,
    bool compact = false,
    String? Function(double typed)? rangeError,
  }) {
    final value = (_number(controller, min).clamp(min, max)).toDouble();
    final error = rangeError?.call(_number(controller, min));
    final shown = decimals
        ? value.toStringAsFixed(1)
        : value.round().toString();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: compact
                    ? TextStyle(
                        color: AppColors.navy,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      )
                    : Theme.of(context).textTheme.labelLarge,
              ),
            ),
            SizedBox(
              width: math.min(124, MediaQuery.sizeOf(context).width * .3),
              child: TextField(
                controller: controller,
                textAlign: TextAlign.end,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  isDense: compact,
                  prefixText: prefix,
                  suffixText: suffix,
                  border: compact ? InputBorder.none : null,
                  enabledBorder: compact ? InputBorder.none : null,
                  focusedBorder: compact ? InputBorder.none : null,
                  contentPadding: compact ? EdgeInsets.zero : null,
                ),
                style: compact
                    ? TextStyle(
                        color: AppColors.navy,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      )
                    : null,
                onChanged: (_) => setState(() {}),
              ),
            ),
          ],
        ),
        if (error != null)
          Semantics(
            liveRegion: true,
            child: Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                error,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: AppColors.error),
              ),
            ),
          ),
        if (compact)
          SizedBox(
            height: 30,
            child: Slider(
              value: value,
              min: min,
              max: max,
              divisions: divisions,
              label: '$prefix$shown$suffix',
              onChanged: (next) => _updateNumber(
                controller,
                integer ? next.roundToDouble() : next,
              ),
            ),
          )
        else
          Slider(
            value: value,
            min: min,
            max: max,
            divisions: divisions,
            label: '$prefix$shown$suffix',
            onChanged: (next) => _updateNumber(
              controller,
              integer ? next.roundToDouble() : next,
            ),
          ),
      ],
    );
  }

  Widget _results(BuildContext context) {
    final isMobile = AppTheme.isMobileWidth(MediaQuery.sizeOf(context).width);
    final years = _yearValue;
    final annualReturn = _returnRate;
    InvestmentProjection? projection;
    InvestmentProjection? regularProjection;
    GoalProjection? goalProjection;
    var primaryLabel = _isGoal
        ? 'Inflation-adjusted goal'
        : 'Estimated maturity value';
    var monthlyAmount = 0.0;
    try {
      if (_isGoal) {
        goalProjection = _goalProjection();
        primaryLabel = 'Inflation-adjusted goal';
      } else if (_isLumpsum) {
        projection = CalculatorEngine.lumpsum(
          principal: _investmentAmount,
          years: years,
          annualReturnPercent: annualReturn,
        );
      } else {
        monthlyAmount = _targetMode
            ? CalculatorEngine.requiredMonthlySip(
                targetAmount: _investmentAmount,
                years: years,
                annualReturnPercent: annualReturn,
                annualStepUpPercent: _stepUpEnabled
                    ? _number(_stepUp, 10).clamp(0, 100)
                    : 0,
              )
            : _investmentAmount;
        projection = CalculatorEngine.sip(
          monthlyInvestment: monthlyAmount,
          years: years,
          annualReturnPercent: annualReturn,
          annualStepUpPercent: _stepUpEnabled
              ? _number(_stepUp, 10).clamp(0, 100)
              : 0,
        );
        if (_stepUpEnabled) {
          final regularMonthlyAmount = _targetMode
              ? CalculatorEngine.requiredMonthlySip(
                  targetAmount: _investmentAmount,
                  years: years,
                  annualReturnPercent: annualReturn,
                )
              : monthlyAmount;
          regularProjection = CalculatorEngine.sip(
            monthlyInvestment: regularMonthlyAmount,
            years: years,
            annualReturnPercent: annualReturn,
          );
        }
        primaryLabel = _targetMode ? 'Required monthly SIP' : 'Maturity value';
      }
    } on RangeError {
      return _CalculatorPanel(
        title: 'Projection',
        child: const Text('Enter values within the available ranges.'),
      );
    }

    final corpus = goalProjection?.estimatedCorpus ?? projection!.corpus;
    final invested = goalProjection == null
        ? projection!.invested
        : goalProjection.existingSavings +
              goalProjection.investedThroughRequiredSip;
    final gains = math.max(0.0, corpus - invested);
    final points = goalProjection?.points ?? projection!.points;
    final comparisonPoints = regularProjection?.points;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: EdgeInsets.all(isMobile ? 18 : 22),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: AppColors.heroGradient,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                primaryLabel.toUpperCase(),
                style: TextStyle(
                  color: AppColors.heroAccent,
                  letterSpacing: 1,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: _verticalSpace(context, 8)),
              Text(
                formatInr(
                  goalProjection != null
                      ? goalProjection.futureAmount
                      : _targetMode
                      ? monthlyAmount
                      : corpus,
                ),
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: Colors.white,
                  height: isMobile ? 1.1 : null,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (goalProjection != null) ...[
                SizedBox(height: _verticalSpace(context, 8)),
                Text(
                  'Monthly SIP needed: ${formatInr(goalProjection.requiredMonthlySip)}',
                  style: const TextStyle(color: Colors.white),
                ),
              ],
              if (_isSip && !_targetMode) ...[
                SizedBox(height: _verticalSpace(context, 8)),
                Text(
                  'Monthly SIP: ${formatInr(monthlyAmount)}',
                  style: const TextStyle(color: Colors.white),
                ),
              ],
              SizedBox(height: _verticalSpace(context, 8)),
              Text(
                'Illustration for $years years at ${annualReturn.toStringAsFixed(1)}% assumed annual return',
                style: TextStyle(color: AppColors.heroMuted),
              ),
            ],
          ),
        ),
        SizedBox(height: _verticalSpace(context, 14)),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            _metric('Invested', formatInr(invested), AppColors.navy),
            _metric('Estimated gains', formatInr(gains), AppColors.gain),
            _metric('Projected corpus', formatInr(corpus), AppColors.info),
          ],
        ),
        SizedBox(height: _verticalSpace(context, 14)),
        _CalculatorPanel(
          title: 'Investment vs estimated returns',
          child: Row(
            children: [
              SizedBox(
                height: isMobile ? 112 : 130,
                width: isMobile ? 112 : 130,
                child: CustomPaint(
                  painter: _BreakdownPainter(
                    invested: invested,
                    returns: gains,
                  ),
                  child: Center(
                    child: Text(
                      'ESTIMATE',
                      style: TextStyle(
                        color: AppColors.navy,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(width: _verticalSpace(context, 14)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _keyValue('Invested', formatInr(invested)),
                    _keyValue('Estimated returns', formatInr(gains)),
                    _keyValue('Projected corpus', formatInr(corpus)),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (goalProjection != null) ...[
          SizedBox(height: _verticalSpace(context, 14)),
          _CalculatorPanel(
            title: 'Goal funding plan',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _keyValue(
                  'Goal amount in today’s value',
                  formatInr(goalProjection.todayAmount),
                ),
                _keyValue(
                  'Future cost after inflation',
                  formatInr(goalProjection.futureAmount),
                ),
                _keyValue(
                  'Required total monthly SIP',
                  formatInr(goalProjection.requiredMonthlySip),
                ),
                _keyValue(
                  'Estimated final corpus',
                  formatInr(goalProjection.estimatedCorpus),
                ),
              ],
            ),
          ),
        ],
        if (!_isGoal) ...[
          SizedBox(height: _verticalSpace(context, 14)),
          _CalculatorPanel(
            title: 'Projected growth',
            trailing: comparisonPoints == null
                ? null
                : const Text('Step-up vs regular'),
            child: Column(
              children: [
                SizedBox(
                  height: isMobile ? 190 : 210,
                  width: double.infinity,
                  child: CustomPaint(
                    painter: _ProjectionPainter(
                      points: points,
                      comparisonPoints: comparisonPoints,
                    ),
                    child: const SizedBox.expand(),
                  ),
                ),
                SizedBox(height: _verticalSpace(context, 8)),
                const _ChartLegend(),
              ],
            ),
          ),
          SizedBox(height: _verticalSpace(context, 14)),
          _CalculatorPanel(
            title: 'Year-wise illustration',
            child: Column(
              children: [
                const _ProjectionRow(
                  year: 'Year',
                  invested: 'Invested',
                  corpus: 'Projected value',
                  header: true,
                ),
                for (final point in _displayPoints(points))
                  _ProjectionRow(
                    year: '${point.year}',
                    invested: formatInr(point.invested),
                    corpus: formatInr(point.corpus),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  List<ProjectionPoint> _displayPoints(List<ProjectionPoint> points) {
    if (points.length <= 8) return points;
    final sampled = <ProjectionPoint>[];
    for (var index = 0; index < 6; index++) {
      sampled.add(points[(index * (points.length - 1) / 5).round()]);
    }
    if (sampled.last.year != points.last.year) sampled.add(points.last);
    return sampled;
  }

  Widget _metric(String label, String value, Color accent) => SizedBox(
    width: 160,
    child: Container(
      padding: EdgeInsets.all(
        AppTheme.isMobileWidth(MediaQuery.sizeOf(context).width) ? 12 : 14,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: accent.withValues(alpha: .18)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodySmall),
          SizedBox(height: _verticalSpace(context, 5)),
          Text(
            value,
            style: TextStyle(
              color: accent,
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
          ),
        ],
      ),
    ),
  );

  Widget _keyValue(String label, String value) => Padding(
    padding: EdgeInsets.symmetric(vertical: _verticalSpace(context, 5)),
    child: Row(
      children: [
        Expanded(child: Text(label)),
        const SizedBox(width: 8),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
      ],
    ),
  );
}

class _CalculatorPanel extends StatelessWidget {
  const _CalculatorPanel({
    required this.title,
    required this.child,
    this.trailing,
    this.padding,
  });

  final String? title;
  final Widget child;
  final Widget? trailing;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) => Container(
    padding:
        padding ??
        EdgeInsets.all(
          AppTheme.isMobileWidth(MediaQuery.sizeOf(context).width) ? 14 : 18,
        ),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      border: Border.all(color: AppColors.border),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null) ...[
          Row(
            children: [
              Expanded(
                child: Text(
                  title!,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              if (trailing != null) ...[const SizedBox(width: 8), trailing!],
            ],
          ),
          SizedBox(
            height: AppTheme.isMobileWidth(MediaQuery.sizeOf(context).width)
                ? 11
                : 14,
          ),
        ],
        child,
      ],
    ),
  );
}

class _ProjectionRow extends StatelessWidget {
  const _ProjectionRow({
    required this.year,
    required this.invested,
    required this.corpus,
    this.header = false,
  });

  final String year;
  final String invested;
  final String corpus;
  final bool header;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 8),
    decoration: BoxDecoration(
      border: Border(
        bottom: BorderSide(color: AppColors.border.withValues(alpha: .8)),
      ),
    ),
    child: Row(
      children: [
        Expanded(flex: 1, child: Text(year, style: _style(context))),
        Expanded(
          flex: 2,
          child: Text(
            invested,
            textAlign: TextAlign.end,
            style: _style(context),
          ),
        ),
        Expanded(
          flex: 2,
          child: Text(corpus, textAlign: TextAlign.end, style: _style(context)),
        ),
      ],
    ),
  );

  TextStyle? _style(BuildContext context) => header
      ? Theme.of(context).textTheme.labelSmall?.copyWith(
          fontWeight: FontWeight.w700,
          color: AppColors.secondaryText,
        )
      : Theme.of(context).textTheme.bodySmall;
}

class _ChartLegend extends StatelessWidget {
  const _ChartLegend();

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 16,
    runSpacing: 8,
    children: [
      _LegendDot(color: AppColors.blue, label: 'Projected value'),
      _LegendDot(color: AppColors.navy, label: 'Invested amount'),
      _LegendDot(color: AppColors.teal, label: 'Regular SIP comparison'),
    ],
  );
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 9,
        height: 9,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      const SizedBox(width: 6),
      Text(label, style: Theme.of(context).textTheme.bodySmall),
    ],
  );
}

class _ProjectionPainter extends CustomPainter {
  const _ProjectionPainter({required this.points, this.comparisonPoints});

  final List<ProjectionPoint> points;
  final List<ProjectionPoint>? comparisonPoints;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;
    const horizontalPadding = 12.0;
    const verticalPadding = 10.0;
    final chartSize = Size(
      size.width - horizontalPadding * 2,
      size.height - verticalPadding * 2,
    );
    final maxValue = [
      ...points.map((point) => point.corpus),
      ...points.map((point) => point.invested),
      ...?comparisonPoints?.map((point) => point.corpus),
    ].fold<double>(0, math.max);
    if (maxValue <= 0) return;

    final grid = Paint()
      ..color = AppColors.border
      ..strokeWidth = 1;
    for (var row = 0; row <= 3; row++) {
      final y = verticalPadding + chartSize.height * row / 3;
      canvas.drawLine(
        Offset(horizontalPadding, y),
        Offset(size.width - horizontalPadding, y),
        grid,
      );
    }

    List<Offset> positions(
      List<ProjectionPoint> values,
      double Function(ProjectionPoint) select,
    ) => [
      for (var index = 0; index < values.length; index++)
        Offset(
          horizontalPadding +
              (values.length == 1
                  ? chartSize.width
                  : chartSize.width * index / (values.length - 1)),
          verticalPadding +
              chartSize.height * (1 - select(values[index]) / maxValue),
        ),
    ];

    void drawLine(List<Offset> values, Color color, {bool dashed = false}) {
      final paint = Paint()
        ..color = color
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;
      final path = Path()..moveTo(values.first.dx, values.first.dy);
      for (final point in values.skip(1)) {
        path.lineTo(point.dx, point.dy);
      }
      if (!dashed) {
        canvas.drawPath(path, paint);
      } else {
        for (var index = 1; index < values.length; index++) {
          if (index.isEven) {
            canvas.drawLine(values[index - 1], values[index], paint);
          }
        }
      }
      for (final point in values) {
        canvas.drawCircle(point, 2.5, Paint()..color = color);
      }
    }

    if (comparisonPoints != null && comparisonPoints!.isNotEmpty) {
      drawLine(
        positions(comparisonPoints!, (point) => point.corpus),
        AppColors.teal,
        dashed: true,
      );
    }
    drawLine(positions(points, (point) => point.invested), AppColors.navy);
    drawLine(positions(points, (point) => point.corpus), AppColors.blue);
  }

  @override
  bool shouldRepaint(covariant _ProjectionPainter oldDelegate) =>
      oldDelegate.points != points ||
      oldDelegate.comparisonPoints != comparisonPoints;
}

class _BreakdownPainter extends CustomPainter {
  const _BreakdownPainter({required this.invested, required this.returns});

  final double invested;
  final double returns;

  @override
  void paint(Canvas canvas, Size size) {
    final total = invested + returns;
    if (total <= 0) return;
    final side = math.min(size.width, size.height) * .92;
    final rect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: side,
      height: side,
    );
    final base = Paint()
      ..color = AppColors.navy
      ..style = PaintingStyle.stroke
      ..strokeWidth = side * .2;
    canvas.drawArc(rect, -math.pi / 2, math.pi * 2, false, base);
    final rate = returns / total;
    if (rate > 0) {
      canvas.drawArc(
        rect,
        -math.pi / 2,
        math.pi * 2 * rate,
        false,
        Paint()
          ..color = AppColors.blue
          ..style = PaintingStyle.stroke
          ..strokeWidth = side * .2,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BreakdownPainter oldDelegate) =>
      oldDelegate.invested != invested || oldDelegate.returns != returns;
}

class _ExactDisclaimer extends StatelessWidget {
  const _ExactDisclaimer();

  @override
  Widget build(BuildContext context) {
    final isMobile = AppTheme.isMobileWidth(MediaQuery.sizeOf(context).width);
    return Container(
      padding: EdgeInsets.all(isMobile ? 12 : 14),
      decoration: BoxDecoration(
        color: AppColors.warningSurface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.warningBorder),
      ),
      child: Text(
        'These calculations are illustrative estimates based on the assumptions entered. Actual mutual fund returns are market-linked and may be higher or lower. Past performance does not guarantee future returns. Mutual fund investments are subject to market risks. Please read all scheme-related documents carefully.',
        style: Theme.of(
          context,
        ).textTheme.bodySmall?.copyWith(height: isMobile ? 1.35 : 1.4),
      ),
    );
  }
}
