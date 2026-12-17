import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_action_tile.dart';
import '../../../core/widgets/app_haptics.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../core/widgets/app_financial_widgets.dart';
import '../data/mutual_fund_providers.dart';
import '../domain/fund_browse_categories.dart';
import '../domain/mutual_fund_scheme.dart';
import 'featured_mutual_funds_section.dart';
import 'mutual_fund_scheme_card_summary.dart';
import 'watchlist_heart.dart';

const _exploreScale = 1.3;

const _riskFilterValues = [
  'LOW',
  'LOW_TO_MODERATE',
  'MODERATE',
  'MODERATELY_HIGH',
  'HIGH',
  'VERY_HIGH',
];

String _riskFilterLabel(String code) =>
    MutualFundScheme.sebiRiskLabelFor(code) ?? code.replaceAll('_', ' ');

/// Shared motion for every bottom sheet on this screen.
AnimationStyle _sheetAnimation(BuildContext context) => AnimationStyle(
  duration: AppMotion.fadeOf(context, AppMotion.sheetIn),
  reverseDuration: AppMotion.fadeOf(context, AppMotion.sheetOut),
  curve: AppMotion.easeOut,
  reverseCurve: AppMotion.exit,
);

class SchemeDiscoveryScreen extends ConsumerStatefulWidget {
  const SchemeDiscoveryScreen({
    super.key,
    this.initialQuery,
    this.initialGroup,
  });

  final String? initialQuery;

