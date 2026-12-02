import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_shell.dart';
import '../../authentication/application/auth_state.dart';
import '../../invest/data/invest_repository.dart';
import '../../invest/domain/invest_order.dart';
import '../../invest/presentation/invest_screen.dart';
import '../data/goal_repository.dart';
import '../domain/investment_goal.dart';

/// "Your goals" heading with a row of goal cards. Hidden when there are none.
class YourGoalsSection extends ConsumerWidget {
  const YourGoalsSection({super.key, this.showSeeAll = true});

  /// Adds a "See all" link to the goals page.
  final bool showSeeAll;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goals = ref.watch(authenticatedProvider)
        ? ref.watch(goalsProvider).value ?? const []
        : const <InvestmentGoal>[];
    if (goals.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeading(
          title: 'Your goals',
          trailing: showSeeAll
              ? TextButton(
                  onPressed: () => context.go(AppRoutes.calculators),
                  child: const Text('See all'),
                )
              : null,
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final goal in goals) ...[
                _GoalCard(
                  goal: goal,
                  onTap: () => _investFor(context, ref, goal),
                ),
                const SizedBox(width: 10),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

Future<void> _investFor(
  BuildContext context,
  WidgetRef ref,
  InvestmentGoal goal,
) async {
  final lines = await ref.read(investRepositoryProvider).goalPlan(goal.id);
  if (!context.mounted) return;
  await startInvesting(
    context,
    ref,
    InvestRequest(
      mode: InvestMode.sip,
      lines: lines,
      amount: goal.onTrack ? goal.requiredMonthlySip : goal.monthlyShortfall,
      goalId: goal.id,
    ),
  );
}

class _GoalCard extends StatelessWidget {
  const _GoalCard({required this.goal, required this.onTap});

  final InvestmentGoal goal;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final status = goal.onTrack
        ? '${goal.targetYear} · on track'
        : '${goal.targetYear} · add ${formatInr(goal.monthlyShortfall)}/mo';
    return SizedBox(
      width: 178,
      child: Card(
        child: InkWell(
          key: ValueKey('goal-card-${goal.id}'),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  goal.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  status,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: goal.onTrack
                        ? AppColors.secondaryText
                        : AppColors.warning,
                    fontWeight: goal.onTrack ? null : FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: goal.progress,
                    color: goal.onTrack ? AppColors.blue : AppColors.warning,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  '${(goal.progress * 100).round()}% of '
                  '${formatInrShort(goal.targetAmount)}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
