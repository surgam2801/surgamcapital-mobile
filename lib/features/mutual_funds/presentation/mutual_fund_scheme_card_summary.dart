import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/utils/formatters.dart';
import '../domain/mutual_fund_scheme.dart';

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
    final risk = scheme.sebiRiskLabel;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          scheme.schemeName,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: textTheme.labelLarge?.copyWith(
            color: AppColors.primaryText,
            height: 1.15,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpace.xs),
        Row(
          children: [
            Flexible(
              child: Text(
                '${scheme.planLabel} · ${scheme.optionLabel}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.labelSmall?.copyWith(
                  color: AppColors.secondaryText,
                  fontSize: 12,
                  height: 1.2,
                ),
              ),
            ),
            if (risk != null) ...[
              const SizedBox(width: AppSpace.sm),
              RiskChip(label: risk),
            ],
          ],
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: trailingMetricAction == null ? null : 48,
          child: Row(
            key: const ValueKey('scheme-card-metrics-row'),
            children: [
              Expanded(flex: 4, child: _return('3Y')),
              Expanded(flex: 4, child: _return('5Y')),
              Expanded(
                flex: 5,
                child: _metric(
                  'Expense',
                  scheme.expenseRatio == null
                      ? '—'
                      : '${scheme.expenseRatio!.toStringAsFixed(2)}%',
                ),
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

  Widget _return(String period) {
    final value = scheme.returnFor(period);
    return _metric(
      period,
      value == null ? '—' : formatSignedPct(value),
      valueColor: value == null
          ? AppColors.secondaryText
          : value < 0
          ? AppColors.loss
          : AppColors.gain,
    );
  }

  Widget _metric(String label, String value, {Color? valueColor}) => Text.rich(
    TextSpan(
      children: [
        TextSpan(
          text: '$label ',
          style: TextStyle(
            color: AppColors.secondaryText,
            fontSize: 12,
            height: 1,
          ),
        ),
        TextSpan(
          text: value,
          style: TextStyle(
            color: valueColor ?? AppColors.primaryText,
            fontSize: 12,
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
}

/// Small chip with SEBI riskometer wording, for example "Very high risk".
class RiskChip extends StatelessWidget {
  const RiskChip({required this.label, super.key});

  /// SEBI wording without the word "risk", for example "Moderately high".
  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Riskometer: $label risk',
    excludeSemantics: true,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        child: Text(
          '$label risk',
          maxLines: 1,
          style: TextStyle(
            color: AppColors.secondaryText,
            fontSize: 12,
            height: 1.1,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    ),
  );
}
