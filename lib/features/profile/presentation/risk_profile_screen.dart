import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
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

class _Questionnaire extends ConsumerWidget {
  const _Questionnaire({required this.onSaved, this.onCancel});

  final VoidCallback onSaved;

  /// Returns to the saved profile; null when there is none.
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context, WidgetRef ref) => AppAsyncView(
    value: ref.watch(riskQuestionnaireProvider),
    onRetry: () => ref.invalidate(riskQuestionnaireProvider),
    builder: (questionnaire) => _Answers(
      // New questions start a fresh set of answers.
      key: ValueKey(questionnaire.version),
      questionnaire: questionnaire,
      onSaved: onSaved,
      onCancel: onCancel,
    ),
  );
}

/// The questions come from the API, so the advisory team can change them
/// without a new app release.
class _Answers extends ConsumerStatefulWidget {
  const _Answers({
    super.key,
    required this.questionnaire,
    required this.onSaved,
    this.onCancel,
  });

  final RiskQuestionnaire questionnaire;
  final VoidCallback onSaved;
  final VoidCallback? onCancel;

  @override
  ConsumerState<_Answers> createState() => _AnswersState();
}

class _AnswersState extends ConsumerState<_Answers> {
  final _answers = <String, int>{};
  final _cards = <String, GlobalKey>{};
  bool _checked = false;
  bool _busy = false;
  String? _error;

  Future<void> _save() async {
    final questionnaire = widget.questionnaire;
    final missing = questionnaire.all
        .where((question) => !_answers.containsKey(question.code))
        .firstOrNull;
    if (missing != null) {
      setState(() {
        _checked = true;
        _error = context.l10n.riskAnswerAll;
      });
      await Scrollable.ensureVisible(
        _cards[missing.code]!.currentContext!,
        duration: const Duration(milliseconds: 250),
      );
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(profileRepositoryProvider)
          .saveRiskProfile(questionnaire.version, _answers);
      ref.invalidate(riskProfileProvider);
      await ref.read(riskProfileProvider.future);
      if (mounted) widget.onSaved();
    } on AppException catch (error) {
      if (!mounted) return;
      setState(() => _error = error.message);
      // The questions changed while they were being answered: load the new ones.
      if (error.code == 'QUESTIONNAIRE_CHANGED') {
        showMessage(context, error.message);
        ref.invalidate(riskQuestionnaireProvider);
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
    final questionnaire = widget.questionnaire;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.riskProfileIntro),
        for (final (title, questions) in [
          (l10n.riskCapacitySection, questionnaire.capacity),
          (l10n.riskToleranceSection, questionnaire.tolerance),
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
          onPressed: _save,
        ),
        if (widget.onCancel != null)
          TextButton(
            onPressed: _busy ? null : widget.onCancel,
            child: Text(l10n.riskKeepProfile),
          ),
      ],
    );
  }

  Widget _card(RiskQuestion question) {
    final id = question.code;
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
              child: Text(
                question.text,
                style: Theme.of(context).textTheme.titleSmall,
              ),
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
              onChanged: (number) => setState(() {
                _answers[id] = number!;
                _error = null;
              }),
              child: Column(
                children: [
                  for (final answer in question.answers)
                    RadioListTile<int>(
                      key: ValueKey('risk-$id-${answer.number}'),
                      dense: true,
                      enabled: !_busy,
                      value: answer.number,
                      title: Text(
                        answer.text,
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