  /// Fund group to open with, for example 'Equity'. Back then returns to the
  /// previous page instead of the category list.
  final String? initialGroup;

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
  String? _sampleNavDate;
  int _page = 0;
  String _sort = 'schemeName';
  String _sortDirection = 'ASC';
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    if (FundBrowseCategories.groups.contains(widget.initialGroup)) {
      _schemeClass = widget.initialGroup;
    }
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
      (page) {
        if (mounted) {
          setState(() {
            _loading = false;
            _sampleNavDate = _latestNavDate(page.items) ?? _sampleNavDate;
          });
        }
      },
      onError: (Object error) {
        if (mounted) {
          setState(() {
            _error = friendlyError(
              error,
              "Couldn't load funds. Check your connection and retry.",
            );
            _loading = false;
          });
        }
      },
    );
  }

  /// Newest NAV date among [schemes], formatted for people, or null.
  static String? _latestNavDate(List<MutualFundScheme> schemes) {
    DateTime? latest;
    for (final scheme in schemes) {
      final date = DateTime.tryParse(scheme.latestNavDate ?? '');
      if (date != null && (latest == null || date.isAfter(latest))) {
        latest = date;
      }
    }
    return latest == null ? null : formatDate(latest);
  }

  /// Resets the search box and every filter, then reloads the list.
  void _clearSearchAndFilters() {
    _debounce?.cancel();
    setState(() {
      _search.clear();
      _selectedAmcs.clear();
      _risk = null;
      _planType = null;
      _optionType = null;
      _minExpenseRatio = null;
      _maxExpenseRatio = null;
      _page = 0;
    });
    if (_subCategory != null) {
      _load();
    } else {
      setState(() {
        _results = null;
        _error = null;
        _loading = false;
      });
    }
  }

  Widget _sourceNote(bool isMobile, {required double top}) => Padding(
    padding: EdgeInsets.fromLTRB(
      isMobile ? 16 : 20,
      top,
      isMobile ? 16 : 20,
      0,
    ),
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1050),
        child: AppSourceNote(
          key: const ValueKey('explore-source-note'),
          source: 'Sample data',
          caption: _sampleNavDate == null
              ? 'from AMFI. Not live.'
              : 'from AMFI, NAV as of $_sampleNavDate. Not live.',
          compact: true,
        ),
      ),
    ),
  );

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
          const AppAuthActions(),
        ],
      ),
      body: AppAdaptiveBody(
        selectedTab: AppTab.explore,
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
      if (isAmfiSampleMode) _sourceNote(isMobile, top: isMobile ? 6 : 8),
      _searchBar(isMobile),
      _browseNavigation(isMobile),
      Expanded(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            isMobile ? 16 : 20,
            10,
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
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (_schemeClass != null &&
                      FundBrowseCategories.comingSoonGroups.contains(
                        _schemeClass,
                      ))
                    _comingSoonGroupMessage()
                  else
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
      if (isAmfiSampleMode) _sourceNote(isMobile, top: 6),
      _searchBar(isMobile),
      _browseNavigation(isMobile),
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
                padding: EdgeInsets.symmetric(horizontal: 4),
                child: Chip(
                  avatar: Icon(Icons.sort_rounded, size: 16),
                  label: Text('Sort'),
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
                  'Risk: ${_riskFilterLabel(_risk!)}',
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

  Widget _browseNavigation(bool isMobile) {
    final schemeClass = _schemeClass;
    final subCategory = _subCategory;
    if (schemeClass != null && subCategory != null) {
      final categories =
          FundBrowseCategories.subcategories[schemeClass] ?? const <String>[];
      if (categories.isNotEmpty) {
        return _horizontalBrowseTabs(
          keyPrefix: 'explore-fund-subcategory',
          isMobile: isMobile,
          values: categories,
          selected: subCategory,
          onSelected: _selectSubcategory,
        );
      }
    }
    if (schemeClass != null) {
      return _horizontalBrowseTabs(
        keyPrefix: 'explore-fund-group',
        isMobile: isMobile,
        values: FundBrowseCategories.groups,
        selected: schemeClass,
        onSelected: _selectGroup,
      );
    }
    return _horizontalBrowseTabs(
      keyPrefix: 'explore-product',
      isMobile: isMobile,
      values: const ['Mutual Funds', 'Insurance', 'FD/RD'],
      selected: 'Mutual Funds',
      disabled: const {'Insurance', 'FD/RD'},
      onSelected: (_) {},
    );
  }

  Widget _horizontalBrowseTabs({
    required String keyPrefix,
    required bool isMobile,
    required List<String> values,
    required String? selected,
    required ValueChanged<String> onSelected,
    Set<String> disabled = const {},
  }) => SizedBox(
    height: 42,
    child: ListView.separated(
      key: ValueKey('$keyPrefix-tabs'),
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 12 : 16,
        vertical: 3,
      ),
      scrollDirection: Axis.horizontal,
      itemCount: values.length,
      separatorBuilder: (_, _) => const SizedBox(width: 6),
      itemBuilder: (context, index) {
        final value = values[index];
        final isDisabled = disabled.contains(value);
        final isSelected = selected == value;
        return AppPillTab(
          key: ValueKey('$keyPrefix-tab-$value'),
          label: isDisabled ? '$value · Soon' : value,
          semanticLabel: isDisabled ? '$value, coming soon' : value,
          selected: isSelected,
          onTap: isDisabled ? null : () => onSelected(value),
        );
      },
    ),
  );

  Widget _comingSoonGroupMessage() => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: AppColors.border),
    ),
    child: Text(
      '${_schemeClass!} fund browsing is coming soon.',
      style: Theme.of(
        context,
      ).textTheme.bodySmall?.copyWith(color: AppColors.secondaryText),
    ),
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
          style: Theme.of(context).textTheme.bodyMedium,
          onChanged: _scheduleSearch,
          decoration: InputDecoration(
            hintText: 'Search scheme, AMC, category or scheme code',
            isDense: true,
            prefixIcon: const Icon(
              Icons.search_rounded,
              size: 16 * _exploreScale,
            ),
            prefixIconConstraints: const BoxConstraints(
              minWidth: 34 * _exploreScale,
              minHeight: 32 * _exploreScale,
            ),
            filled: true,
            fillColor: AppColors.surface,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 10 * _exploreScale,
              vertical: 7 * _exploreScale,
            ),
            hintStyle: Theme.of(context).textTheme.bodyMedium,
            suffixIconConstraints: const BoxConstraints(
              minWidth: 32 * _exploreScale,
              minHeight: 32 * _exploreScale,
            ),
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
    return AnimatedSwitcher(
      duration: AppMotion.fadeOf(context, AppMotion.medium),
      switchInCurve: AppMotion.easeOut,
      switchOutCurve: AppMotion.exit,
      child: _schemeListContent(),
    );
  }

  Widget _schemeListContent() {
    final isMobile = AppTheme.isMobileWidth(MediaQuery.sizeOf(context).width);
    const loading = Center(
      key: ValueKey('scheme-list-loading'),
      child: CircularProgressIndicator(),
    );
    if (_loading && _results == null) return loading;
    if (_error != null) {
      return KeyedSubtree(
        key: const ValueKey('scheme-list-error'),
        child: _messageState(_error!, action: 'Retry', onPressed: _load),
      );
    }
    return FutureBuilder<SchemePage>(
      key: const ValueKey('scheme-list-content'),
      future: _results,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return loading;
        }
        if (snapshot.hasError) {
          return _messageState(
            _error ??
                friendlyError(
                  snapshot.error!,
                  "Couldn't load funds. Check your connection and retry.",
                ),
            action: 'Retry',
            onPressed: _load,
          );
        }
        final result = snapshot.data;
        if (result == null || result.items.isEmpty) {
          return _emptyResults();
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

  Widget _emptyResults() => SingleChildScrollView(
    child: Center(
      child: AppEmptyState(
        icon: Icons.search_off_rounded,
        title: 'No funds match your search or filters.',
        actionLabel: 'Clear filters',
        onAction: _clearSearchAndFilters,
      ),
    ),
  );

  Widget _filterChip({required String label, required VoidCallback onTap}) =>
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: ActionChip(label: Text(label), onPressed: onTap),
      );

  Widget _categoryTiles() => LayoutBuilder(
    builder: (context, constraints) {
      final columns = constraints.maxWidth >= 300 ? 3 : 2;
      const gap = 4.0;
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
              height: 36 * _exploreScale,
              child: AppActionTile(
                title: value,
                icon: _browseCategoryIcon(value),
                compact: true,
                showArrow: false,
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
    if (_schemeClass != null && widget.initialGroup == null) {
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
        useSafeArea: true,
        showDragHandle: true,
        sheetAnimationStyle: _sheetAnimation(context),
        builder: (context) => StatefulBuilder(
          builder: (context, setSheetState) => DraggableScrollableSheet(
            expand: false,
            initialChildSize: .6,
            minChildSize: .4,
            maxChildSize: .92,
            snap: true,
            snapSizes: const [.6, .92],
            builder: (context, scrollController) => SafeArea(
              top: false,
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
                      controller: scrollController,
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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              friendlyError(
                error,
                "Couldn't load fund houses. Check your connection and retry.",
              ),
            ),
          ),
        );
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
      useSafeArea: true,
      showDragHandle: true,
      sheetAnimationStyle: _sheetAnimation(context),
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
                      style: Theme.of(context).textTheme.bodyLarge,
                      borderRadius: BorderRadius.circular(12),
                      initialValue: risk,
                      decoration: const InputDecoration(
                        labelText: 'Risk level',
                      ),
                      items: [
                        const DropdownMenuItem(
                          value: '',
                          child: Text('Any risk level'),
                        ),
                        for (final value in _riskFilterValues)
                          DropdownMenuItem(
                            value: value,
                            child: Text(_riskFilterLabel(value)),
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
                    style: Theme.of(context).textTheme.bodyLarge,
                    borderRadius: BorderRadius.circular(12),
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
                    style: Theme.of(context).textTheme.bodyLarge,
                    borderRadius: BorderRadius.circular(12),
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
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(sheetContext, 'clear'),
                          child: const Text('Clear filters'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton(
                          onPressed: () => Navigator.pop(sheetContext, 'apply'),
                          child: const Text('Apply filters'),
                        ),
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
      Icon(
        action == null ? Icons.search_off : Icons.cloud_off_rounded,
        size: 40,
        color: AppColors.secondaryText,
      ),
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

class _SchemeCard extends ConsumerStatefulWidget {
  const _SchemeCard({required this.scheme});
  final MutualFundScheme scheme;

  @override
  ConsumerState<_SchemeCard> createState() => _SchemeCardState();
}

class _SchemeCardState extends ConsumerState<_SchemeCard> {
  bool _watchlisted = false;
  bool _saving = false;

  MutualFundScheme get scheme => widget.scheme;

  /// Flips the heart at once, then reverts if the server says no.
  Future<void> _toggleWatchlist() async {
    if (_saving) return;
    final adding = !_watchlisted;
    AppHaptics.toggle();
    setState(() {
      _watchlisted = adding;
      _saving = true;
    });
    final repository = ref.read(mutualFundRepositoryProvider);
    try {
      if (adding) {
        await repository.addToWatchlist(scheme.id);
      } else {
        await repository.removeFromWatchlist(scheme.id);
      }
    } catch (error) {
      if (!mounted) return;
      setState(() => _watchlisted = !adding);
      ScaffoldMessenger.of(context).showSnackBar(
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
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final selected = ref
        .watch(comparisonSelectionProvider)
        .any((item) => item.id == scheme.id);
    return Pressable(
      child: Card(
        key: ValueKey('scheme-row-${scheme.id}'),
        margin: const EdgeInsets.symmetric(vertical: 3),
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: InkWell(
          onTap: () => context.push('${AppRoutes.schemeDetail}/${scheme.id}'),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 4, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (scheme.mockData) const _DemoTag(),
                MutualFundSchemeCardSummary(
                  scheme: scheme,
                  trailingMetricAction: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (!isAmfiSampleMode)
                        IconButton(
                          key: ValueKey('scheme-watchlist-${scheme.id}'),
                          tooltip: _watchlisted
                              ? 'Remove from watchlist'
                              : 'Add to watchlist',
                          onPressed: _toggleWatchlist,
                          icon: WatchlistHeart(active: _watchlisted),
                        ),
                      IconButton(
                        key: ValueKey('scheme-compare-${scheme.id}'),
                        tooltip: selected
                            ? 'Remove from comparison'
                            : 'Compare',
                        onPressed: () {
                          final selection = ref.read(
                            comparisonSelectionProvider,
                          );
                          if (!selected && selection.length >= 4) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Compare up to four schemes.'),
                              ),
                            );
                            return;
                          }
                          AppHaptics.select();
                          ref
                              .read(comparisonSelectionProvider.notifier)
                              .toggle(scheme);
                        },
                        icon: Icon(
                          selected
                              ? Icons.check_circle_rounded
                              : Icons.add_circle_outline_rounded,
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

IconData _browseCategoryIcon(String name) => switch (name) {
  'Equity' || 'Large Cap' => Icons.trending_up_rounded,
  'Mid Cap' => Icons.bar_chart_rounded,
  'Small Cap' => Icons.spa_rounded,
  'Multi Cap' => Icons.grid_view_rounded,
  'Flexi Cap' => Icons.layers_rounded,
  'Large & Mid Cap' => Icons.balance_rounded,
  'Debt' => Icons.account_balance_rounded,
  'Hybrid' => Icons.pie_chart_outline_rounded,
  'SIF' => Icons.auto_graph_rounded,
  'Other' => Icons.grid_view_rounded,
  'Other Equity' => Icons.apps_rounded,
  'ELSS' => Icons.savings_outlined,
  'Index' => Icons.lock_outline_rounded,
  'Gold' => Icons.monetization_on_outlined,
  'International' => Icons.public_rounded,
  _ => Icons.category_outlined,
};

class _DemoBanner extends StatelessWidget {
  const _DemoBanner();
  @override
  Widget build(BuildContext context) => const MaterialBanner(
    content: Text(
      'Illustrative sample schemes only. These are not real schemes or market data.',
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
      label: const Text('Illustrative sample'),
      backgroundColor: AppColors.warning.withValues(alpha: .15),
    ),
  );
}
