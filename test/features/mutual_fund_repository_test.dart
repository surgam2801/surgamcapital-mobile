import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:surgam_capital/features/mutual_funds/data/amfi_sample_mutual_fund_repository.dart';
import 'package:surgam_capital/features/mutual_funds/data/api_mutual_fund_repository.dart';
import 'package:surgam_capital/features/mutual_funds/data/mutual_fund_providers.dart';
import 'package:surgam_capital/features/mutual_funds/domain/amfi_scheme_classification.dart';
import 'package:surgam_capital/features/mutual_funds/domain/fund_browse_categories.dart';
import 'package:surgam_capital/features/mutual_funds/domain/mutual_fund_scheme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Explore uses the API by default', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(isAmfiSampleMode, isFalse);
    expect(
      container.read(mutualFundRepositoryProvider),
      isA<ApiMutualFundRepository>(),
    );
  });

  group('AmfiSampleMutualFundRepository', () {
    late AmfiSampleMutualFundRepository repository;

    setUp(() {
      repository = AmfiSampleMutualFundRepository();
    });

    test(
      'loads only captured AMFI schemes and preserves NAV provenance',
      () async {
        final result = await repository.search();
        final scheme = await repository.details('119769');

        expect(result.items, hasLength(103));
        expect(scheme.schemeName, 'Kotak Contra Fund');
        expect(scheme.schemeCode, '119769');
        expect(scheme.latestNav, 188.505);
        expect(scheme.latestNavDate, '2026-11-20');
        expect(scheme.dataSource, 'AMFI (captured sample)');
        expect(scheme.mockData, isFalse);
        expect(scheme.financialStatsAreMock, isTrue);
        expect(scheme.expenseRatio, 0.49);
      },
    );

    test(
      'groups all captured schemes and filters Equity subcategories',
      () async {
        final allSchemes = await repository.search();

        expect(allSchemes.items, hasLength(103));
        expect(
          allSchemes.items.every(
            (scheme) => FundBrowseCategories.groups.contains(scheme.assetClass),
          ),
          isTrue,
        );
        final totalByGroup = <String, int>{};
        for (final group in FundBrowseCategories.groups) {
          final filtered = await repository.search(schemeClass: group);
          totalByGroup[group] = filtered.totalElements;
          expect(
            filtered.items.every((scheme) => scheme.assetClass == group),
            isTrue,
          );
        }
        expect(totalByGroup['SIF'], 0);
        expect(
          totalByGroup.values.reduce((first, second) => first + second),
          103,
        );

        final largeCap = await repository.search(
          schemeClass: 'Equity',
          subCategory: 'Large Cap',
        );
        expect(largeCap.items, hasLength(2));
        expect(largeCap.items.map((scheme) => scheme.schemeName).toSet(), {
          'Axis Large Cap Fund',
          'Taurus Large Cap Fund',
        });
      },
    );

    test('every AMFI category has one selectable captured scheme', () async {
      final categories = await repository.categories();
      final contraCategory = categories.singleWhere(
        (option) => option.name == 'Equity Scheme - Contra Fund',
      );
      final result = await repository.search(
        category: contraCategory.code,
        planType: 'DIRECT',
      );

      expect(categories, hasLength(103));
      expect(categories.map((option) => option.code).toSet(), hasLength(103));
      expect(result.items, hasLength(1));
      expect(result.items.single.category, "Equity Scheme - Contra Fund");
      expect(result.items.single.categoryCode, contraCategory.code);
      expect(result.items.single.planType, 'DIRECT');
    });

    test('scheme-class and market-cap filters use category labels', () async {
      final equity = await repository.search(schemeClass: 'Equity');
      final largeCap = await repository.search(marketCap: 'Large Cap');

      expect(equity.items, isNotEmpty);
      expect(
        equity.items.every((scheme) => scheme.assetClass == 'Equity'),
        isTrue,
      );
      expect(largeCap.items, isNotEmpty);
      expect(
        largeCap.items.every(
          (scheme) =>
              AmfiSchemeClassification.marketCap(scheme.category) ==
              'Large Cap',
        ),
        isTrue,
      );
    });

    test('multiple AMC selections are combined as OR filters', () async {
      final amcs = await repository.amcs();
      final selected = amcs.take(2).map((amc) => amc.code).toList();
      final result = await repository.search(amcIds: selected);

      expect(selected, hasLength(2));
      expect(result.items, isNotEmpty);
      expect(
        result.items.every((scheme) => selected.contains(scheme.amcName)),
        isTrue,
      );
    });

    test('watchlist saves are idempotent and removable', () async {
      await repository.addToWatchlist('119769');
      await repository.addToWatchlist('119769');
      expect(await repository.watchlist(), hasLength(1));

      await repository.removeFromWatchlist('119769');
      expect(await repository.watchlist(), isEmpty);
    });

    test(
      'NAV history is a marked mock that ends at the captured NAV',
      () async {
        final history = await repository.navHistory('119769', range: '3Y');

        expect(history.mockData, isTrue);
        expect(history.dataSource, contains('Mock'));
        expect(history.points, hasLength(37));
        expect(history.points.last.nav, closeTo(188.505, 0.0001));
        expect(history.benchmark, hasLength(37));
        expect(history.benchmark.first.nav, history.points.first.nav);
      },
    );
  });

  group('AmfiSchemeClassification', () {
    test('exposes the browse groups and Equity subcategories in order', () {
      expect(FundBrowseCategories.groups, [
        'Equity',
        'Debt',
        'Hybrid',
        'SIF',
        'Other',
      ]);
      expect(FundBrowseCategories.subcategories['Equity']!.take(6), [
        'Large Cap',
        'Mid Cap',
        'Small Cap',
        'Multi Cap',
        'Flexi Cap',
        'Large & Mid Cap',
      ]);
      expect(FundBrowseCategories.comingSoonGroups, {'Debt', 'Hybrid', 'SIF'});
    });

    test('classifies AMFI scheme categories into requested groups', () {
      expect(
        AmfiSchemeClassification.schemeClass('Equity Scheme - ELSS'),
        'ELSS',
      );
      expect(
        AmfiSchemeClassification.schemeClass('Overseas Fund'),
        'International',
      );
      expect(AmfiSchemeClassification.schemeClass('Gold ETF'), 'Gold');
      expect(
        AmfiSchemeClassification.schemeClass('Debt Scheme - Liquid Fund'),
        'Liquid',
      );
      expect(AmfiSchemeClassification.schemeClass('Index Fund'), 'Index');
      expect(AmfiSchemeClassification.schemeClass('Hybrid ETF'), 'Hybrid');
      expect(AmfiSchemeClassification.schemeClass('Debt ETF'), 'Index');
      expect(
        AmfiSchemeClassification.schemeClass('Equity Scheme - Large Cap'),
        'Equity',
      );
      expect(
        AmfiSchemeClassification.schemeClass('Debt Scheme - Gilt'),
        'Debt',
      );
      expect(
        AmfiSchemeClassification.schemeClass('Hybrid Scheme - Balanced'),
        'Hybrid',
      );
      expect(
        AmfiSchemeClassification.schemeClass(
          'Growth',
          schemeName: 'ICICI Prudential Blended Plan A',
        ),
        'Hybrid',
      );
      expect(
        AmfiSchemeClassification.schemeClass(
          'Income',
          schemeName: 'ICICI Prudential Child Care -Study Plan',
        ),
        'Hybrid',
      );
      expect(
        AmfiSchemeClassification.schemeClass(
          'Other Scheme - FoF Domestic',
          schemeName: 'Aditya Birla Sun Life Aggressive Hybrid Omni FOF',
        ),
        'Hybrid',
      );
      expect(
        AmfiSchemeClassification.schemeClass(
          'Other Scheme - Other ETFs',
          schemeName: 'Nippon India ETF Nifty 1D Rate Liquid BeES',
        ),
        'Liquid',
      );
      expect(
        AmfiSchemeClassification.schemeClass(
          'Fund of Funds Scheme (Domestic)',
          schemeName: 'Aditya Birla Sun Life Silver ETF FOF',
        ),
        'Gold',
      );
      expect(AmfiSchemeClassification.schemeClass('Other Scheme'), 'Other');
    });

    test('only exposes market-cap styles present in the category name', () {
      expect(
        AmfiSchemeClassification.marketCap('Equity Scheme - Large Cap Fund'),
        'Large Cap',
      );
      expect(
        AmfiSchemeClassification.marketCap(
          'Equity Scheme - Large & Mid Cap Fund',
        ),
        'Large & Mid Cap',
      );
      expect(
        AmfiSchemeClassification.marketCap('Debt Scheme - Liquid Fund'),
        isNull,
      );
    });
  });

  test('comparison selection never exceeds four schemes', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final selection = container.read(comparisonSelectionProvider.notifier);

    for (var index = 0; index < 5; index++) {
      selection.toggle(_scheme('$index'));
    }

    expect(container.read(comparisonSelectionProvider), hasLength(4));
    selection.toggle(_scheme('0'));
    expect(container.read(comparisonSelectionProvider), hasLength(3));
  });
}

MutualFundScheme _scheme(String id) => MutualFundScheme(
  id: id,
  schemeCode: id,
  schemeName: 'Test scheme $id',
  amcName: 'Test AMC',
  category: 'Test',
  categoryCode: 'TEST',
  assetClass: 'Equity',
  planType: 'REGULAR',
  optionType: 'GROWTH',
  schemeStatus: 'ACTIVE',
  mockData: true,
);
