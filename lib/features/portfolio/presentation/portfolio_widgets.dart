import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_financial_widgets.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../l10n/l10n.dart';
import '../../invest/domain/invest_order.dart';
import '../domain/portfolio.dart';

List<Color> get _chartColors => [
  AppColors.blue,
  AppColors.navy,
  const Color(0xFF5EB49B),
  const Color(0xFF8A6FAF),
  const Color(0xFFE0A448),
  const Color(0xFF5B91B8),
];

/// Day, month and year: 5 Dec 2026; a dash when unknown.
String formatFullDate(DateTime? value) =>
    value == null ? '—' : '${formatDayMonth(value)} ${value.year}';

String formatSignedPercent(double value) =>
    '${value >= 0 ? '+' : ''}${value.toStringAsFixed(1)}%';

String ordinalDay(int day) => switch (day) {
  1 || 21 => '${day}st',
  2 || 22 => '${day}nd',
  3 || 23 => '${day}rd',
  _ => '${day}th',
};

AppStatusBadge orderStatusBadge(AppLocalizations l10n, OrderStatus status) =>
    switch (status) {
      OrderStatus.pending => AppStatusBadge(
        label: l10n.statusPending,
        tone: AppStatusTone.warning,
      ),
      OrderStatus.processing => AppStatusBadge(
        label: l10n.statusProcessing,
        tone: AppStatusTone.info,
      ),
      OrderStatus.successful => AppStatusBadge(
        label: l10n.statusSuccessful,
        tone: AppStatusTone.success,
      ),
      OrderStatus.failed => AppStatusBadge(
        label: l10n.statusFailed,
        tone: AppStatusTone.error,
      ),
    };

AppStatusBadge sipStatusBadge(AppLocalizations l10n, SipStatus status) =>
    switch (status) {
      SipStatus.active => AppStatusBadge(
        label: l10n.sipStatusActive,
        tone: AppStatusTone.success,
      ),
      SipStatus.paused => AppStatusBadge(
        label: l10n.sipStatusPaused,
        tone: AppStatusTone.warning,
      ),
      SipStatus.stopped => AppStatusBadge(label: l10n.sipStatusStopped),
    };

String orderTypeLabel(AppLocalizations l10n, OrderType type) => switch (type) {
  OrderType.sip => 'SIP',
  OrderType.lumpsum => l10n.lumpSum,
  OrderType.redemption => l10n.redemption,
};

/// A holding as one compact row; opens the holding details.
class HoldingRow extends StatelessWidget {
  const HoldingRow(this.holding, {super.key});

  final Holding holding;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final sip = holding.sipAmount;
    return AppRecordRow(
      title: holding.schemeName,
      subtitle: sip == null
          ? l10n.noActiveSip
          : l10n.sipWithStatus(formatInr(sip), l10n.statusActive),
      amount: formatInr(holding.value),
      below: Text(
        formatSignedPercent(holding.returnPct),
        style: TextStyle(
          color: holding.gain >= 0 ? AppColors.success : AppColors.error,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
      onTap: () => context.push('${AppRoutes.portfolioHolding}/${holding.id}'),
    );
  }
}

/// Horizontal row of pill filters.
class PillRow<T> extends StatelessWidget {
  const PillRow({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final Map<T, String> options;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      children: [
        for (final MapEntry(key: value, value: label) in options.entries) ...[
          AppPillTab(
            label: label,
            selected: value == selected,
            onTap: () => onSelected(value),
          ),
          const SizedBox(width: 8),
        ],
      ],
    ),
  );
}

/// Donut with a legend of shares (and amounts).
class AllocationCard extends StatelessWidget {
  const AllocationCard(
    this.items, {
    super.key,
    required this.title,
    this.showAmounts = false,
  });

  final List<AllocationSlice> items;
  final String title;
  final bool showAmounts;

  @override
  Widget build(BuildContext context) {
    Color color(int index) => _chartColors[index % _chartColors.length];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox.square(
              dimension: 96,
              child: CustomPaint(
                painter: _DonutPainter(
                  values: [for (final item in items) item.value],
                  colors: _chartColors,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: 4),
                  for (final (index, item) in items.indexed)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        children: [
                          Container(width: 10, height: 10, color: color(index)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              item.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (showAmounts) ...[
                            Text(
                              formatInrShort(item.value),
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(width: 8),
                          ],
                          Text(
                            '${item.pct.round()}%',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ],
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

/// Value and invested amount over time, on one scale.
class PerformanceChart extends StatelessWidget {
  const PerformanceChart(this.points, {super.key});

  final List<PerformancePoint> points;

  @override
  Widget build(BuildContext context) {
    Widget legend(Color color, String label) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 10, height: 10, color: color),
        const SizedBox(width: 4),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 120,
          child: CustomPaint(
            painter: _PerformancePainter(points),
            child: const SizedBox.expand(),
          ),
        ),
        Wrap(
          spacing: 12,
          children: [
            legend(AppColors.blue, context.l10n.value),
            legend(AppColors.navy, context.l10n.invested),
          ],
        ),
      ],
    );
  }
}

class _PerformancePainter extends CustomPainter {
  const _PerformancePainter(this.points);

  final List<PerformancePoint> points;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;
    const pad = 12.0;
    final maxValue = points.fold<double>(
      0,
      (value, point) => math.max(value, math.max(point.value, point.invested)),
    );
    if (maxValue <= 0) return;
    final chartHeight = size.height - pad * 2;
    final chartWidth = size.width - pad * 2;
    final grid = Paint()
      ..color = AppColors.border
      ..strokeWidth = 1;
    for (var index = 0; index <= 3; index++) {
      final y = pad + chartHeight * index / 3;
      canvas.drawLine(Offset(pad, y), Offset(size.width - pad, y), grid);
    }
    void draw(double Function(PerformancePoint) select, Color color) {
      final path = Path();
      for (final (index, point) in points.indexed) {
        final x =
            pad +
            (points.length == 1 ? 0 : chartWidth * index / (points.length - 1));
        final y = pad + chartHeight * (1 - select(point) / maxValue);
        index == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = color
          ..strokeWidth = 3
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round,
      );
    }

    draw((point) => point.invested, AppColors.navy);
    draw((point) => point.value, AppColors.blue);
  }

  @override
  bool shouldRepaint(covariant _PerformancePainter oldDelegate) => true;
}

class _DonutPainter extends CustomPainter {
  const _DonutPainter({required this.values, required this.colors});

  final List<double> values;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    final total = values.fold<double>(0, (sum, value) => sum + value);
    if (total <= 0) return;
    final side = math.min(size.width, size.height) * .78;
    final rect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: side,
      height: side,
    );
    var start = -math.pi / 2;
    for (final (index, value) in values.indexed) {
      final sweep = value / total * math.pi * 2;
      canvas.drawArc(
        rect,
        start,
        sweep,
        false,
        Paint()
          ..color = colors[index % colors.length]
          ..style = PaintingStyle.stroke
          ..strokeWidth = side * .19,
      );
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) => true;
}
