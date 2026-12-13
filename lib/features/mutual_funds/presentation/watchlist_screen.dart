import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_financial_widgets.dart';
import '../../../core/widgets/app_shell.dart';
import '../data/mutual_fund_providers.dart';
import '../domain/mutual_fund_scheme.dart';

class WatchlistScreen extends ConsumerStatefulWidget {
  const WatchlistScreen({super.key});

  @override
  ConsumerState<WatchlistScreen> createState() => _WatchlistScreenState();
}

class _WatchlistScreenState extends ConsumerState<WatchlistScreen> {
  List<MutualFundScheme>? _items;
  String? _error;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    setState(() {
      _items = null;
      _error = null;
    });
    try {
      final items = await ref.read(mutualFundRepositoryProvider).watchlist();
      if (mounted) setState(() => _items = List.of(items));
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = friendlyError(
            error,
            "Couldn't load your watchlist. Check your connection and retry.",
          ),
        );
      }
    }
  }

  /// Removes the row at once and offers Undo; puts it back if the server
  /// refuses.
  Future<void> _remove(MutualFundScheme scheme) async {
    final items = _items;
    if (items == null) return;
    final index = items.indexWhere((item) => item.id == scheme.id);
    if (index < 0) return;
    setState(() => items.removeAt(index));
    final messenger = ScaffoldMessenger.of(context);
    final repository = ref.read(mutualFundRepositoryProvider);
    try {
      await repository.removeFromWatchlist(scheme.id);
      if (!mounted) return;
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: const Text('Removed from watchlist'),
            action: SnackBarAction(
              label: 'Undo',
              onPressed: () => _restore(scheme, index),
            ),
          ),
        );
    } catch (error) {
      if (!mounted) return;
      _reinsert(scheme, index);
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            friendlyError(
              error,
              "Couldn't remove from watchlist. Please try again.",
            ),
          ),
        ),
      );
    }
  }

  Future<void> _restore(MutualFundScheme scheme, int index) async {
    _reinsert(scheme, index);
    try {
      await ref.read(mutualFundRepositoryProvider).addToWatchlist(scheme.id);
    } catch (error) {
      if (!mounted) return;
      setState(() => _items?.removeWhere((item) => item.id == scheme.id));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            friendlyError(
              error,
              "Couldn't add to watchlist. Please try again.",
            ),
          ),
        ),
      );
    }
  }

  void _reinsert(MutualFundScheme scheme, int index) {
    final items = _items;
    if (items == null || items.any((item) => item.id == scheme.id)) return;
    setState(() => items.insert(index.clamp(0, items.length), scheme));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('My watchlist'),
      actions: const [AppAuthActions()],
    ),
    body: AppAdaptiveBody(contentMaxWidth: 720, child: _body()),
  );

  Widget _body() {
    if (_error != null) {
      return _state(_error!, action: 'Retry', onPressed: _reload);
    }
    final items = _items;
    if (items == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (items.isEmpty) {
      return Center(
        child: AppEmptyState(
          icon: Icons.favorite_border_rounded,
          title: 'Your watchlist is empty',
          body: 'Save funds here to come back to them while you research.',
          actionLabel: 'Browse funds',
          onAction: () => context.go(AppRoutes.schemeDiscovery),
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        if (items.any((scheme) => scheme.mockData))
          Card(
            color: AppColors.warningSurface,
            child: const Padding(
              padding: EdgeInsets.all(12),
              child: Text(
                'Illustrative sample values only. These are not actual schemes or market performance.',
              ),
            ),
          ),
        for (final scheme in items)
          Card(
            key: ValueKey('watchlist-${scheme.id}'),
            child: ListTile(
              title: Text(scheme.schemeName),
              subtitle: Text(
                '${scheme.amcName} · ${scheme.category} · NAV '
                '${scheme.latestNav == null ? '—' : formatNav(scheme.latestNav!)}',
              ),
              onTap: () =>
                  context.push('${AppRoutes.schemeDetail}/${scheme.id}'),
              trailing: IconButton(
                tooltip: 'Remove from watchlist',
                icon: const Icon(Icons.favorite_rounded),
                onPressed: () => _remove(scheme),
              ),
            ),
          ),
      ],
    );
  }

  Widget _state(String message, {String? action, VoidCallback? onPressed}) =>
      Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(message, textAlign: TextAlign.center),
              if (action != null) ...[
                const SizedBox(height: 12),
                FilledButton(onPressed: onPressed, child: Text(action)),
              ],
            ],
          ),
        ),
      );
}
