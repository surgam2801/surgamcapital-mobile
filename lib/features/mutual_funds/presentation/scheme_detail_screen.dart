import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_financial_widgets.dart';
import '../../../core/widgets/app_shell.dart';
import '../../invest/domain/invest_order.dart';
import '../../invest/presentation/invest_screen.dart';
import '../data/mutual_fund_providers.dart';
import '../domain/mutual_fund_scheme.dart';

/// Fund page: NAV, NAV vs benchmark chart, the advisor's reason for the fund,
/// key facts, and Lump sum / Start a SIP actions (KYC required).
class SchemeDetailScreen extends ConsumerStatefulWidget {
  const SchemeDetailScreen({super.key, required this.schemeId});

  final String schemeId;

  @override
  ConsumerState<SchemeDetailScreen> createState() => _SchemeDetailScreenState();
}

class _SchemeDetailScreenState extends ConsumerState<SchemeDetailScreen> {
  static const _ranges = ['1Y', '3Y', '5Y'];

  late final Future<MutualFundScheme> _scheme;
  late Future<NavHistory> _history;
  String _range = '1Y';
  bool _inWatchlist = false;

  @override
  void initState() {
    super.initState();
    final repository = ref.read(mutualFundRepositoryProvider);
    _scheme = repository.details(widget.schemeId);
    _history = repository.navHistory(widget.schemeId, range: _range);
    repository.watchlist().then((schemes) {
      if (mounted) {
        setState(
          () => _inWatchlist = schemes.any((s) => s.id == widget.schemeId),
        );
      }
    }, onError: (_) {});
  }

  void _setRange(String range) => setState(() {
    _range = range;
    _history = ref
        .read(mutualFundRepositoryProvider)
        .navHistory(widget.schemeId, range: range);
  });

