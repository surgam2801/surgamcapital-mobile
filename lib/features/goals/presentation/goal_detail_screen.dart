import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_async_view.dart';
import '../../../core/widgets/app_financial_widgets.dart';
import '../../../core/widgets/app_shell.dart';
import '../../invest/data/invest_repository.dart';
import '../../invest/domain/invest_order.dart';
import '../../invest/presentation/invest_screen.dart';
import '../../../l10n/l10n.dart';
import '../data/goal_repository.dart';
import '../domain/investment_goal.dart';

/// How a goal is doing and the funds behind it. Only a goal that needs
/// action (behind plan, or SIP not started) and has a plan offers to invest.
class GoalDetailScreen extends ConsumerWidget {
  const GoalDetailScreen({super.key, required this.goalId});

  final String goalId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goals = ref.watch(goalsProvider);
    final goal = goals.value?.where((goal) => goal.id == goalId).firstOrNull;
    final plan = ref.watch(goalPlanProvider(goalId));
    final lines = plan.value ?? const <InvestLine>[];
    return Scaffold(
      appBar: AppBar(title: Text(goal?.name ?? 'Goal')),
      body: AppAdaptiveBody(
        selectedTab: AppTab.portfolio,
        bottomAction: goal == null || goal.onTrack || lines.isEmpty
            ? null
            : _investBar(context, ref, goal, lines),
        child: AppAsyncView(
          value: goals,
          onRetry: () => ref.invalidate(goalsProvider),
          builder: (_) => goal == null
              ? AppMessageState(message: context.l10n.goalNotFound)
              : _details(context, ref, goal, plan),
        ),
      ),
    );
  }

  Widget _details(
    BuildContext context,
    WidgetRef ref,
    InvestmentGoal goal,
    AsyncValue<List<InvestLine>> plan,
  ) {
    final l10n = context.l10n;
    final started = goal.monthlySip > 0;
    final (status, tone) = !started
        ? (l10n.goalSipNotStarted, AppStatusTone.warning)
        : goal.onTrack
        ? (l10n.goalStatusOnTrack, AppStatusTone.success)
        : (
            l10n.goalBehindBy(formatInr(goal.monthlyShortfall)),
            AppStatusTone.warning,
          );
    final yearsLeft = goal.targetYear - DateTime.now().year;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        AppSummaryStrip([
          (l10n.goalTarget, formatInrShort(goal.targetAmount)),
          (l10n.goalSaved, formatInrShort(goal.savedAmount)),
          (l10n.goalProgressLabel, '${(goal.progress * 100).round()}%'),
        ]),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        yearsLeft <= 0
                            ? l10n.goalDueNow('${goal.targetYear}')
                            : l10n.goalByYear('${goal.targetYear}', yearsLeft),
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    ),
                    AppStatusBadge(label: status, tone: tone),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: goal.progress,
                    color: goal.onTrack ? AppColors.blue : AppColors.warning,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        AppRecordCard([
          AppFactRow(
            l10n.monthlySip,
            started
                ? l10n.perMonth(formatInr(goal.monthlySip))
                : l10n.goalNotStarted,
          ),
          AppFactRow(
            l10n.goalSipNeeded,
            l10n.perMonth(formatInr(goal.requiredMonthlySip)),
          ),
          AppFactRow(l10n.goalTargetAmount, formatInr(goal.targetAmount)),
          AppFactRow(l10n.goalSavedSoFar, formatInr(goal.savedAmount)),
        ]),
        const SizedBox(height: 16),
        AppSectionHeading(title: l10n.goalFunds),
        AppAsyncView(
          value: plan,
          onRetry: () => ref.invalidate(goalPlanProvider(goal.id)),
          builder: (lines) => lines.isEmpty
              ? AppMessageState(message: l10n.goalPlanEmpty)
              : AppRecordCard([
                  for (final line in lines)
                    AppRecordRow(
                      title: line.schemeName,
                      subtitle: l10n.goalShareOfSip(
                        line.assetClass,
                        (line.share * 100).round(),
                      ),
                      amount: started
                          ? l10n.perMonth(
                              formatInr(goal.monthlySip * line.share),
                            )
                          : '—',
                    ),
                ]),
        ),
      ],
    );
  }

  /// Shown only when the goal needs more money each month and the advisor
  /// has set the funds for it.
  Widget _investBar(
    BuildContext context,
    WidgetRef ref,
    InvestmentGoal goal,
    List<InvestLine> lines,
  ) => SafeArea(
    top: false,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: ElevatedButton(
        key: const ValueKey('goal-invest'),
        onPressed: () => startInvesting(
          context,
          ref,
          InvestRequest(
            mode: InvestMode.sip,
            lines: lines,
            amount: goal.monthlyShortfall,
            goalId: goal.id,
          ),
        ),
        child: Text(
          goal.monthlySip > 0
              ? context.l10n.goalAddToStayOnTrack(
                  formatInr(goal.monthlyShortfall),
                )
              : context.l10n.goalStartSip(formatInr(goal.monthlyShortfall)),
        ),
      ),
    ),
  );
}
