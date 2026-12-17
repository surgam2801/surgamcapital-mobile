import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_async_view.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_financial_widgets.dart';
import '../../../l10n/l10n.dart';
import '../application/portfolio_refresh.dart';
import '../data/portfolio_repository.dart';
import '../domain/portfolio.dart';
import 'portfolio_widgets.dart';

/// One SIP with its instalments, and Pause, Resume and Stop.
Future<void> showSipDetails(BuildContext context, String id) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(sheetContext).height * .85,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: _SipDetails(id),
          ),
        ),
      ),
    );

class _SipDetails extends ConsumerStatefulWidget {
  const _SipDetails(this.id);

  final String id;

  @override
  ConsumerState<_SipDetails> createState() => _SipDetailsState();
}

class _SipDetailsState extends ConsumerState<_SipDetails> {
  bool _busy = false;

  /// Choosing how many instalments to skip.
  bool _pausing = false;
  int _skip = 1;
  String? _error;

  Future<void> _change(Future<Sip> Function(PortfolioRepository) action) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action(ref.read(portfolioRepositoryProvider));
      if (!mounted) return;
      _pausing = false;
      refreshPortfolio(ref);
    } catch (error) {
      if (mounted) setState(() => _error = errorMessage(context, error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _stop(Sip sip) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.stopSipTitle),
        content: Text(l10n.stopSipNote),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            key: const ValueKey('sip-stop-confirm'),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.stopSip),
          ),
        ],
      ),
    );
    if (confirmed ?? false) {
      await _change((repository) => repository.stopSip(sip.id));
    }
  }

  @override
  Widget build(BuildContext context) => AppAsyncView(
    value: ref.watch(sipProvider(widget.id)),
    onRetry: () => ref.invalidate(sipProvider),
    builder: _details,
  );

  Widget _details(Sip sip) {
    final l10n = context.l10n;
    final stepUp = sip.annualStepUpPercent;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                sip.schemeName,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            const SizedBox(width: 8),
            sipStatusBadge(l10n, sip.status),
          ],
        ),
        const SizedBox(height: 8),
        for (final (label, value) in [
          (l10n.amount, l10n.perMonth(formatInr(sip.amount))),
          (l10n.sipDate, l10n.dayOfMonth(ordinalDay(sip.sipDay))),
          (l10n.started, formatFullDate(sip.startDate)),
          if (sip.status == SipStatus.active)
            (l10n.nextInstalment, formatFullDate(sip.nextInstalment)),
          if (sip.status == SipStatus.paused)
            (l10n.startsAgain, formatFullDate(sip.pausedUntil)),
          (
            l10n.yearlyStepUp,
            stepUp == 0
                ? l10n.none
                : '${stepUp.toStringAsFixed(stepUp % 1 == 0 ? 0 : 1)}%',
          ),
          (l10n.paidSoFar, '${sip.paidInstalments}'),
          (l10n.mandate, sip.mandateStatus?.toLowerCase() ?? '—'),
        ])
          AppFactRow(label, value),
        if (sip.instalments.isNotEmpty) ...[
          const Divider(),
          for (final instalment in sip.instalments)
            AppFactRow(
              '${instalment.number} · ${formatFullDate(instalment.dueOn)}',
              [
                formatInr(instalment.amount),
                instalment.status.toLowerCase(),
                ?instalment.failureReason,
              ].join(' · '),
            ),
        ],
        if (_error != null) ...[
          const SizedBox(height: 8),
          Text(_error!, style: TextStyle(color: AppColors.error)),
        ],
        if (sip.status != SipStatus.stopped) ...[
          const SizedBox(height: 12),
          if (_pausing) ..._pauseOptions(sip) else ..._actions(sip),
        ],
      ],
    );
  }

  List<Widget> _actions(Sip sip) {
    final l10n = context.l10n;
    return [
      if (sip.status == SipStatus.active)
        // The app pauses by a number of instalments; an exchange that cannot do that has no pause here.
        if (sip.capabilities.pauseByCount)
          OutlinedButton(
            key: const ValueKey('sip-pause'),
            onPressed: _busy ? null : () => setState(() => _pausing = true),
            child: Text(l10n.pauseSip),
          )
        else
          const SizedBox.shrink()
      else if (sip.capabilities.resume)
        PrimaryButton(
          key: const ValueKey('sip-resume'),
          label: l10n.resumeSip,
          loading: _busy,
          onPressed: () =>
              _change((repository) => repository.resumeSip(sip.id)),
        ),
      TextButton(
        key: const ValueKey('sip-stop'),
        style: TextButton.styleFrom(foregroundColor: AppColors.error),
        onPressed: _busy ? null : () => _stop(sip),
        child: Text(l10n.stopSip),
      ),
    ];
  }

  List<Widget> _pauseOptions(Sip sip) {
    final l10n = context.l10n;
    return [
      Text(l10n.skipHowMany, style: Theme.of(context).textTheme.titleSmall),
      const SizedBox(height: 8),
      PillRow<int>(
        options: {
          for (final count in const [1, 2, 3, 6, 12]) count: '$count',
        },
        selected: _skip,
        onSelected: (count) => setState(() => _skip = count),
      ),
      const SizedBox(height: 12),
      PrimaryButton(
        key: const ValueKey('sip-pause-confirm'),
        label: l10n.pauseSip,
        loading: _busy,
        onPressed: () => _change(
          (repository) => repository.pauseSip(sip.id, instalments: _skip),
        ),
      ),
      TextButton(
        onPressed: _busy ? null : () => setState(() => _pausing = false),
        child: Text(l10n.cancel),
      ),
    ];
  }
}