  Future<void> _toggleWatchlist() async {
    final repository = ref.read(mutualFundRepositoryProvider);
    final messenger = ScaffoldMessenger.of(context);
    try {
      if (_inWatchlist) {
        await repository.removeFromWatchlist(widget.schemeId);
      } else {
        await repository.addToWatchlist(widget.schemeId);
      }
      if (!mounted) return;
      setState(() => _inWatchlist = !_inWatchlist);
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            _inWatchlist ? 'Added to your watchlist' : 'Removed from watchlist',
          ),
        ),
      );
    } on AppException catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  Future<void> _invest(MutualFundScheme scheme, InvestMode mode) =>
      startInvesting(
        context,
        ref,
        InvestRequest.single(
          mode: mode,
          schemeId: scheme.id,
          schemeName: scheme.schemeName,
          assetClass: scheme.assetClass,
          // Sensible starting amounts; editable on the confirm page.
          amount: mode == InvestMode.sip
              ? math.max(5000, scheme.minimumSip ?? 0)
              : 25000,
        ),
      );

  @override
  Widget build(BuildContext context) => FutureBuilder<MutualFundScheme>(
    future: _scheme,
    builder: (context, snapshot) {
      final scheme = snapshot.data;
      return Scaffold(
        appBar: AppBar(
          title: scheme == null
              ? const Text('Fund details')
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      scheme.schemeName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '${scheme.planLabel} · ${scheme.optionLabel}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
          actions: [
            IconButton.outlined(
              key: const ValueKey('scheme-watchlist'),
              tooltip: _inWatchlist
                  ? 'Remove from watchlist'
                  : 'Add to watchlist',
              style: IconButton.styleFrom(
                side: const BorderSide(color: AppColors.border),
                shape: const CircleBorder(),
              ),
              onPressed: scheme == null ? null : _toggleWatchlist,
              icon: Icon(
                _inWatchlist ? Icons.favorite : Icons.favorite_border,
                color: _inWatchlist ? AppColors.error : null,
              ),
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: AppAdaptiveBody(
          selectedTab: AppTab.explore,
          bottomAction: scheme == null ? null : _actions(scheme),
          child: switch (snapshot.connectionState) {
            ConnectionState.done when scheme != null => _body(scheme),
            ConnectionState.done => Center(
              child: Text(
                snapshot.error is AppException
                    ? (snapshot.error! as AppException).message
                    : 'This fund could not be loaded.',
              ),
            ),
            _ => const Center(child: CircularProgressIndicator()),
          },
        ),
      );
    },
  );

  Widget _actions(MutualFundScheme scheme) => SafeArea(
    top: false,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () => _invest(scheme, InvestMode.lumpsum),
              child: const Text('Lump sum'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton(
              onPressed: () => _invest(scheme, InvestMode.sip),
              child: const Text('Start a SIP'),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _body(MutualFundScheme scheme) => SingleChildScrollView(
    padding: const EdgeInsets.all(16),
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FutureBuilder<NavHistory>(
              future: _history,
              builder: (context, snapshot) =>
                  _navAndChart(scheme, snapshot.data),
            ),
            if (scheme.advisorNote != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surfaceRaised,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Why your advisor chose this',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 6),
                    Text(scheme.advisorNote!),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 12),
            AppPanel(
              child: Column(
                children: [
                  _fact('Risk level', scheme.riskLabel),
                  _fact(
                    'Expense ratio (${scheme.planLabel.split(' ').first.toLowerCase()})',
                    scheme.expenseRatio == null
                        ? '—'
                        : '${scheme.expenseRatio!.toStringAsFixed(2)}%',
                  ),
                  _fact(
                    'Advisor service share',
                    scheme.advisorServiceShare ?? 'Shown before you invest',
                  ),
                  _fact('Exit load', scheme.exitLoad ?? '—'),
                  _fact(
                    'Minimum SIP',
                    scheme.minimumSip == null
                        ? '—'
                        : formatInr(scheme.minimumSip!),
                  ),
                  _fact('Fund house', scheme.amcName),
                  _fact('Category', scheme.category),
                ],
              ),
            ),
            const SizedBox(height: 12),
            AppSourceNote(
              source: scheme.dataSource ?? 'Source unavailable',
              caption:
                  'NAV as of ${scheme.latestNavDate ?? '—'}. '
                  '${scheme.financialStatsAreMock ? 'Chart, returns and fees are sample values. ' : ''}'
                  'Mutual fund investments are subject to market risks; read '
                  'all scheme documents carefully.',
              tone: scheme.financialStatsAreMock
                  ? AppStatusTone.warning
                  : AppStatusTone.info,
            ),
          ],
        ),
      ),
    ),
  );

  Widget _navAndChart(MutualFundScheme scheme, NavHistory? history) {
    final points = history?.points ?? const <NavPoint>[];
    final change = points.length < 2
        ? null
        : (points.last.nav / points.first.nav - 1) * 100;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          scheme.financialStatsAreMock ? 'NAV (sample)' : 'NAV',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Text(
                scheme.latestNav == null
                    ? '—'
                    : '₹${scheme.latestNav!.toStringAsFixed(4)}',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
            if (change != null)
              Text(
                '${change >= 0 ? '+' : ''}${change.toStringAsFixed(1)}% in $_range',
                style: TextStyle(
                  color: change >= 0 ? AppColors.success : AppColors.error,
                  fontWeight: FontWeight.w700,
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        AppPanel(
          padding: 14,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 150,
                child: points.length < 2
                    ? const Center(child: Text('NAV history unavailable'))
                    : CustomPaint(
                        painter: _NavChartPainter(
                          fund: points,
                          benchmark: history!.benchmark,
                        ),
                      ),
              ),
              const SizedBox(height: 12),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                runSpacing: 10,
                children: [
                  Wrap(
                    spacing: 6,
                    children: [
                      for (final range in _ranges)
                        AppPillTab(
                          key: ValueKey('nav-range-$range'),
                          label: range,
                          selected: range == _range,
                          onTap: () => _setRange(range),
                        ),
                    ],
                  ),
                  Wrap(
                    spacing: 10,
                    children: [
                      const _Legend(color: AppColors.blue, label: 'Fund'),
                      if (history?.benchmark.isNotEmpty ?? false)
                        const _Legend(
                          color: AppColors.secondaryText,
                          label: 'Benchmark',
                        ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _fact(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: AppColors.secondaryText)),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    ),
  );
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(width: 10, height: 10, color: color),
      const SizedBox(width: 4),
      Text(label, style: Theme.of(context).textTheme.bodySmall),
    ],
  );
}

/// Fund NAV as a solid line and the benchmark as a dashed line, on one scale.
class _NavChartPainter extends CustomPainter {
  _NavChartPainter({required this.fund, required this.benchmark});

  final List<NavPoint> fund;
  final List<NavPoint> benchmark;

  @override
  void paint(Canvas canvas, Size size) {
    final values = [...fund, ...benchmark].map((point) => point.nav);
    final low = values.reduce((a, b) => a < b ? a : b);
    final high = values.reduce((a, b) => a > b ? a : b);
    Path line(List<NavPoint> points) {
      final path = Path();
      for (var i = 0; i < points.length; i++) {
        final x = size.width * i / (points.length - 1);
        final y = high == low
            ? size.height / 2
            : size.height * (1 - (points[i].nav - low) / (high - low));
        i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
      }
      return path;
    }

    Paint stroke(Color color, double width) => Paint()
      ..color = color
      ..strokeWidth = width
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    if (benchmark.length > 1) {
      final dashed = stroke(AppColors.secondaryText.withValues(alpha: .7), 2);
      for (final metric in line(benchmark).computeMetrics()) {
        for (var start = 0.0; start < metric.length; start += 8) {
          canvas.drawPath(metric.extractPath(start, start + 4), dashed);
        }
      }
    }
    canvas.drawPath(line(fund), stroke(AppColors.blue, 2.5));
  }

  @override
  bool shouldRepaint(covariant _NavChartPainter oldDelegate) =>
      !identical(fund, oldDelegate.fund);
}
