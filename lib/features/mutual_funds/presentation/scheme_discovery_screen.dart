import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/widgets/app_action_tile.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../core/widgets/app_financial_widgets.dart';
import '../data/mutual_fund_providers.dart';
import '../domain/fund_browse_categories.dart';
import '../domain/mutual_fund_scheme.dart';
import 'featured_mutual_funds_section.dart';

class SchemeDiscoveryScreen extends ConsumerStatefulWidget {
  const SchemeDiscoveryScreen({super.key, this.initialQuery});

  final String? initialQuery;

  @override
  ConsumerState<SchemeDiscoveryScreen> createState() =>
      _SchemeDiscoveryScreenState();
}

class _SchemeDiscoveryScreenState extends ConsumerState<SchemeDiscoveryScreen> {
  final _search = TextEditingController();
  Timer? _debounce;
  Future<SchemePage>? _results;
  final Set<String> _selectedAmcs = {};
  String? _risk;
  String? _schemeClass;
  String? _subCategory;
  String? _planType;
  String? _optionType;
  double? _minExpenseRatio;
  double? _maxExpenseRatio;
  String? _error;
  int _page = 0;
  String _sort = 'schemeName';
  String _sortDirection = 'ASC';
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    final initialQuery = widget.initialQuery?.trim() ?? '';
    if (initialQuery.isNotEmpty) {
      _search.text = initialQuery;
      _load();
    }
  }

  int get _activeFilterCount =>
      (_risk == null ? 0 : 1) +
      (_planType == null ? 0 : 1) +
      (_optionType == null ? 0 : 1) +
      (_minExpenseRatio == null && _maxExpenseRatio == null ? 0 : 1);

  bool get _hasActiveFilters =>
      _selectedAmcs.isNotEmpty || _activeFilterCount > 0;

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _load() {
    setState(() {
      _loading = true;
      _error = null;
      _results = ref
          .read(mutualFundRepositoryProvider)
          .search(
            query: _search.text,
            amcIds: _selectedAmcs.toList(growable: false),
            schemeClass: _schemeClass,
            risk: _risk,
            subCategory: _subCategory,
            planType: _planType,
            optionType: _optionType,
            minExpenseRatio: _minExpenseRatio,
            maxExpenseRatio: _maxExpenseRatio,
            page: _page,
            sortBy: _sort,
            sortDirection: _sortDirection,
          );
    });
    _results!.then(
      (_) {
        if (mounted) {
          setState(() => _loading = false);
        }
      },
      onError: (Object error) {
        if (mounted) {
          setState(() {
            _error = error is AppException
                ? error.message
                : 'Unable to load schemes.';
            _loading = false;
          });
        }
      },
    );
  }

  void _scheduleSearch(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      _page = 0;
      if (_search.text.trim().isEmpty && _subCategory == null) {
        setState(() {
          _results = null;
          _error = null;
          _loading = false;
        });
      } else {
        _load();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = AppTheme.isMobileWidth(MediaQuery.sizeOf(context).width);
    final comparison = ref.watch(comparisonSelectionProvider);
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: IconButton(
          tooltip: 'Back',
          onPressed: _stepBack,
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: Text(_screenTitle),
        actions: [
          if (_subCategory != null && !isAmfiSampleMode)
            IconButton(
              tooltip: 'Watchlist',
              onPressed: () => context.push(AppRoutes.watchlist),
              icon: const Icon(Icons.bookmark_border),
            ),
          if (_subCategory != null)
            IconButton(
              tooltip: 'Compare schemes',
              onPressed: comparison.isEmpty
                  ? null
                  : () => context.push(AppRoutes.compareFunds),
              icon: Badge(
                isLabelVisible: comparison.isNotEmpty,
                label: Text('${comparison.length}'),
                child: const Icon(Icons.compare_arrows),
              ),
            ),
        ],
      ),
      body: AppAdaptiveBody(
        selectedIndex: 0,
        child: _subCategory == null && _search.text.trim().isEmpty
            ? _browseCategoriesView(isMobile)
            : _schemeResultsView(isMobile, comparison),
      ),
    );
  }

  String get _screenTitle {
    if (_search.text.trim().isNotEmpty) return 'Search results';
    if (_subCategory != null) return _subCategory!;
    if (_schemeClass != null) {
      return _schemeClass == 'Other'
          ? 'Other categories'
          : '$_schemeClass funds';
    }
    return 'Mutual Funds';
  }

  Widget _browseCategoriesView(bool isMobile) => Column(
    children: [
      if (isAmfiSampleMode)
        Padding(
          padding: EdgeInsets.fromLTRB(
            isMobile ? 16 : 20,
            isMobile ? 6 : 8,
            isMobile ? 16 : 20,
            0,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1050),
              child: const AppSourceNote(
                source: 'AMFI captured sample',
                caption:
                    'Dated examples only; not a complete or live scheme list.',
              ),
            ),
          ),
        ),
      _searchBar(isMobile),
      Expanded(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            isMobile ? 16 : 20,
            16,
            isMobile ? 16 : 20,
            24,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1050),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _schemeClass == null
                        ? 'Browse mutual fund categories'
                        : '$_schemeClass categories',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  _categoryTiles(),
                  if (_schemeClass == null || _schemeClass == 'Equity') ...[
                    const SizedBox(height: 24),
                    const FeaturedMutualFundsSection(),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    ],
  );

  Widget _schemeResultsView(
    bool isMobile,
    List<MutualFundScheme> comparison,
  ) => Column(
    children: [
      if (isAmfiSampleMode)
        Padding(
          padding: EdgeInsets.fromLTRB(
            isMobile ? 16 : 20,
            6,
            isMobile ? 16 : 20,
            0,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1050),
              child: const AppSourceNote(
                source: 'AMFI captured sample',
                caption:
                    'Dated examples only; not a complete or live scheme list.',
              ),
            ),
          ),
        ),
      _searchBar(isMobile),
      SizedBox(
        height: 54,
        child: ListView(
          key: const ValueKey('explore-filter-controls'),
          padding: EdgeInsets.symmetric(horizontal: isMobile ? 12 : 16),
          scrollDirection: Axis.horizontal,
          children: [
            _filterChip(
              label: _selectedAmcs.isEmpty
                  ? 'All AMCs'
                  : 'AMCs · ${_selectedAmcs.length}',
              onTap: _selectAmcs,
            ),
            _filterChip(
              label: _activeFilterCount == 0
                  ? 'Filters'
                  : 'Filters · $_activeFilterCount',
              onTap: _selectFilters,
            ),
            PopupMenuButton<String>(
              onSelected: (value) {
                final parts = value.split('|');
                setState(() {
                  _sort = parts.first;
                  _sortDirection = parts.last;
                });
                _load();
              },
              itemBuilder: (_) => const [
                PopupMenuItem(
                  value: 'schemeName|ASC',
                  child: Text('Name · A to Z'),
                ),
                PopupMenuItem(
                  value: 'schemeName|DESC',
                  child: Text('Name · Z to A'),
                ),
                PopupMenuItem(
                  value: 'latestNavDate|DESC',
                  child: Text('NAV date · newest first'),
                ),
                if (!isAmfiSampleMode)
                  PopupMenuItem(
                    value: 'expenseRatio|ASC',
                    child: Text('Expense ratio · low to high'),
                  ),
                if (!isAmfiSampleMode)
                  PopupMenuItem(
                    value: 'aum|DESC',
                    child: Text('AUM · high to low'),
                  ),
              ],
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    Icon(Icons.sort_rounded),
                    SizedBox(width: 4),
                    Text('Sort'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      if (_hasActiveFilters)
        SizedBox(
          height: 42,
          child: ListView(
            padding: EdgeInsets.symmetric(horizontal: isMobile ? 12 : 16),
            scrollDirection: Axis.horizontal,
            children: [
              if (_selectedAmcs.isNotEmpty)
                _appliedFilterChip('AMCs · ${_selectedAmcs.length}', () {
                  setState(_selectedAmcs.clear);
                  _load();
                }),
              if (_risk != null)
                _appliedFilterChip(
                  'Risk: ${_risk!.replaceAll('_', ' ')}',
                  () => setState(() {
                    _risk = null;
                    _load();
                  }),
                ),
              if (_planType != null)
                _appliedFilterChip('$_planType plan', () {
                  setState(() {
                    _planType = null;
                    _load();
                  });
                }),
              if (_optionType != null)
                _appliedFilterChip(_optionType!, () {
                  setState(() {
                    _optionType = null;
                    _load();
                  });
                }),
              if (_minExpenseRatio != null || _maxExpenseRatio != null)
                _appliedFilterChip(
                  'Expense ${_minExpenseRatio ?? 0}%–${_maxExpenseRatio ?? 'any'}%',
                  () {
                    setState(() {
                      _minExpenseRatio = null;
                      _maxExpenseRatio = null;
                      _load();
                    });
                  },
                ),
            ],
          ),
        ),
      if (comparison.isNotEmpty)
        MaterialBanner(
          content: Text(
            '${comparison.length} selected for comparison (maximum 4)',
          ),
          actions: [
            TextButton(
              onPressed: () => context.push(AppRoutes.compareFunds),
              child: const Text('Compare'),
            ),
          ],
        ),
      Expanded(child: _schemeList()),
    ],
  );

  Widget _searchBar(bool isMobile) => Padding(
    padding: EdgeInsets.fromLTRB(isMobile ? 16 : 20, 8, isMobile ? 16 : 20, 4),
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1050),
        child: TextField(
          key: const ValueKey('scheme-search'),
          controller: _search,
          textInputAction: TextInputAction.search,
          onChanged: _scheduleSearch,
          decoration: InputDecoration(
            hintText: 'Search scheme, AMC, category or scheme code',
            prefixIcon: const Icon(Icons.search_rounded),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(vertical: 12),
            suffixIcon: _search.text.isEmpty
                ? null
                : IconButton(
                    key: const ValueKey('scheme-search-clear'),
                    onPressed: _clearSearch,
                    icon: const Icon(Icons.clear),
                  ),
          ),
        ),
      ),
    ),
  );

  void _clearSearch() {
    _debounce?.cancel();
    _search.clear();
    _page = 0;
    if (_subCategory != null) {
      _load();
      return;
    }
    setState(() {
      _results = null;
      _error = null;
      _loading = false;
    });
  }

  Widget _schemeList() {
    final isMobile = AppTheme.isMobileWidth(MediaQuery.sizeOf(context).width);
    if (_loading && _results == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return _messageState(_error!, action: 'Retry', onPressed: _load);
    }
    return FutureBuilder<SchemePage>(
      future: _results,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return _messageState(
            _error ?? 'Unable to load schemes.',
            action: 'Retry',
            onPressed: _load,
          );
        }
        final result = snapshot.data;
        if (result == null || result.items.isEmpty) {
          return _messageState('No schemes match these filters.');
        }
        return Column(
          children: [
            if (result.items.any((scheme) => scheme.mockData))
              const _DemoBanner(),
            Expanded(
              child: ListView.builder(
                padding: EdgeInsets.fromLTRB(
                  isMobile ? 16 : 20,
                  4,
                  isMobile ? 16 : 20,
                  isMobile ? 16 : 20,
                ),
                itemCount: result.items.length + 1,
                itemBuilder: (context, index) {
                  if (index == result.items.length) {
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('${result.totalElements} schemes'),
                        IconButton(
                          tooltip: 'Next page',
                          onPressed: result.page + 1 >= result.totalPages
                              ? null
                              : () {
                                  _page++;
                                  _load();
                                },
                          icon: const Icon(Icons.arrow_forward),
                        ),
                      ],
                    );
                  }
                  return Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1050),
                      child: _SchemeCard(scheme: result.items[index]),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _filterChip({required String label, required VoidCallback onTap}) =>
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: ActionChip(label: Text(label), onPressed: onTap),
      );

  Widget _categoryTiles() => LayoutBuilder(
    builder: (context, constraints) {
      final columns = constraints.maxWidth >= 300 ? 3 : 2;
      const gap = 8.0;
      final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
      final groups = _schemeClass == null;
      final values = groups
          ? FundBrowseCategories.groups
          : FundBrowseCategories.subcategories[_schemeClass] ??
                const <String>[];
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final value in values)
            SizedBox(
              key: ValueKey(
                groups ? 'browse-group-$value' : 'browse-subcategory-$value',
              ),
              width: width,
              height: 120,
              child: AppActionTile(
                title: value,
                icon: _browseCategoryIcon(value),
                status:
                    groups &&
                        FundBrowseCategories.comingSoonGroups.contains(value)
                    ? 'Coming soon'
                    : null,
                onTap: groups
                    ? FundBrowseCategories.comingSoonGroups.contains(value)
                          ? null
                          : () => _selectGroup(value)
                    : () => _selectSubcategory(value),
              ),
            ),
        ],
      );
    },
  );

  void _selectGroup(String group) {
    setState(() {
      _schemeClass = group;
      _subCategory = null;
      _search.clear();
      _results = null;
      _error = null;
      _page = 0;
    });
  }

  void _selectSubcategory(String subcategory) {
    setState(() {
      _subCategory = subcategory;
      _search.clear();
      _page = 0;
    });
    _load();
  }

  void _stepBack() {
    if (_subCategory != null) {
      setState(() {
        _subCategory = null;
        _search.clear();
        _results = null;
        _error = null;
      });
      return;
    }
    if (_schemeClass != null) {
      setState(() {
        _schemeClass = null;
        _subCategory = null;
        _search.clear();
        _results = null;
        _error = null;
        _loading = false;
      });
      return;
    }
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.explore);
    }
  }

  Future<void> _selectAmcs() async {
    try {
      final amcs = await ref.read(mutualFundRepositoryProvider).amcs();
      if (!mounted) return;
      final selectedAmcs = Set<String>.of(_selectedAmcs);
      final selected = await showModalBottomSheet<Set<String>>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (context) => StatefulBuilder(
          builder: (context, setSheetState) => SafeArea(
            child: SizedBox(
              height: MediaQuery.sizeOf(context).height * .75,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Choose fund houses',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ),
                        TextButton(
                          onPressed: () => setSheetState(selectedAmcs.clear),
                          child: const Text('Clear'),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      children: [
                        for (final amc in amcs)
                          CheckboxListTile(
                            value: selectedAmcs.contains(amc.code),
                            title: Text(amc.name),
                            controlAffinity: ListTileControlAffinity.leading,
                            onChanged: (checked) => setSheetState(() {
                              if (checked == true) {
                                selectedAmcs.add(amc.code);
                              } else {
                                selectedAmcs.remove(amc.code);
                              }
                            }),
                          ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () => Navigator.pop(context, selectedAmcs),
                        child: Text(
                          selectedAmcs.isEmpty
                              ? 'Show all fund houses'
                              : selectedAmcs.length == 1
                              ? 'Apply 1 fund house'
                              : 'Apply ${selectedAmcs.length} fund houses',
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      if (selected != null) {
        setState(() {
          _selectedAmcs
            ..clear()
            ..addAll(selected);
          _page = 0;
        });
        _load();
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.toString())));
      }
    }
  }

  Future<void> _selectFilters() async {
    final minExpenseController = TextEditingController(
      text: _minExpenseRatio?.toString() ?? '',
    );
    final maxExpenseController = TextEditingController(
      text: _maxExpenseRatio?.toString() ?? '',
    );
    var risk = _risk ?? '';
    var plan = _planType ?? '';
    var option = _optionType ?? '';

    final action = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) => SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              4,
              20,
              MediaQuery.viewInsetsOf(context).bottom + 20,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Filter schemes',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),
                  if (!isAmfiSampleMode) ...[
                    DropdownButtonFormField<String>(
                      initialValue: risk,
                      decoration: const InputDecoration(
                        labelText: 'Risk level',
                      ),
                      items: [
                        const DropdownMenuItem(
                          value: '',
                          child: Text('Any risk level'),
                        ),
                        for (final value in const [
                          'LOW',
                          'MODERATE',
                          'MODERATELY_HIGH',
                          'HIGH',
                          'VERY_HIGH',
                        ])
                          DropdownMenuItem(
                            value: value,
                            child: Text(value.replaceAll('_', ' ')),
                          ),
                      ],
                      onChanged: (value) =>
                          setSheetState(() => risk = value ?? ''),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: minExpenseController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Min expense ratio (%)',
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: maxExpenseController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Max expense ratio (%)',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                  ] else
                    const Padding(
                      padding: EdgeInsets.only(bottom: 12),
                      child: Text(
                        'Risk and expense data are not included in this AMFI snapshot.',
                      ),
                    ),
                  DropdownButtonFormField<String>(
                    initialValue: plan,
                    decoration: const InputDecoration(labelText: 'Plan'),
                    items: const [
                      DropdownMenuItem(value: '', child: Text('Any plan')),
                      DropdownMenuItem(value: 'DIRECT', child: Text('Direct')),
                      DropdownMenuItem(
                        value: 'REGULAR',
                        child: Text('Regular'),
                      ),
                    ],
                    onChanged: (value) =>
                        setSheetState(() => plan = value ?? ''),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: option,
                    decoration: const InputDecoration(labelText: 'Option'),
                    items: const [
                      DropdownMenuItem(value: '', child: Text('Any option')),
                      DropdownMenuItem(value: 'GROWTH', child: Text('Growth')),
                      DropdownMenuItem(value: 'IDCW', child: Text('IDCW')),
                    ],
                    onChanged: (value) =>
                        setSheetState(() => option = value ?? ''),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(sheetContext, 'clear'),
                        child: const Text('Clear filters'),
                      ),
                      const Spacer(),
                      FilledButton(
                        onPressed: () => Navigator.pop(sheetContext, 'apply'),
                        child: const Text('Apply filters'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    if (!mounted) {
      minExpenseController.dispose();
      maxExpenseController.dispose();
      return;
    }
    if (action == 'clear') {
      setState(() {
        _risk = null;
        _planType = null;
        _optionType = null;
        _minExpenseRatio = null;
        _maxExpenseRatio = null;
        _page = 0;
      });
      _load();
    } else if (action == 'apply') {
      final minExpense = _parseExpense(minExpenseController.text);
      final maxExpense = _parseExpense(maxExpenseController.text);
      if (minExpenseController.text.trim().isNotEmpty && minExpense == null ||
          maxExpenseController.text.trim().isNotEmpty && maxExpense == null ||
          (minExpense != null &&
              maxExpense != null &&
              minExpense > maxExpense)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Enter valid expense limits in ascending order.'),
          ),
        );
      } else {
        setState(() {
          _risk = risk.isEmpty ? null : risk;
          _planType = plan.isEmpty ? null : plan;
          _optionType = option.isEmpty ? null : option;
          _minExpenseRatio = minExpense;
          _maxExpenseRatio = maxExpense;
          _page = 0;
        });
        _load();
      }
    }
    minExpenseController.dispose();
    maxExpenseController.dispose();
  }

  double? _parseExpense(String value) {
    if (value.trim().isEmpty) return null;
    final parsed = double.tryParse(value.trim());
    return parsed != null && parsed >= 0 ? parsed : null;
  }

  Widget _appliedFilterChip(String label, VoidCallback onRemoved) => Padding(
    padding: const EdgeInsets.only(right: 8),
    child: InputChip(
      key: ValueKey('active-filter-$label'),
      label: Text(label),
      onDeleted: onRemoved,
    ),
  );

  Widget _messageState(
    String message, {
    String? action,
    VoidCallback? onPressed,
  }) {
    final children = <Widget>[
      const Icon(Icons.search_off, size: 40, color: AppColors.secondaryText),
      const SizedBox(height: 8),
      Text(message, textAlign: TextAlign.center),
    ];
    if (action != null) {
      children.addAll([
        const SizedBox(height: 8),
        OutlinedButton(onPressed: onPressed, child: Text(action)),
      ]);
    }

    return SingleChildScrollView(
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 160),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(mainAxisSize: MainAxisSize.min, children: children),
          ),
        ),
      ),
    );
  }
}

