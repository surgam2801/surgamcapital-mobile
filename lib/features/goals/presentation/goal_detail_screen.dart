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
/// action (behind plan, or SIP not started) offers to invest.
class GoalDetailScreen extends ConsumerStatefulWidget {
  const GoalDetailScreen({super.key, required this.goalId});

  final String goalId;

  @override
  ConsumerState<GoalDetailScreen> createState() => _GoalDetailScreenState();
}

class _GoalDetailScreenState extends ConsumerState<GoalDetailScreen> {
  /// The goal's fund plan, fetched once and again only on retry.
  late Future<List<InvestLine>> _plan = _loadPlan();

  Future<List<InvestLine>> _loadPlan() =>
      ref.read(investRepositoryProvider).goalPlan(widget.goalId);

  @override
  void didUpdateWidget(covariant GoalDetailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.goalId != widget.goalId) _plan = _loadPlan();
  }

  @override
  Widget build(BuildContext context) {
    final goals = ref.watch(goalsProvider);
    final goal = goals.value
        ?.where((goal) => goal.id == widget.goalId)
        .firstOrNull;
    return Scaffold(
      appBar: AppBar(title: Text(goal?.name ?? 'Goal')),
      body: AppAdaptiveBody(
        contentMaxWidth: 720,
        selectedTab: AppTab.portfolio,
        bottomAction: goal == null || goal.onTrack || lines.isEmpty
            ? null
            : _investBar(context, goal),
        child: goal == null
            ? Center(
                child: goals.isLoading
                    ? const CircularProgressIndicator()
                    : Text(context.l10n.goalNotFound),
              )
            : _details(context, goal),
      ),
    );
  }

  Widget _details(BuildContext context, InvestmentGoal goal) {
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
        FutureBuilder<List<InvestLine>>(
          future: _plan,
          builder: (context, snapshot) => switch (snapshot) {
            AsyncSnapshot(connectionState: ConnectionState.waiting) =>
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator.adaptive()),
              ),
            AsyncSnapshot(hasError: true) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      "We couldn't load this goal's funds.",
                      style: TextStyle(color: AppColors.secondaryText),
                    ),
                  ),
                  TextButton(
                    onPressed: () => setState(() => _plan = _loadPlan()),
                    child: const Text('Try again'),
                  ),
                ],
              ),
            ),
            _ => AppRecordCard([
              for (final line in snapshot.data ?? const <InvestLine>[])
                AppRecordRow(
                  title: line.schemeName,
                  subtitle: l10n.goalShareOfSip(
                    line.assetClass,
                    (line.share * 100).round(),
                  ),
                  amount: started
                      ? l10n.perMonth(formatInr(goal.monthlySip * line.share))
                      : '—',
                ),
            ]),
          },
        ),
      ],
    );
  }

  /// Shown only when the goal needs more money each month.
  Widget _investBar(BuildContext context, InvestmentGoal goal) => SafeArea(
    top: false,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: ElevatedButton(
        key: const ValueKey('goal-invest'),
        onPressed: () async {
          final List<InvestLine> lines;
          try {
            lines = await _plan;
          } catch (_) {
            if (!context.mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  "We couldn't load this goal's funds. Please try again.",
                ),
              ),
            );
            setState(() => _plan = _loadPlan());
            return;
          }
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
              ? context.l10n.goalAddToStayOnTrack(
                  formatInr(goal.monthlyShortfall),
                )
              : context.l10n.goalStartSip(formatInr(goal.monthlyShortfall)),
        ),
      ),
    ),
  );
}
