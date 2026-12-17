import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_async_view.dart';
import '../../../core/widgets/app_financial_widgets.dart';
import '../../../core/widgets/app_shell.dart';
import '../data/fund_review.dart';

/// The latest fund review: scores, filters and the proposed shelf. A staff
/// tool, so it is in English only and left out of release builds.
class FundScoringScreen extends ConsumerWidget {
  const FundScoringScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(
      title: const Text('Fund scoring'),
      actions: [
        IconButton(
          tooltip: 'Refresh',
          onPressed: () => ref.invalidate(fundReviewProvider),
          icon: const Icon(Icons.refresh_rounded),
        ),
      ],
    ),
    body: AppAdaptiveBody(
      selectedTab: AppTab.profile,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppAsyncView(
            value: ref.watch(fundReviewProvider),
            onRetry: () => ref.invalidate(fundReviewProvider),
            builder: (review) => review == null
                ? const AppMessageState(
                    icon: Icons.leaderboard_outlined,
                    message:
                        'No funds have been scored yet. Run "npm run shelf -- '
                        'score" in the API project, then refresh.',
                  )
                : _Review(review),
          ),
        ],
      ),
    ),
  );
}

class _Review extends StatefulWidget {
  const _Review(this.review);

  final FundReview review;

  @override
  State<_Review> createState() => _ReviewState();
}

class _ReviewState extends State<_Review> {
  // By name, because a newer review may hold other categories.
  String? _category;

  @override
  Widget build(BuildContext context) {
    final review = widget.review;
    // A live review has hundreds of funds, so one category is shown at a time.
    final category = review.categories.firstWhere(
      (c) => c.name == _category,
      orElse: () => review.categories.first,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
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
                        'Review ${review.id}',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    AppStatusBadge(
                      label: review.approved ? 'Approved' : 'Draft',
                      tone: review.approved
                          ? AppStatusTone.success
                          : AppStatusTone.warning,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${review.sourceName} · ${formatDateTime(review.scoredAt)}',
                  style: TextStyle(color: AppColors.secondaryText),
                ),
                const SizedBox(height: 4),
                Text(
                  review.approved
                      ? 'Signed off by ${review.approvedBy}, valid until '
                            '${review.validTo}.'
                      : 'Not signed off, so these funds must not be recommended '
                            'yet.',
                ),
              ],
            ),
          ),
        ),
        if (review.concerns.isNotEmpty) ...[
          const SizedBox(height: 12),
          Card(
            child: ExpansionTile(
              shape: const Border(),
              initiallyExpanded: !review.approved,
              leading: Icon(
                Icons.warning_amber_rounded,
                color: AppColors.warning,
              ),
              title: Text('Points to check (${review.concerns.length})'),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              expandedCrossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final concern in review.concerns)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(concern),
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          key: const ValueKey('fund-scoring-category'),
          initialValue: category.name,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Category'),
          items: [
            for (final c in review.categories)
              DropdownMenuItem(
                value: c.name,
                child: Text('${c.name} (${c.funds.length})'),
              ),
          ],
          onChanged: (name) => setState(() => _category = name),
        ),
        const SizedBox(height: 12),
        AppRecordCard([
          for (final fund in category.funds)
            _FundTile(fund, key: ValueKey('${category.name}/${fund.name}')),
        ]),
      ],
    );
  }
}

/// One fund; opens to show how the score was made.
class _FundTile extends StatelessWidget {
  const _FundTile(this.fund, {super.key});

  final ScoredFund fund;

  static String _number(double? value) => value?.toStringAsFixed(1) ?? '—';

  String get _status => [
    if (fund.failures.isNotEmpty) 'Fails: ${fund.failures.join('; ')}',
    if (fund.missing.isNotEmpty) 'No data: ${fund.missing.join(', ')}',
    if (fund.score != null && fund.coverage < 100)
      'Provisional: ${fund.coverage}% of the score has data',
    if (fund.rank != null)
      '${fund.onShelf ? 'On the shelf' : 'Passes'} · rank ${fund.rank}',
  ].join('\n');

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return ExpansionTile(
      shape: const Border(),
      leading: SizedBox(
        width: 44,
        child: Text(
          _number(fund.score),
          style: theme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: fund.onShelf ? AppColors.success : AppColors.secondaryText,
          ),
        ),
      ),
      title: Text(fund.name, style: theme.titleSmall),
      subtitle: Text(
        _status,
        style: theme.bodySmall?.copyWith(
          color: fund.onShelf ? AppColors.success : AppColors.secondaryText,
        ),
      ),
      childrenPadding: const EdgeInsets.only(bottom: 8),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
          child: Text(
            'Place in the category for each factor, from 0 to 100 (best), '
            'with its weight in the score. The fund\'s own number is in '
            'brackets.',
            style: theme.bodySmall,
          ),
        ),
        for (final factor in fund.factors)
          AppFactRow(
            '${factor.name[0].toUpperCase()}${factor.name.substring(1)} '
            '(${factor.weight}%)',
            factor.value == null
                ? 'No data'
                : '${_number(factor.percentile)} '
                      '(${factor.value!.toStringAsFixed(2)})',
          ),
      ],
    );
  }
}
