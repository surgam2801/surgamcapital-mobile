import 'dart:convert';

import 'package:flutter/services.dart';

import '../domain/amfi_scheme_classification.dart';
import '../domain/fund_browse_categories.dart';
import '../domain/mutual_fund_scheme.dart';
import 'mutual_fund_repository.dart';

class AmfiSampleMutualFundRepository implements MutualFundRepository {
  Future<List<MutualFundScheme>>? _schemesFuture;
  final Set<String> _watchlist = {};

  Future<List<MutualFundScheme>> get _schemes =>
      _schemesFuture ??= _loadSchemes();

  Future<List<MutualFundScheme>> _loadSchemes() async {
    final schemes = <MutualFundScheme>[];
    const mockStatsPath = 'assets/data/fund_catalog/mock_scheme_metrics.json';
    final mockStatsContents = await rootBundle.loadString(mockStatsPath);
    final mockStatsSnapshot =
        jsonDecode(mockStatsContents) as Map<String, dynamic>;
    if (mockStatsSnapshot['source'] != 'MOCK_PREVIEW') {
      throw FormatException('Mock scheme stats source is invalid.');
    }
    final rawMockStats = mockStatsSnapshot['schemes'];
    if (rawMockStats is! Map<String, dynamic>) {
      throw FormatException('Mock scheme stats are invalid in $mockStatsPath.');
    }

    for (final group in FundBrowseCategories.groups) {
      final path = FundBrowseCategories.assetPaths[group];
      if (path == null) {
        throw StateError('No fund catalog file is configured for $group.');
      }
      final contents = await rootBundle.loadString(path);
      final snapshot = jsonDecode(contents) as Map<String, dynamic>;
      if (snapshot['group'] != group) {
        throw FormatException('Fund catalog group does not match $path.');
      }
      final records = snapshot['schemes'] as List<dynamic>;
      final capturedAt = snapshot['capturedAt'] as String;
      schemes.addAll(
        records.map((value) {
          final record = value as Map<String, dynamic>;
          if (record['browseGroup'] != group) {
            throw FormatException('Scheme group does not match $path.');
          }
          final category = record['category'] as String;
          final schemeType = record['schemeType'] as String;
          final schemeName = record['schemeName'] as String;
          final plan = record['plan'] as String;
          final option = record['option'] as String;
          final schemeCode = record['schemeCode'] as String;
          final mockStats = rawMockStats[schemeCode];
          if (mockStats is! Map<String, dynamic>) {
            throw FormatException(
              'Scheme mock stats are missing for $schemeCode.',
            );
          }
          final rawPerformance = mockStats['performance'];
          if (rawPerformance is! List<dynamic>) {
            throw FormatException(
              'Scheme mock performance is invalid for $schemeCode.',
            );
          }
          final primaryIsin = record['isinDivPayoutOrGrowth'] as String?;
          final reinvestmentIsin = record['isinDivReinvestment'] as String?;
          return MutualFundScheme(
            id: schemeCode,
            schemeCode: schemeCode,
            isin: primaryIsin ?? reinvestmentIsin,
            isinDivPayoutOrGrowth: primaryIsin,
            isinDivReinvestment: reinvestmentIsin,
            schemeName: schemeName,
            amcName: record['amcName'] as String,
            category: category,
            categoryCode:
                '${schemeType.toUpperCase().replaceAll(' ', '_')}:$category',
            assetClass: record['browseGroup'] as String,
            subCategory: record['browseSubcategory'] as String,
            planType: plan.toLowerCase().contains('direct')
                ? 'DIRECT'
                : plan.toLowerCase().contains('regular')
                ? 'REGULAR'
                : 'UNKNOWN',
            optionType: option.toLowerCase().contains('growth')
                ? 'GROWTH'
                : option.toLowerCase().contains('idcw') ||
                      option.toLowerCase().contains('dividend')
                ? 'IDCW'
                : 'UNKNOWN',
            riskometer: mockStats['riskometer'] as String,
            schemeStatus: 'UNKNOWN',
            mockData: false,
            financialStatsAreMock: true,
            dataSource: 'AMFI (captured sample)',
            schemeType: schemeType,
            latestNav: (record['nav'] as num).toDouble(),
            latestNavDate: record['navDate'] as String,
            expenseRatio: (mockStats['expenseRatio'] as num).toDouble(),
            minimumSip: (mockStats['minimumSip'] as num).toDouble(),
            performance: rawPerformance
                .whereType<Map<String, dynamic>>()
                .map(PerformanceMetric.fromJson)
                .toList(growable: false),
            sourceUpdatedAt: capturedAt,
          );
        }),
      );
    }
    final schemeCodes = schemes.map((scheme) => scheme.schemeCode).toSet();
    final mockStatsCodes = rawMockStats.keys.toSet();
    if (schemeCodes.length != schemes.length ||
        !schemeCodes.containsAll(mockStatsCodes) ||
        !mockStatsCodes.containsAll(schemeCodes)) {
      throw FormatException(
        'Mock scheme stats do not match the captured fund catalogs.',
      );
    }
    return schemes;
  }

