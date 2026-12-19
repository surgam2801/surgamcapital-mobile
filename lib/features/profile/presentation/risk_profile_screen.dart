import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_async_view.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_financial_widgets.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../l10n/l10n.dart';
import '../data/profile_repository.dart';
import '../domain/risk_profile.dart';

/// The risk questionnaire, or its result once it has been answered.
class RiskProfileScreen extends ConsumerStatefulWidget {
  const RiskProfileScreen({super.key});

  @override
  ConsumerState<RiskProfileScreen> createState() => _RiskProfileScreenState();
}

class _RiskProfileScreenState extends ConsumerState<RiskProfileScreen> {
  final _scroll = ScrollController();
  bool _answering = false;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Switches between the questions and the result, starting at the top.
  void _show({required bool questions}) {
    setState(() => _answering = questions);
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.l10n.riskProfile)),
    body: AppAdaptiveBody(
      selectedTab: AppTab.profile,
      child: ListView(
        controller: _scroll,
        padding: const EdgeInsets.all(16),
        children: [
          AppAsyncView(
            value: ref.watch(riskProfileProvider),
            onRetry: () => ref.invalidate(riskProfileProvider),
            builder: (profile) => profile == null || _answering
                ? _Questionnaire(
                    onSaved: () => _show(questions: false),
                    onCancel: profile == null
                        ? null
                        : () => _show(questions: false),
                  )
                : _Result(profile, onRetake: () => _show(questions: true)),
          ),
        ],
      ),
    ),
  );
}

/// A question: the API's name for it, its text, and four answers. Their
/// order matters, because the API scores them 1 to 4.
typedef _Question = (String id, String text, List<String> answers);

List<_Question> _capacityQuestions(AppLocalizations l10n) => [
  (
    'age',
    l10n.riskAge,
    [l10n.riskAge1, l10n.riskAge2, l10n.riskAge3, l10n.riskAge4],
  ),
  (
    'incomeStability',
    l10n.riskIncome,
    [l10n.riskIncome1, l10n.riskIncome2, l10n.riskIncome3, l10n.riskIncome4],
  ),
  (
    'dependants',
    l10n.riskDependants,
    [
      l10n.riskDependants1,
      l10n.riskDependants2,
      l10n.riskDependants3,
      l10n.riskDependants4,
    ],
  ),
  (
    'emergencyFund',
    l10n.riskEmergency,
    [
      l10n.riskEmergency1,
      l10n.riskEmergency2,
      l10n.riskEmergency3,
      l10n.riskEmergency4,
    ],
  ),
  (
    'emiShare',
    l10n.riskEmi,
    [l10n.riskOver50, '30–50%', '10–30%', l10n.riskUnder10],
  ),
  (
    'netWorthShare',
    l10n.riskNetWorth,
    [l10n.riskOver50, '25–50%', '10–25%', l10n.riskUnder10],
  ),
];

List<_Question> _toleranceQuestions(AppLocalizations l10n) => [
  (
    'experience',
    l10n.riskExperience,
    [
      l10n.riskExperience1,
      l10n.riskExperience2,
      l10n.riskExperience3,
      l10n.riskExperience4,
    ],
  ),
  (
    'marketFall',
    l10n.riskFall,
    [l10n.riskFall1, l10n.riskFall2, l10n.riskFall3, l10n.riskFall4],
  ),
  (
    'tradeOff',
    l10n.riskTradeOff,
    [
      l10n.riskTradeOff1,
      l10n.riskTradeOff2,
      l10n.riskTradeOff3,
      l10n.riskTradeOff4,
    ],
  ),
  (
    'lossPeriod',
    l10n.riskLossPeriod,
    [
      l10n.riskLossPeriod1,
      l10n.riskLossPeriod2,
      l10n.riskLossPeriod3,
      l10n.riskLossPeriod4,
    ],
  ),
  (
    'objective',
    l10n.riskObjective,
    [
      l10n.riskObjective1,
      l10n.riskObjective2,
      l10n.riskObjective3,
      l10n.riskObjective4,
    ],
  ),
  (
    'swings',
    l10n.riskSwings,
    [l10n.riskSwings1, l10n.riskSwings2, l10n.riskSwings3, l10n.riskSwings4],
  ),
];

class _Questionnaire extends ConsumerStatefulWidget {
  const _Questionnaire({required this.onSaved, this.onCancel});

  final VoidCallback onSaved;

  /// Returns to the saved profile; null when there is none.
  final VoidCallback? onCancel;

  @override
  ConsumerState<_Questionnaire> createState() => _QuestionnaireState();
}

class _QuestionnaireState extends ConsumerState<_Questionnaire> {
  final _answers = <String, int>{};
  final _cards = <String, GlobalKey>{};
  bool _checked = false;
  bool _busy = false;
  String? _error;