class _SchemeCard extends ConsumerWidget {
  const _SchemeCard({required this.scheme});
  final MutualFundScheme scheme;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref
        .watch(comparisonSelectionProvider)
        .any((item) => item.id == scheme.id);
    return Card(
      key: ValueKey('scheme-row-${scheme.id}'),
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => context.push('${AppRoutes.schemeDetail}/${scheme.id}'),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (scheme.mockData) const _DemoTag(),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.blue.withValues(alpha: .1),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      _amcMark(scheme.amcName),
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: AppColors.blue,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          scheme.schemeName,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          scheme.amcName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.only(top: 2),
                    child: Icon(
                      Icons.arrow_outward_rounded,
                      color: AppColors.secondaryText,
                      size: 18,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 7),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      scheme.category,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppColors.secondaryText,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${scheme.planType} · ${scheme.optionType}',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.secondaryText,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 9),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text.rich(
                          TextSpan(
                            children: [
                              const TextSpan(
                                text: 'NAV  ',
                                style: TextStyle(
                                  color: AppColors.secondaryText,
                                  fontSize: 11,
                                ),
                              ),
                              TextSpan(
                                text:
                                    scheme.latestNav?.toStringAsFixed(4) ??
                                    'Unavailable',
                                style: const TextStyle(
                                  color: AppColors.navy,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          'As of ${scheme.latestNavDate ?? 'date unavailable'} · Code ${scheme.schemeCode}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(color: AppColors.secondaryText),
                        ),
                        if (!isAmfiSampleMode)
                          Text(
                            'Risk ${scheme.riskometer ?? 'unavailable'} · 1Y ${_returnLabel(scheme.oneYearReturn)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(color: AppColors.secondaryText),
                          ),
                      ],
                    ),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    tooltip: selected ? 'Remove from comparison' : 'Compare',
                    onPressed: () {
                      final selection = ref.read(comparisonSelectionProvider);
                      if (!selected && selection.length >= 4) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Compare up to four schemes.'),
                          ),
                        );
                        return;
                      }
                      ref
                          .read(comparisonSelectionProvider.notifier)
                          .toggle(scheme);
                    },
                    icon: Icon(
                      selected
                          ? Icons.check_circle_rounded
                          : Icons.add_circle_outline_rounded,
                    ),
                  ),
                  if (!isAmfiSampleMode)
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      tooltip: 'Add to watchlist',
                      onPressed: () async {
                        try {
                          await ref
                              .read(mutualFundRepositoryProvider)
                              .addToWatchlist(scheme.id);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Added to watchlist'),
                              ),
                            );
                          }
                        } catch (error) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(error.toString())),
                            );
                          }
                        }
                      },
                      icon: const Icon(Icons.bookmark_add_outlined),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

