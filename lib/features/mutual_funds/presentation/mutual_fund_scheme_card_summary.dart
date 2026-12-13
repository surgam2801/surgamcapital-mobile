import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../domain/mutual_fund_scheme.dart';
import '../../../core/utils/formatters.dart';

class MutualFundSchemeCardSummary extends StatelessWidget {
  const MutualFundSchemeCardSummary({
    required this.scheme,
    this.trailingMetricAction,
    super.key,
  });

  final MutualFundScheme scheme;
  final Widget? trailingMetricAction;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                scheme.schemeName,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: textTheme.labelLarge?.copyWith(
                  color: AppColors.primaryText,
                  height: 1.1,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (scheme.corePick) ...[
              const SizedBox(width: 6),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.surfaceRaised,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 4,
                  ),
                  child: Text(
                    'Core Pick',
                    style: textTheme.labelSmall?.copyWith(
                      color: AppColors.success,
                      height: 1,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 3),
        Text(
          '${scheme.planLabel} · ${scheme.optionLabel} · ${scheme.riskLabel} risk',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: textTheme.labelSmall?.copyWith(
            color: AppColors.secondaryText,
            height: 1.1,
          ),
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: trailingMetricAction == null ? null : 44,
          child: Row(
            key: const ValueKey('scheme-card-metrics-row'),
            children: [
              Expanded(flex: 4, child: _metric('3Y', _returnFor('3Y'))),
              Expanded(flex: 4, child: _metric('5Y', _returnFor('5Y'))),
              Expanded(
                flex: 5,
                child: _metric('Expense', _percentage(scheme.expenseRatio)),
              ),
              Expanded(
                flex: 5,
                child: _metric(
                  'Min SIP',
                  scheme.minimumSip == null
                      ? '—'
                      : formatInr(scheme.minimumSip!),
                ),
              ),
              ?trailingMetricAction,
            ],
          ),
        ),
      ],
    );
  }

  Widget _metric(String label, String value) => Text.rich(
    TextSpan(
      children: [
        TextSpan(
          text: '$label ',
          style: TextStyle(
            color: AppColors.secondaryText,
            fontSize: 11,
            height: 1,
          ),
        ),
        TextSpan(
          text: value,
          style: TextStyle(
            color: AppColors.primaryText,
            fontSize: 11,
            height: 1,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    softWrap: false,
  );

  String _returnFor(String period) => _percentage(scheme.returnFor(period));

  String _percentage(double? value) =>
      value == null ? '—' : '${value.toStringAsFixed(1)}%';
}