  Future<void> _save(List<_Question> questions) async {
    final missing = questions
        .where((question) => !_answers.containsKey(question.$1))
        .firstOrNull;
    if (missing != null) {
      setState(() {
        _checked = true;
        _error = context.l10n.riskAnswerAll;
      });
      await Scrollable.ensureVisible(
        _cards[missing.$1]!.currentContext!,
        duration: const Duration(milliseconds: 250),
      );
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(profileRepositoryProvider).saveRiskProfile(_answers);
      ref.invalidate(riskProfileProvider);
      await ref.read(riskProfileProvider.future);
      if (mounted) widget.onSaved();
    } catch (error) {
      if (mounted) setState(() => _error = errorMessage(context, error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final capacity = _capacityQuestions(l10n);
    final tolerance = _toleranceQuestions(l10n);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.riskProfileIntro),
        for (final (title, questions) in [
          (l10n.riskCapacitySection, capacity),
          (l10n.riskToleranceSection, tolerance),
        ]) ...[
          const SizedBox(height: 16),
          AppSectionHeading(title: title),
          for (final question in questions) _card(question),
        ],
        if (_error != null) ...[
          const SizedBox(height: 8),
          Text(_error!, style: TextStyle(color: AppColors.error)),
        ],
        const SizedBox(height: 12),
        PrimaryButton(
          key: const ValueKey('risk-save'),
          label: l10n.riskSeeProfile,
          loading: _busy,
          onPressed: () => _save([...capacity, ...tolerance]),
        ),
        if (widget.onCancel != null)
          TextButton(
            onPressed: _busy ? null : widget.onCancel,
            child: Text(l10n.riskKeepProfile),
          ),
      ],
    );
  }

  Widget _card(_Question question) {
    final (id, text, answers) = question;
    return Card(
      key: _cards.putIfAbsent(id, GlobalKey.new),
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(text, style: Theme.of(context).textTheme.titleSmall),
            ),
            if (_checked && !_answers.containsKey(id))
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                child: Text(
                  context.l10n.riskAnswerRequired,
                  style: TextStyle(color: AppColors.error),
                ),
              ),
            RadioGroup<int>(
              groupValue: _answers[id],
              onChanged: (score) => setState(() {
                _answers[id] = score!;
                _error = null;
              }),
              child: Column(
                children: [
                  for (final (index, answer) in answers.indexed)
                    RadioListTile<int>(
                      key: ValueKey('risk-$id-${index + 1}'),
                      dense: true,
                      enabled: !_busy,
                      value: index + 1,
                      title: Text(
                        answer,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Result extends StatelessWidget {
  const _Result(this.profile, {required this.onRetake});

  final RiskProfile profile;
  final VoidCallback onRetake;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (profile.expired) ...[
          Text(l10n.riskExpired, style: TextStyle(color: AppColors.warning)),
          const SizedBox(height: 12),
        ],
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.riskResult, style: theme.bodySmall),
                const SizedBox(height: 4),
                Text(
                  _tierLabel(l10n, profile.tier),
                  key: const ValueKey('risk-tier'),
                  style: theme.headlineSmall,
                ),
                const SizedBox(height: 4),
                Text(l10n.riskResultNote),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        AppRecordCard([
          AppRecordRow(
            title: l10n.riskCapacity,
            subtitle: l10n.riskCapacityNote,
            amount: _tierLabel(l10n, profile.capacity),
          ),
          AppRecordRow(
            title: l10n.riskTolerance,
            subtitle: l10n.riskToleranceNote,
            amount: _tierLabel(l10n, profile.tolerance),
          ),
          AppFactRow(l10n.riskValidUntil, formatDate(profile.validUntil)),
        ]),
        const SizedBox(height: 16),
        AppSectionHeading(
          title: l10n.riskModelPortfolios,
          subtitle: l10n.riskModelPortfoliosNote,
        ),
        if (profile.goals.isEmpty)
          Card(
            child: AppMessageState(
              icon: Icons.flag_outlined,
              message: l10n.riskNoGoals,
            ),
          )
        else
          AppRecordCard([
            for (final goal in profile.goals)
              AppRecordRow(
                title: goal.goalName,
                subtitle: l10n.riskYearsLeft(goal.years),
                amount: _portfolioLabel(l10n, goal.portfolio),
              ),
          ]),
        const SizedBox(height: 12),
        Text(
          l10n.riskApprovalNote,
          style: TextStyle(color: AppColors.secondaryText),
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          key: const ValueKey('risk-retake'),
          onPressed: onRetake,
          child: Text(l10n.riskRetake),
        ),
      ],
    );
  }
}

String _tierLabel(AppLocalizations l10n, RiskTier tier) => switch (tier) {
  RiskTier.conservative => l10n.riskConservative,
  RiskTier.moderate => l10n.riskModerate,
  RiskTier.moderatelyAggressive => l10n.riskModeratelyAggressive,
  RiskTier.aggressive => l10n.riskAggressive,
};

String _portfolioLabel(AppLocalizations l10n, ModelPortfolio portfolio) =>
    switch (portfolio) {
      ModelPortfolio.shortTermGoal => l10n.riskPortfolioShortTerm,
      ModelPortfolio.retiree => l10n.riskPortfolioRetiree,
      ModelPortfolio.growthLite => l10n.riskPortfolioGrowthLite,
      ModelPortfolio.growth => l10n.riskPortfolioGrowth,
    };
