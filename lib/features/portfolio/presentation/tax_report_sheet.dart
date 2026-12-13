import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/external_links.dart';
import '../../../core/widgets/app_async_view.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../l10n/l10n.dart';
import '../data/portfolio_repository.dart';
import '../domain/portfolio.dart';
import 'portfolio_widgets.dart';

/// Downloads the capital gains report or the transaction statement.
Future<void> showTaxReportSheet(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const SafeArea(child: _TaxReportSheet()),
    );

class _TaxReportSheet extends ConsumerStatefulWidget {
  const _TaxReportSheet();

  @override
  ConsumerState<_TaxReportSheet> createState() => _TaxReportSheetState();
}

class _TaxReportSheetState extends ConsumerState<_TaxReportSheet> {
  final _years = recentFinancialYears(DateTime.now());
  late String _year = _years.first;
  TaxReportType _type = TaxReportType.capitalGains;
  bool _busy = false;
  String? _error;

  Future<void> _download() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final url = await ref
          .read(portfolioRepositoryProvider)
          .taxReportUrl(type: _type, financialYear: _year);
      final opened = await ref.read(linkOpenerProvider)(url);
      if (!mounted) return;
      if (opened) {
        Navigator.pop(context);
      } else {
        setState(() => _error = context.l10n.linkNotOpened);
      }
    } catch (error) {
      if (mounted) setState(() => _error = errorMessage(context, error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.taxReports, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          PillRow<TaxReportType>(
            options: {
              TaxReportType.capitalGains: l10n.capitalGains,
              TaxReportType.statement: l10n.transactionStatement,
            },
            selected: _type,
            onSelected: (type) => setState(() => _type = type),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.financialYear,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 8),
          PillRow<String>(
            options: {for (final year in _years) year: year},
            selected: _year,
            onSelected: (year) => setState(() => _year = year),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: TextStyle(color: AppColors.error)),
          ],
          const SizedBox(height: 16),
          PrimaryButton(
            key: const ValueKey('tax-download'),
            label: l10n.downloadReport,
            loading: _busy,
            onPressed: _download,
          ),
        ],
      ),
    );
  }
}