IconData _browseCategoryIcon(String name) => switch (name) {
  'Equity' ||
  'Large Cap' ||
  'Mid Cap' ||
  'Small Cap' ||
  'Multi Cap' ||
  'Flexi Cap' ||
  'Large & Mid Cap' => Icons.trending_up_rounded,
  'Debt' => Icons.account_balance_rounded,
  'Hybrid' => Icons.pie_chart_outline_rounded,
  'SIF' => Icons.auto_graph_rounded,
  'Other' || 'Other Equity' => Icons.grid_view_rounded,
  'ELSS' => Icons.savings_outlined,
  'Index' => Icons.bar_chart_rounded,
  'Gold' => Icons.monetization_on_outlined,
  'International' => Icons.public_rounded,
  _ => Icons.category_outlined,
};

String _amcMark(String amc) {
  final words = amc
      .replaceAll(RegExp(r'[^A-Za-z0-9 ]'), ' ')
      .split(RegExp(r'\s+'))
      .where((word) => word.isNotEmpty && word.toLowerCase() != 'mutual');
  final letters = words.take(2).map((word) => word[0].toUpperCase()).join();
  return letters.isEmpty ? 'MF' : letters;
}

String _returnLabel(PerformanceMetric? metric) {
  if (metric == null || metric.status != 'AVAILABLE' || metric.value == null) {
    return 'N/A';
  }
  return '${metric.value!.toStringAsFixed(2)}% NAV-based';
}

class _DemoBanner extends StatelessWidget {
  const _DemoBanner();
  @override
  Widget build(BuildContext context) => const MaterialBanner(
    content: Text(
      'DEMO DATA ONLY — these are synthetic examples, not real schemes or market data.',
    ),
    leading: Icon(Icons.science_outlined),
    actions: [SizedBox.shrink()],
  );
}

class _DemoTag extends StatelessWidget {
  const _DemoTag();
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Chip(
      visualDensity: VisualDensity.compact,
      label: const Text('DEMO DATA ONLY'),
      backgroundColor: AppColors.warning.withValues(alpha: .15),
    ),
  );
}