  @override
  Future<List<MutualFundFilterOption>> categories() async {
    final schemes = await _schemes;
    final categories = <String, MutualFundFilterOption>{};
    for (final scheme in schemes) {
      categories[scheme.categoryCode] = MutualFundFilterOption(
        code: scheme.categoryCode,
        name: scheme.category,
        assetClass: scheme.assetClass,
      );
    }
    return categories.values.toList(growable: false);
  }

  @override
  Future<List<MutualFundFilterOption>> amcs() async {
    final schemes = await _schemes;
    final values = <String, MutualFundFilterOption>{};
    for (final scheme in schemes) {
      values[scheme.amcName] = MutualFundFilterOption(
        code: scheme.amcName,
        name: scheme.amcName,
      );
    }
    return values.values.toList(growable: false);
  }

  @override
  Future<SchemePage> search({
    String? query,
    String? category,
    String? amc,
    List<String>? amcIds,
    String? schemeClass,
    String? marketCap,
    String? risk,
    String? subCategory,
    String? planType,
    String? optionType,
    double? minExpenseRatio,
    double? maxExpenseRatio,
    int page = 0,
    String sortBy = 'schemeName',
    String sortDirection = 'ASC',
  }) async {
    final normalizedQuery = query?.trim().toLowerCase() ?? '';
    final results = (await _schemes).where((scheme) {
      final matchesQuery =
          normalizedQuery.isEmpty ||
          scheme.schemeName.toLowerCase().contains(normalizedQuery) ||
          scheme.schemeCode.toLowerCase().contains(normalizedQuery) ||
          (scheme.isin?.toLowerCase().contains(normalizedQuery) ?? false) ||
          scheme.amcName.toLowerCase().contains(normalizedQuery) ||
          scheme.category.toLowerCase().contains(normalizedQuery);
      return matchesQuery &&
          (category == null || scheme.categoryCode == category) &&
          (amc == null || scheme.amcName == amc) &&
          (amcIds == null ||
              amcIds.isEmpty ||
              amcIds.contains(scheme.amcName)) &&
          (schemeClass == null || scheme.assetClass == schemeClass) &&
          (marketCap == null ||
              AmfiSchemeClassification.marketCap(scheme.category) ==
                  marketCap) &&
          (risk == null || scheme.riskometer == risk) &&
          (subCategory == null || scheme.subCategory == subCategory) &&
          (planType == null || scheme.planType == planType) &&
          (optionType == null || scheme.optionType == optionType) &&
          (minExpenseRatio == null ||
              (scheme.expenseRatio != null &&
                  scheme.expenseRatio! >= minExpenseRatio)) &&
          (maxExpenseRatio == null ||
              (scheme.expenseRatio != null &&
                  scheme.expenseRatio! <= maxExpenseRatio));
    }).toList();
    results.sort((first, second) {
      final comparison = switch (sortBy) {
        'latestNavDate' => (first.latestNavDate ?? '').compareTo(
          second.latestNavDate ?? '',
        ),
        'expenseRatio' => (first.expenseRatio ?? double.infinity).compareTo(
          second.expenseRatio ?? double.infinity,
        ),
        'aum' => (first.aum ?? 0).compareTo(second.aum ?? 0),
        _ => first.schemeName.compareTo(second.schemeName),
      };
      return sortDirection == 'DESC' ? -comparison : comparison;
    });
    return SchemePage(
      items: results,
      page: 0,
      totalPages: results.isEmpty ? 0 : 1,
      totalElements: results.length,
    );
  }

  @override
  Future<MutualFundScheme> details(String id) async =>
      _find(await _schemes, id);

  @override
  Future<NavHistory> navHistory(String id, {required String range}) async {
    final scheme = _find(await _schemes, id);
    return NavHistory(
      points: const [],
      mockData: false,
      dataSource: 'AMFI (captured latest-NAV sample; history not included)',
      navDate: scheme.latestNavDate,
      importedAt: scheme.sourceUpdatedAt,
    );
  }

  @override
  Future<List<PerformanceMetric>> performance(String id) async => const [];

  @override
  Future<List<MutualFundScheme>> compare(List<String> ids) async {
    final schemes = await _schemes;
    return ids.map((id) => _find(schemes, id)).toList(growable: false);
  }

  @override
  Future<List<MutualFundScheme>> watchlist() async {
    final schemes = await _schemes;
    return schemes
        .where((scheme) => _watchlist.contains(scheme.id))
        .toList(growable: false);
  }

  @override
  Future<void> addToWatchlist(String id) async {
    _find(await _schemes, id);
    _watchlist.add(id);
  }

  @override
  Future<void> removeFromWatchlist(String id) async {
    _watchlist.remove(id);
  }

  MutualFundScheme _find(List<MutualFundScheme> schemes, String id) =>
      schemes.firstWhere(
        (scheme) => scheme.id == id,
        orElse: () => throw StateError('Scheme not found in AMFI sample.'),
      );
}
