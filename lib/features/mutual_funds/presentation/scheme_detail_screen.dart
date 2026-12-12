import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_financial_widgets.dart';
import '../../../core/widgets/app_haptics.dart';
import '../../../core/widgets/app_shell.dart';
import '../../invest/domain/invest_order.dart';
import '../../invest/presentation/invest_screen.dart';
import '../data/mutual_fund_providers.dart';
import '../domain/mutual_fund_scheme.dart';
import 'mutual_fund_scheme_card_summary.dart';
import 'watchlist_heart.dart';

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

  late Future<MutualFundScheme> _scheme;
  String _range = '1Y';
  bool _inWatchlist = false;
  bool _savingWatchlist = false;

  /// Last history that loaded, kept on screen while another range loads.
  NavHistory? _history;
  String _historyRange = '1Y';
  bool _historyLoading = true;
  bool _historyFailed = false;
  int _historyRequest = 0;

  @override
  void initState() {
    super.initState();
    final repository = ref.read(mutualFundRepositoryProvider);
    _scheme = repository.details(widget.schemeId);
    _loadHistory(_range);
    repository.watchlist().then((schemes) {
      if (mounted) {
        setState(
          () => _inWatchlist = schemes.any((s) => s.id == widget.schemeId),
        );
      }
    }, onError: (_) {});
  }

  void _retryScheme() => setState(() {
    _scheme = ref.read(mutualFundRepositoryProvider).details(widget.schemeId);
    _loadHistory(_range);
  });

  void _loadHistory(String range) {
    final request = ++_historyRequest;
    _historyLoading = true;
    _historyFailed = false;
    ref
        .read(mutualFundRepositoryProvider)
        .navHistory(widget.schemeId, range: range)
        .then(
          (history) {
            if (!mounted || request != _historyRequest) return;
            setState(() {
              _history = history;
              _historyRange = range;
              _historyLoading = false;
            });
          },
          onError: (Object _) {
            if (!mounted || request != _historyRequest) return;
            setState(() {
              _historyLoading = false;
              _historyFailed = true;
            });
          },
        );
  }

  void _setRange(String range) {
    if (range == _range && !_historyFailed) return;
    AppHaptics.select();
    setState(() {
      _range = range;
      _loadHistory(range);
    });
  }

  /// Flips the heart at once and reverts it if the server says no.
  Future<void> _toggleWatchlist() async {
    if (_savingWatchlist) return;
    final adding = !_inWatchlist;
    final repository = ref.read(mutualFundRepositoryProvider);
    final messenger = ScaffoldMessenger.of(context);
    AppHaptics.toggle();
    setState(() {
      _inWatchlist = adding;
      _savingWatchlist = true;
    });
    try {
      if (adding) {
        await repository.addToWatchlist(widget.schemeId);
      } else {
        await repository.removeFromWatchlist(widget.schemeId);
      }
    } catch (error) {
      if (!mounted) return;
      setState(() => _inWatchlist = !adding);
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            friendlyError(
              error,
              adding
                  ? "Couldn't add to watchlist. Please try again."
                  : "Couldn't remove from watchlist. Please try again.",
            ),
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _savingWatchlist = false);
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
          // Start at the scheme minimum; editable on the confirm page.
          amount: mode == InvestMode.sip
              ? scheme.minimumSip ?? 500
              : scheme.minimumLumpsum ?? 1000,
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
                side: BorderSide(color: AppColors.border),
                shape: const CircleBorder(),
              ),
              onPressed: scheme == null ? null : _toggleWatchlist,
              icon: WatchlistHeart(active: _inWatchlist, size: 24),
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
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      friendlyError(
                        snapshot.error ?? 'unknown',
                        "Couldn't load this fund. Check your connection and retry.",
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: _retryScheme,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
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
            _navAndChart(scheme),
            if (scheme.advisorNote != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surfaceRaised,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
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
                  _fact('Risk level', scheme.sebiRiskLabel ?? '—'),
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
                  'NAV as of ${_displayDate(scheme.latestNavDate)}. '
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

  static String _displayDate(String? raw) {
    final date = DateTime.tryParse(raw ?? '');
    return date == null ? raw ?? '—' : formatDate(date);
  }

  Widget _navAndChart(MutualFundScheme scheme) {
    final history = _history;
    final points = history?.points ?? const <NavPoint>[];
    final change = points.length < 2
        ? null
        : (points.last.nav / points.first.nav - 1) * 100;
    final risk = scheme.sebiRiskLabel;
    final textTheme = Theme.of(context).textTheme;
    final firstLoad = history == null && _historyLoading;
    final Widget chart;
    if (firstLoad) {
      chart = const Center(child: CircularProgressIndicator());
    } else if (_historyFailed && !_historyLoading) {
      chart = Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Couldn't load NAV history"),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () => setState(() => _loadHistory(_range)),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    } else if (points.length < 2) {
      chart = Center(
        child: Text(
          "NAV history isn't available for this fund yet.",
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.secondaryText),
        ),
      );
    } else {
      chart = AnimatedOpacity(
        opacity: _historyLoading ? .5 : 1,
        duration: AppMotion.fadeOf(context, AppMotion.fast),
        curve: AppMotion.easeOut,
        child: Semantics(
          label: _chartSummary(points, change),
          excludeSemantics: true,
          child: CustomPaint(
            size: Size.infinite,
            painter: _NavChartPainter(
              fund: points,
              benchmark: history!.benchmark,
              lineColor: AppColors.blue,
              benchmarkColor: AppColors.secondaryText,
            ),
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                scheme.financialStatsAreMock ? 'NAV (sample)' : 'NAV',
                style: textTheme.bodySmall,
              ),
            ),
            if (risk != null) RiskChip(label: risk),
          ],
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Text(
                scheme.latestNav == null ? '—' : formatNav(scheme.latestNav!),
                style: textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
            AnimatedSwitcher(
              duration: AppMotion.fadeOf(context, AppMotion.medium),
              switchInCurve: AppMotion.easeOut,
              switchOutCurve: AppMotion.exit,
              child: change == null
                  ? const SizedBox.shrink(key: ValueKey('no-change'))
                  : Text(
                      '${formatSignedPct(change)} in $_historyRange',
                      key: ValueKey('change-$_historyRange'),
                      style: TextStyle(
                        color: change < 0 ? AppColors.loss : AppColors.gain,
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          'Past performance does not guarantee future returns.',
          style: textTheme.bodySmall?.copyWith(color: AppColors.secondaryText),
        ),
        const SizedBox(height: 12),
        AppPanel(
          padding: 14,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(height: 150, child: chart),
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
                    spacing: 12,
                    children: [
                      _Legend(color: AppColors.blue, label: 'Fund'),
                      if (history?.benchmark.isNotEmpty ?? false)
                        _Legend(
                          color: AppColors.secondaryText.withValues(alpha: .6),
                          label: 'Benchmark',
                          dashed: true,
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

  String _chartSummary(List<NavPoint> points, double? change) {
    final first = points.first;
    final last = points.last;
    return 'NAV chart for $_historyRange. ${formatNav(first.nav)} on '
        '${formatDate(first.date)} to ${formatNav(last.nav)} on '
        '${formatDate(last.date)}'
        '${change == null ? '' : ', ${formatSignedPct(change)}'}.';
  }

  Widget _fact(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: AppColors.secondaryText)),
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
  const _Legend({
    required this.color,
    required this.label,
    this.dashed = false,
  });

  final Color color;
  final String label;
  final bool dashed;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      SizedBox(
        width: 16,
        height: 10,
        child: CustomPaint(
          painter: _LegendGlyphPainter(color: color, dashed: dashed),
        ),
      ),
      const SizedBox(width: 6),
      Text(label, style: Theme.of(context).textTheme.bodySmall),
    ],
  );
}

class _LegendGlyphPainter extends CustomPainter {
  const _LegendGlyphPainter({required this.color, required this.dashed});

  final Color color;
  final bool dashed;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = dashed ? 1.5 : 2
      ..strokeCap = StrokeCap.round;
    final y = size.height / 2;
    if (!dashed) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
      return;
    }
    for (var x = 0.0; x < size.width; x += 6) {
      canvas.drawLine(
        Offset(x, y),
        Offset(math.min(x + 3, size.width), y),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _LegendGlyphPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.dashed != dashed;
}

/// Fund NAV as a 2px line over a faint gradient fill, and the benchmark as a
/// dashed line, on one scale.
class _NavChartPainter extends CustomPainter {
  _NavChartPainter({
    required this.fund,
    required this.benchmark,
    required this.lineColor,
    required this.benchmarkColor,
  });

  final List<NavPoint> fund;
  final List<NavPoint> benchmark;
  final Color lineColor;
  final Color benchmarkColor;

  @override
  void paint(Canvas canvas, Size size) {
    final values = [...fund, ...benchmark].map((point) => point.nav);
    final low = values.reduce((a, b) => a < b ? a : b);
    final high = values.reduce((a, b) => a > b ? a : b);
    Offset at(List<NavPoint> points, int i) => Offset(
      size.width * i / (points.length - 1),
      high == low
          ? size.height / 2
          : size.height * (1 - (points[i].nav - low) / (high - low)),
    );
    Path line(List<NavPoint> points) {
      final path = Path();
      for (var i = 0; i < points.length; i++) {
        final point = at(points, i);
        i == 0
            ? path.moveTo(point.dx, point.dy)
            : path.lineTo(point.dx, point.dy);
      }
      return path;
    }

    Paint stroke(Color color, double width) => Paint()
      ..color = color
      ..strokeWidth = width
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final fundLine = line(fund);
    final fill = Path.from(fundLine)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      fill,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            lineColor.withValues(alpha: .12),
            lineColor.withValues(alpha: 0),
          ],
        ).createShader(Offset.zero & size),
    );

    if (benchmark.length > 1) {
      final dashed = stroke(benchmarkColor.withValues(alpha: .6), 1.5);
      for (final metric in line(benchmark).computeMetrics()) {
        for (var start = 0.0; start < metric.length; start += 8) {
          canvas.drawPath(metric.extractPath(start, start + 4), dashed);
        }
      }
    }
    canvas.drawPath(fundLine, stroke(lineColor, 2));
  }

  @override
  bool shouldRepaint(covariant _NavChartPainter oldDelegate) =>
      !identical(fund, oldDelegate.fund) ||
      !identical(benchmark, oldDelegate.benchmark) ||
      oldDelegate.lineColor != lineColor ||
      oldDelegate.benchmarkColor != benchmarkColor;
}
