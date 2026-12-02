import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/services.dart';

import '../domain/amfi_scheme_classification.dart';
import '../domain/fund_browse_categories.dart';
import '../domain/mutual_fund_scheme.dart';
import 'mutual_fund_repository.dart';

class AmfiSampleMutualFundRepository implements MutualFundRepository {
  /// Sample advisor notes by browse subcategory (mock until advisors write them).
  static const _sampleAdvisorNotes = {
    'Large Cap':
        'A steady core holding in India’s largest companies, with '
        'smaller swings than mid or small cap funds.',
    'Mid Cap':
        'Adds growth from mid-sized companies for goals at least 7 '
        'years away.',
    'Small Cap':
        'A small, high-growth slice for long goals; expect big swings '
        'along the way.',
    'Multi Cap':
        'Invests across large, mid and small companies in set '
        'proportions, so one fund covers the whole market.',
    'Flexi Cap':
        'A core holding for long goals. It spreads across large, mid '
        'and small companies, so one fund can carry a 10 year goal.',
    'Large & Mid Cap':
        'Balances the stability of large companies with the '
        'growth of mid-sized ones.',
    'ELSS':
        'Saves tax under Section 80C while investing in equity. Money is '
        'locked in for 3 years.',
    'Index':
        'A low-cost way to match the market index without fund manager '
        'calls.',
    'Other Equity':
        'A focused equity strategy that complements your core '
        'funds.',
    'Gold': 'Adds gold to cushion your portfolio when equity markets fall.',
    'International':
        'Spreads your money beyond India across global '
        'companies.',
  };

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
            advisorNote:
                _sampleAdvisorNotes[record['browseSubcategory'] as String],
            exitLoad: record['browseSubcategory'] == 'ELSS'
                ? 'Nil (3 year lock-in)'
                : '1% within 1 year',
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
  /// The captured sample has only the latest NAV, so the history is a
  /// generated, clearly marked mock that ends at that NAV and follows the
  /// scheme's sample return for [range].
  @override
  Future<NavHistory> navHistory(String id, {required String range}) async {
    final scheme = _find(await _schemes, id);
    final latest = scheme.latestNav ?? 10;
    final years = switch (range) {
      '3Y' => 3,
      '5Y' => 5,
      _ => 1,
    };
    final fundRate = (scheme.returnFor('${years}Y') ?? 10) / 100;
    final benchmarkRate = fundRate - .02;
    final end = DateTime.parse(scheme.latestNavDate ?? '2026-01-01');
    final months = years * 12;
    final start = latest / math.pow(1 + fundRate, years);
    List<NavPoint> series(double rate, double phase) => [
      for (var month = 0; month <= months; month++)
        NavPoint(
          date: DateTime(end.year, end.month - months + month, end.day),
          nav:
              start *
              math.pow(1 + rate, month / 12) *
              (month == 0 || month == months
                  ? 1
                  : 1 + .025 * math.sin(month * .9 + phase)),
        ),
    ];
    return NavHistory(
      points: series(fundRate, 0),
      benchmark: series(benchmarkRate, 1.7),
      mockData: true,
      dataSource: 'Mock NAV history (sample, not real performance)',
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
