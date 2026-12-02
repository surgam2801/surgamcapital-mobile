import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_financial_widgets.dart';
import '../../../core/widgets/app_shell.dart';
import '../../invest/data/invest_repository.dart';
import '../../invest/domain/invest_order.dart';
import '../../invest/presentation/invest_screen.dart';
import '../data/goal_repository.dart';
import '../domain/investment_goal.dart';

/// How a goal is doing and the funds behind it. Only a goal that needs
/// action (behind plan, or SIP not started) offers to invest.
class GoalDetailScreen extends ConsumerWidget {
  const GoalDetailScreen({super.key, required this.goalId});

  final String goalId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goals = ref.watch(goalsProvider);
    final goal = goals.value?.where((goal) => goal.id == goalId).firstOrNull;
    return Scaffold(
      appBar: AppBar(title: Text(goal?.name ?? 'Goal')),
      body: AppAdaptiveBody(
        selectedTab: AppTab.portfolio,
        bottomAction: goal == null || goal.onTrack
            ? null
            : _investBar(context, ref, goal),
        child: goal == null
            ? Center(
                child: goals.isLoading
                    ? const CircularProgressIndicator()
                    : const Text('This goal could not be found.'),
              )
            : _details(context, ref, goal),
      ),
    );
  }

  Widget _details(BuildContext context, WidgetRef ref, InvestmentGoal goal) {
    final started = goal.monthlySip > 0;
    final (status, tone) = !started
        ? ('SIP not started', AppStatusTone.warning)
        : goal.onTrack
        ? ('On track', AppStatusTone.success)
        : (
            'Behind by ${formatInr(goal.monthlyShortfall)}/mo',
            AppStatusTone.warning,
          );
    final yearsLeft = goal.targetYear - DateTime.now().year;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        AppSummaryStrip([
          ('Target', formatInrShort(goal.targetAmount)),
          ('Saved', formatInrShort(goal.savedAmount)),
          ('Progress', '${(goal.progress * 100).round()}%'),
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
                        'By ${goal.targetYear} · '
                        '${yearsLeft <= 0 ? 'due now' : '$yearsLeft years left'}',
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
            'Monthly SIP',
            started ? '${formatInr(goal.monthlySip)}/mo' : 'Not started',
          ),
          AppFactRow('SIP needed', '${formatInr(goal.requiredMonthlySip)}/mo'),
          AppFactRow('Target amount', formatInr(goal.targetAmount)),
          AppFactRow('Saved so far', formatInr(goal.savedAmount)),
        ]),
        const SizedBox(height: 16),
        const AppSectionHeading(title: 'Funds for this goal'),
        FutureBuilder<List<InvestLine>>(
          future: ref.read(investRepositoryProvider).goalPlan(goal.id),
          builder: (context, snapshot) => AppRecordCard([
            for (final line in snapshot.data ?? const <InvestLine>[])
              AppRecordRow(
                title: line.schemeName,
                subtitle:
                    '${line.assetClass} · ${(line.share * 100).round()}% of SIP',
                amount: started
                    ? '${formatInr(goal.monthlySip * line.share)}/mo'
                    : '—',
              ),
          ]),
        ),
      ],
    );
  }

  /// Shown only when the goal needs more money each month.
  Widget _investBar(
    BuildContext context,
    WidgetRef ref,
    InvestmentGoal goal,
  ) => SafeArea(
    top: false,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: ElevatedButton(
        key: const ValueKey('goal-invest'),
        onPressed: () async {
          final lines = await ref
              .read(investRepositoryProvider)
              .goalPlan(goal.id);
          if (!context.mounted) return;
          await startInvesting(
            context,
            ref,
            InvestRequest(
              mode: InvestMode.sip,
              lines: lines,
              amount: goal.monthlyShortfall,
              goalId: goal.id,
            ),
          );
        },
        child: Text(
          goal.monthlySip > 0
              ? 'Add ${formatInr(goal.monthlyShortfall)}/mo to stay on track'
              : 'Start SIP · ${formatInr(goal.monthlyShortfall)}/mo',
        ),
      ),
    ),
  );
}
