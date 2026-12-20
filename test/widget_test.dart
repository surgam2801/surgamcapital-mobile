import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:surgam_capital/features/profile/domain/risk_profile.dart';
import 'package:surgam_capital/core/errors/app_exception.dart';
import 'package:surgam_capital/core/widgets/app_shell.dart';
import 'package:surgam_capital/app.dart';
import 'package:surgam_capital/core/routing/app_router.dart';
import 'package:surgam_capital/core/routing/app_routes.dart';
import 'package:surgam_capital/core/theme/app_colors.dart';
import 'package:surgam_capital/core/theme/theme_choice.dart';
import 'package:surgam_capital/features/assistant/data/assistant_repository.dart';
import 'package:surgam_capital/l10n/l10n.dart';
import 'package:surgam_capital/features/authentication/application/auth_state.dart';
import 'package:surgam_capital/features/authentication/data/token_storage.dart';
import 'package:surgam_capital/features/fund_scoring/data/fund_review.dart';
import 'package:surgam_capital/features/invest/data/invest_repository.dart';
import 'package:surgam_capital/features/invest/data/mock_invest_repository.dart';
import 'package:surgam_capital/features/invest/domain/exchange_setup.dart';
import 'package:surgam_capital/features/invest/domain/invest_order.dart';
import 'package:surgam_capital/features/mutual_funds/data/amfi_sample_mutual_fund_repository.dart';
import 'package:surgam_capital/features/mutual_funds/domain/mutual_fund_scheme.dart';
import 'package:surgam_capital/features/mutual_funds/presentation/mutual_fund_scheme_card_summary.dart';
import 'package:surgam_capital/features/onboarding/data/mock_onboarding_repository.dart';
import 'package:surgam_capital/features/onboarding/data/onboarding_providers.dart';
import 'package:surgam_capital/features/onboarding/domain/onboarding_application.dart';
import 'package:surgam_capital/features/onboarding/presentation/onboarding_screen.dart';
import 'package:surgam_capital/features/portfolio/presentation/holding_detail_screen.dart';
import 'package:surgam_capital/features/portfolio/presentation/order_details_sheet.dart';
import 'package:surgam_capital/features/portfolio/presentation/portfolio_records_screens.dart';
import 'package:surgam_capital/features/profile/domain/investor_profile.dart';

import 'support/fakes.dart';

Widget testApp({TokenStorage? tokenStorage}) {
  return ProviderScope(
    overrides: testOverrides(tokenStorage: tokenStorage),
    child: const SurgamCapitalApp(),
  );
}

void main() {
  test('database-shaped scheme JSON is not marked as mock stats', () {
    final scheme = MutualFundScheme.fromJson({
      'id': 'scheme-1',
      'schemeCode': '12345',
      'schemeName': 'Sample Scheme',
      'amcName': 'Sample AMC',
      'category': 'Equity',
      'categoryCode': 'EQUITY',
      'assetClass': 'Equity',
      'planType': 'DIRECT',
      'optionType': 'GROWTH',
      'schemeStatus': 'ACTIVE',
    });

    expect(scheme.financialStatsAreMock, isFalse);
  });

  testWidgets('AMFI sample loads clearly marked mock scheme metrics', (
    tester,
  ) async {
    final page = await tester.runAsync(
      () => AmfiSampleMutualFundRepository().search(),
    );
    if (page == null) {
      throw StateError('AMFI sample metrics did not load.');
    }

    expect(page.totalElements, 103);
    for (final scheme in page.items) {
      expect(scheme.financialStatsAreMock, isTrue);
      expect(scheme.riskometer, isNotEmpty);
      expect(scheme.expenseRatio, isNotNull);
      expect(scheme.minimumSip, isNotNull);
      for (final period in const ['3Y', '5Y']) {
        final metrics = scheme.performance.where(
          (metric) => metric.period == period,
        );
        expect(metrics, hasLength(1));
        expect(metrics.single.status, 'AVAILABLE');
        expect(metrics.single.value, isNotNull);
        expect(metrics.single.dataSource, 'MOCK_PREVIEW');
      }
    }
  });

  testWidgets('scheme cards show available return and investment metrics', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const scheme = MutualFundScheme(
      id: 'scheme-1',
      schemeCode: '12345',
      schemeName: 'Sample Flexi Cap Fund',
      amcName: 'Sample AMC',
      category: 'Equity',
      categoryCode: 'EQUITY',
      assetClass: 'Equity',
      planType: 'REGULAR',
      optionType: 'GROWTH',
      riskometer: 'VERY_HIGH',
      schemeStatus: 'ACTIVE',
      mockData: false,
      expenseRatio: 1.6,
      minimumSip: 500,
      corePick: true,
      performance: [
        PerformanceMetric(
          period: '3Y',
          value: 16.1,
          status: 'AVAILABLE',
          methodology: 'NAV_BASED_CAGR',
          distributionsIncluded: false,
        ),
        PerformanceMetric(
          period: '5Y',
          value: 15.4,
          status: 'AVAILABLE',
          methodology: 'NAV_BASED_CAGR',
          distributionsIncluded: false,
        ),
      ],
    );
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Padding(
            padding: EdgeInsets.all(12),
            child: MutualFundSchemeCardSummary(scheme: scheme),
          ),
        ),
      ),
    );

    expect(find.text('Core Pick'), findsOneWidget);
    expect(find.text('Regular plan · Growth · Very high risk'), findsOneWidget);
    expect(find.text('3Y 16.1%'), findsOneWidget);
    expect(find.text('5Y 15.4%'), findsOneWidget);
    expect(find.text('Expense 1.6%'), findsOneWidget);
    expect(find.text('Min SIP ₹500'), findsOneWidget);
    final schemeName = tester.widget<Text>(find.text('Sample Flexi Cap Fund'));
    expect(schemeName.style?.fontSize, 14);
    final metric = tester.widget<Text>(find.text('3Y 16.1%'));
    final metricSpans = (metric.textSpan! as TextSpan).children!;
    expect(metricSpans.first.style?.fontSize, 11);
    expect(metricSpans.last.style?.fontSize, 11);
    expect(tester.takeException(), isNull);
  });

  testWidgets('landing page renders public content', (tester) async {
    await tester.pumpWidget(testApp());
    await tester.pumpAndSettle();
    expect(find.textContaining('Invest with Clarity'), findsWidgets);
    expect(find.text('Learn before you invest'), findsOneWidget);
    expect(find.text('Your Investment Journey'), findsNothing);
    expect(find.text('Making Mutual Fund Investing Easier'), findsNothing);
    expect(find.text('Explore without an account'), findsNothing);
    expect(find.text('See the NAV date and source'), findsNothing);
    expect(find.text('Learn at your own pace'), findsNothing);
    expect(find.text('Goals'), findsWidgets);
    expect(find.byKey(const ValueKey('landing-sign-in')), findsOneWidget);
    expect(find.byKey(const ValueKey('landing-sign-up')), findsOneWidget);
    expect(find.byKey(const ValueKey('app-nav-home')), findsOneWidget);
    expect(find.byKey(const ValueKey('app-nav-explore')), findsOneWidget);
    expect(find.byKey(const ValueKey('app-nav-goals')), findsOneWidget);
    expect(find.byKey(const ValueKey('app-nav-learn')), findsOneWidget);
    expect(find.byKey(const ValueKey('app-nav-portfolio')), findsNothing);
    expect(find.byKey(const ValueKey('app-nav-profile')), findsNothing);
  });

  testWidgets('landing hero buttons align and sign up matches Explore size', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(testApp());
    await tester.pumpAndSettle();

    final actionRow = find.byKey(const ValueKey('landing-primary-actions-row'));
    final buttons = find.descendant(
      of: actionRow,
      matching: find.byType(OutlinedButton),
    );
    expect(buttons, findsNWidgets(2));
    expect(
      tester.getRect(buttons.at(0)).top,
      tester.getRect(buttons.at(1)).top,
    );
    final signUpButton = find.descendant(
      of: find.byKey(const ValueKey('landing-sign-up-hero')),
      matching: find.byType(ElevatedButton),
    );
    expect(signUpButton, findsOneWidget);
    expect(
      tester.getSize(signUpButton).width,
      closeTo(tester.getSize(buttons.at(0)).width, 0.01),
    );
    expect(
      tester.getSize(signUpButton).height,
      closeTo(tester.getSize(buttons.at(0)).height, 0.01),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('signed-out navigation keeps public routes and auth actions', (
    tester,
  ) async {
    await tester.pumpWidget(testApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('app-nav-explore')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('explore-search')), findsOneWidget);
    expect(find.byKey(const ValueKey('app-auth-sign-in')), findsOneWidget);
    expect(find.byKey(const ValueKey('app-auth-sign-up')), findsOneWidget);
    expect(find.byKey(const ValueKey('app-nav-portfolio')), findsNothing);
    expect(find.byKey(const ValueKey('app-nav-profile')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('app-nav-goals')));
    await tester.pumpAndSettle();
    expect(find.text('Plan your investments'), findsOneWidget);
    expect(find.byKey(const ValueKey('app-auth-sign-in')), findsOneWidget);
    expect(find.byKey(const ValueKey('app-auth-sign-up')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('app-nav-learn')));
    await tester.pumpAndSettle();
    expect(find.text('Mutual fund education'), findsOneWidget);
    expect(find.byKey(const ValueKey('app-auth-sign-in')), findsOneWidget);
    expect(find.byKey(const ValueKey('app-auth-sign-up')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('app-nav-home')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Invest with Clarity'), findsWidgets);
  });

  testWidgets('mobile screens expose sign in and sign up in the app bar menu', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(testApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('app-nav-explore')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('app-auth-menu')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('app-auth-menu')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('app-auth-sign-in')), findsOneWidget);
    expect(find.byKey(const ValueKey('app-auth-sign-up')), findsOneWidget);
  });

  testWidgets('mock login reaches OTP without an API server', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: testOverrides(),
        child: const SurgamCapitalApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('landing-sign-in')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('username-field')), 'investor');
    await tester.enterText(find.byKey(const Key('password-field')), 'example');
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('otp-field')), findsOneWidget);
    expect(find.text('Unable to start login. Please try again.'), findsNothing);
    expect(find.textContaining('verification code sent'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('landing feature cards use compact horizontal carousels', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(testApp());
    await tester.pumpAndSettle();

    final articleListFinder = find.byKey(
      const ValueKey('landing-article-list'),
    );
    final whyListFinder = find.byKey(const ValueKey('landing-why-list'));
    expect(
      tester.widget<ListView>(articleListFinder).scrollDirection,
      Axis.horizontal,
    );
    expect(
      tester.widget<ListView>(whyListFinder).scrollDirection,
      Axis.horizontal,
    );
    final articleCard = find.ancestor(
      of: find.text('Mutual Fund Basics'),
      matching: find.byType(Card),
    );
    final investorCard = find.ancestor(
      of: find.text('Investor-focused'),
      matching: find.byType(Card),
    );
    final articleCardHeight = tester.getSize(articleCard.first).height;
    final whyCardHeight = tester.getSize(investorCard.first).height;
    expect(articleCardHeight, whyCardHeight);
    expect(
      tester
          .getSize(find.byKey(const ValueKey('landing-article-carousel')))
          .height,
      articleCardHeight,
    );
    expect(
      tester.getSize(find.byKey(const ValueKey('landing-why-carousel'))).height,
      whyCardHeight,
    );

    final articleSummary = tester.getRect(
      find.text('Understand pooling, units and professional fund management.'),
    );
    final readMore = tester.getRect(find.text('Read more').first);
    expect(readMore.top - articleSummary.bottom, lessThan(6));

    await tester.ensureVisible(articleListFinder);
    await tester.drag(articleListFinder, const Offset(-1200, 0));
    await tester.pumpAndSettle();
    expect(find.text('Portfolio Diversification'), findsOneWidget);

    await tester.ensureVisible(whyListFinder);
    await tester.drag(whyListFinder, const Offset(-650, 0));
    await tester.pumpAndSettle();
    expect(find.text('Educational resources'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('mobile app applies compact readable typography', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(testApp());
    await tester.pumpAndSettle();

    final context = tester.element(find.text('Learn before you invest'));
    expect(Theme.of(context).textTheme.headlineLarge?.fontSize, 30);
    expect(Theme.of(context).textTheme.headlineSmall?.fontSize, 22);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const ValueKey('app-nav-goals')));
    await tester.pumpAndSettle();
    expect(find.text('Plan your investments'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('calculator-retirement')));
    await tester.tap(find.byKey(const Key('calculator-retirement')));
    await tester.pumpAndSettle();
    expect(find.text('Plan a goal'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('mobile portfolio layout has no overflow', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final tokenStorage = FakeTokenStorage();
    await tokenStorage.saveTokens(
      accessToken: 'access',
      refreshToken: 'refresh',
    );
    await tester.pumpWidget(testApp(tokenStorage: tokenStorage));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('app-nav-portfolio')));
    await tester.pumpAndSettle();

    expect(find.textContaining('No holdings yet'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('login form validates required fields', (tester) async {
    await tester.pumpWidget(testApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('landing-sign-in')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign in').last);
    await tester.pumpAndSettle();
    expect(find.text('Username cannot be empty'), findsOneWidget);
    expect(find.text('Password cannot be empty'), findsOneWidget);
  });

  testWidgets('password visibility toggle changes obscure state', (
    tester,
  ) async {
    await tester.pumpWidget(testApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('landing-sign-in')));
    await tester.pumpAndSettle();
    final password = find.byKey(const Key('password-field'));
    expect(
      find.descendant(
        of: password,
        matching: find.byIcon(Icons.visibility_outlined),
      ),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('password-toggle')));
    await tester.pump();
    expect(
      find.descendant(
        of: password,
        matching: find.byIcon(Icons.visibility_off_outlined),
      ),
      findsOneWidget,
    );
  });

  testWidgets('landing navigates to registration entry', (tester) async {
    await tester.pumpWidget(testApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('landing-sign-up-hero')));
    await tester.pumpAndSettle();
    expect(find.text('Create your investor account'), findsOneWidget);
    expect(
      find.textContaining('Complete KYC with your PAN and Aadhaar'),
      findsOneWidget,
    );
  });

  testWidgets('investor home redirects to login without a stored session', (
    tester,
  ) async {
    final container = ProviderContainer(overrides: testOverrides());
    addTearDown(container.dispose);
    final router = container.read(appRouterProvider);
    router.go(AppRoutes.dashboard);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
  });

  for (final kycComplete in [false, true]) {
    testWidgets(
      'stored session opens ${kycComplete ? 'the portfolio' : 'the investor home'} '
      'when KYC is ${kycComplete ? 'complete' : 'not done'}',
      (tester) async {
        final tokenStorage = FakeTokenStorage();
        await tokenStorage.saveTokens(
          accessToken: 'access',
          refreshToken: 'refresh',
        );
        final kyc = MockOnboardingRepository();
        if (kycComplete) {
          // The mock imitates network delay, so run it outside fake time.
          await tester.runAsync(
            () async => kyc.startKyc(
              application: await kyc.startOrResume(),
              pan: MockOnboardingRepository.existingKycPan,
              aadhaarNumber: '234567891234',
            ),
          );
        }
        final container = ProviderContainer(
          overrides: testOverrides(tokenStorage: tokenStorage, onboarding: kyc),
        );
        addTearDown(container.dispose);
        final router = container.read(appRouterProvider);
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp.router(routerConfig: router),
          ),
        );
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
        await tester.pumpAndSettle();

        expect(
          kycComplete
              ? find.textContaining('No holdings yet')
              : find.text('Welcome to your investor home'),
          findsOneWidget,
        );
      },
    );
  }

  testWidgets('public fund browsing follows the category hierarchy', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final container = ProviderContainer(overrides: testOverrides());
    addTearDown(container.dispose);
    final router = container.read(appRouterProvider);
    router.go(AppRoutes.explore);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Explore'), findsWidgets);
    expect(find.byKey(const ValueKey('explore-search')), findsOneWidget);
    expect(find.byKey(const ValueKey('explore-insurance')), findsNothing);
    expect(find.byKey(const ValueKey('explore-fd-rd')), findsNothing);
    expect(
      tester.getSize(find.byKey(const ValueKey('explore-search'))).height,
      greaterThanOrEqualTo(48),
    );
    expect(find.byKey(const ValueKey('explore-mutual-funds')), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('explore-coming-soon')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      find.text("Insurance and FD/RD aren't available yet"),
      findsOneWidget,
    );
    expect(find.text('Coming soon'), findsNothing);
    expect(find.text('Featured mutual funds'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('explore-mutual-funds')));
    await tester.pumpAndSettle();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pumpAndSettle();
    // Mutual Funds opens with Equity already selected; Back returns to Explore.
    expect(find.text('Equity categories'), findsOneWidget);
    expect(
      tester
          .widget<AppPillTab>(
            find.byKey(const ValueKey('explore-fund-group-tab-Equity')),
          )
          .selected,
      isTrue,
    );
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('explore-mutual-funds')), findsOneWidget);

    // Without a preselected group the fund browser starts at the category list.
    router.go(AppRoutes.schemeDiscovery);
    await tester.pumpAndSettle();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Mutual Funds'), findsWidgets);
    expect(find.byKey(const ValueKey('scheme-search')), findsOneWidget);
    expect(
      tester.getSize(find.byKey(const ValueKey('scheme-search'))).height,
      closeTo(32 * 1.3, 0.1),
    );
    // Only builds with the bundled AMFI sample say that stats are mock.
    expect(find.byKey(const ValueKey('explore-source-note')), findsNothing);
    expect(find.byKey(const ValueKey('explore-product-tabs')), findsOneWidget);
    expect(
      tester
          .widget<AppPillTab>(
            find.byKey(const ValueKey('explore-product-tab-Insurance')),
          )
          .onTap,
      isNull,
    );
    expect(find.byKey(const ValueKey('explore-fund-group-tabs')), findsNothing);
    expect(find.text('Featured mutual funds'), findsOneWidget);
    expect(
      tester
          .getSize(find.byKey(const ValueKey('featured-funds-carousel')))
          .height,
      lessThan(105),
    );
    final featuredFundCard = find
        .ancestor(
          of: find.text('360 ONE Flexicap Fund'),
          matching: find.byType(Card),
        )
        .first;
    expect(
      find.descendant(
        of: featuredFundCard,
        matching: find.byIcon(Icons.arrow_forward_rounded),
      ),
      findsNothing,
    );
    expect(find.byKey(const ValueKey('browse-group-Equity')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('browse-group-Equity')),
        matching: find.byIcon(Icons.arrow_forward_rounded),
      ),
      findsNothing,
    );
    expect(find.text('Coming soon'), findsNWidgets(3));
    await tester.tap(find.byKey(const ValueKey('browse-group-Equity')));
    await tester.pumpAndSettle();
    expect(find.text('Equity categories'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('explore-fund-group-tabs')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('explore-fund-subcategory-tabs')),
      findsNothing,
    );
    expect(find.byKey(const ValueKey('explore-product-tabs')), findsNothing);
    await tester.tap(
      find.byKey(const ValueKey('explore-fund-group-tab-Equity')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Equity categories'), findsOneWidget);
    expect(find.byKey(const ValueKey('scheme-search')), findsOneWidget);
    expect(
      tester
          .widget<AppPillTab>(
            find.byKey(const ValueKey('explore-fund-group-tab-Equity')),
          )
          .selected,
      isTrue,
    );
    expect(
      find.byKey(const ValueKey('explore-fund-subcategory-tabs')),
      findsNothing,
    );
    await tester.tap(find.byKey(const ValueKey('explore-fund-group-tab-Debt')));
    await tester.pumpAndSettle();
    expect(find.text('Debt fund browsing is coming soon.'), findsOneWidget);
    await tester.tap(
      find.byKey(const ValueKey('explore-fund-group-tab-Equity')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Equity categories'), findsOneWidget);
    expect(
      tester
          .getSize(find.byKey(const ValueKey('browse-subcategory-Large Cap')))
          .height,
      closeTo(36 * 1.3, 0.1),
    );
    expect(find.text('Featured mutual funds'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('browse-subcategory-Large Cap')),
      findsOneWidget,
    );
    await tester.enterText(find.byKey(const ValueKey('scheme-search')), 'Axis');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.text('Search results'), findsOneWidget);
    expect(find.text('Axis Large Cap Fund'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_outward_rounded), findsNothing);
    final schemeResultCard = find
        .ancestor(
          of: find.text('Axis Large Cap Fund'),
          matching: find.byType(Card),
        )
        .first;
    // Includes the row with the watchlist button.
    expect(tester.getSize(schemeResultCard).height, lessThan(160));
    // Only funds the API marks as a core pick show the badge.
    expect(
      find.descendant(of: schemeResultCard, matching: find.text('Core Pick')),
      findsNothing,
    );
    final metricRow = find.descendant(
      of: schemeResultCard,
      matching: find.byKey(const ValueKey('scheme-card-metrics-row')),
    );
    final compareButton = find.descendant(
      of: schemeResultCard,
      matching: find.byTooltip('Compare'),
    );
    expect(metricRow, findsOneWidget);
    expect(compareButton, findsOneWidget);
    expect(
      tester.getRect(metricRow).center.dy,
      closeTo(tester.getRect(compareButton).center.dy, 0.1),
    );
    expect(find.text('Direct plan · Growth · Very high risk'), findsWidgets);
    expect(find.textContaining('3Y'), findsWidgets);
    expect(find.textContaining('5Y'), findsWidgets);
    expect(find.textContaining('Expense'), findsWidgets);
    expect(find.textContaining('Min SIP'), findsWidgets);
    expect(
      find.byKey(const ValueKey('explore-fund-group-tabs')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('explore-fund-subcategory-tabs')),
      findsNothing,
    );
    await tester.tap(find.byKey(const ValueKey('scheme-search-clear')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('browse-subcategory-Large Cap')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Axis Large Cap Fund'), findsOneWidget);
    expect(find.text('Taurus Large Cap Fund'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('explore-fund-subcategory-tabs')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('explore-fund-group-tabs')), findsNothing);
    expect(find.byKey(const ValueKey('explore-product-tabs')), findsNothing);
    expect(find.text('All AMCs'), findsOneWidget);
    expect(find.text('Filters'), findsOneWidget);
    expect(find.textContaining('DEMO DATA'), findsNothing);
    expect(find.text('Explore'), findsOneWidget);
    expect(find.text('Portfolio'), findsNothing);
    expect(find.text('Goals'), findsOneWidget);
    expect(find.text('Profile'), findsNothing);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Learn'), findsOneWidget);
    expect(find.byKey(const ValueKey('app-auth-menu')), findsOneWidget);
    expect(find.text('Saved'), findsNothing);
    expect(tester.takeException(), isNull);
    expect(find.text('Welcome back'), findsNothing);

    await tester.tap(
      find.byKey(const ValueKey('explore-fund-subcategory-tab-Mid Cap')),
    );
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<AppPillTab>(
            find.byKey(const ValueKey('explore-fund-subcategory-tab-Mid Cap')),
          )
          .selected,
      isTrue,
    );
    await tester.tap(
      find.byKey(const ValueKey('explore-fund-subcategory-tab-Large Cap')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Taurus Large Cap Fund'), findsOneWidget);
  });

  testWidgets('Explore search opens matching schemes', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final container = ProviderContainer(overrides: testOverrides());
    addTearDown(container.dispose);
    final router = container.read(appRouterProvider);
    router.go(AppRoutes.explore);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('explore-search')),
      'Kotak Contra Fund',
    );
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();

    expect(find.text('Search results'), findsOneWidget);
    expect(
      tester
          .widget<TextField>(find.byKey(const ValueKey('scheme-search')))
          .controller
          ?.text,
      'Kotak Contra Fund',
    );
    expect(find.text('Kotak Contra Fund').last, findsOneWidget);
    expect(find.byKey(const ValueKey('scheme-search')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('calculators are public and have goal and investment tools', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(480, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final container = ProviderContainer(overrides: testOverrides());
    addTearDown(container.dispose);
    final router = container.read(appRouterProvider);
    router.go(AppRoutes.calculators);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    expect(find.text('Plan your investments'), findsOneWidget);
    expect(
      find.text(
        'Explore your financial goals and understand how your investments could grow.',
      ),
      findsNothing,
    );
    expect(
      find.text('Compare regular contributions and one-time investing.'),
      findsNothing,
    );
    expect(find.text('Retirement'), findsOneWidget);
    expect(find.text('SIP calculator'), findsOneWidget);
    expect(find.text('Lumpsum calculator'), findsOneWidget);
    expect(find.text('Welcome back'), findsNothing);
    expect(
      tester.getSize(find.byKey(const Key('calculator-retirement'))).width,
      lessThan(160),
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('calculator-retirement')),
        matching: find.byIcon(Icons.arrow_forward_rounded),
      ),
      findsNothing,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('calculator-sip')),
        matching: find.byIcon(Icons.arrow_forward_rounded),
      ),
      findsNothing,
    );

    await tester.tap(find.text('Retirement'));
    await tester.pumpAndSettle();
    expect(find.text('Plan a goal'), findsOneWidget);
    expect(
      tester
          .widget<AppPillTab>(
            find.byKey(const ValueKey('calculator-tool-tab-retirement')),
          )
          .selected,
      isTrue,
    );
    expect(find.text('Goal amount today'), findsOneWidget);
    expect(find.text('Time horizon'), findsOneWidget);
    expect(find.text('Expected annual return'), findsOneWidget);
    expect(find.text('Expected annual inflation'), findsOneWidget);
    expect(find.text('Your assumptions'), findsNothing);
    expect(find.text('Existing savings'), findsNothing);
    expect(find.text('Monthly investment already planned'), findsNothing);
    expect(find.text('Projected growth'), findsNothing);
    expect(find.text('Year-wise illustration'), findsNothing);
    expect(find.text('Projected corpus'), findsWidgets);
    expect(find.text('Goal cost in 10 years'), findsNothing);
    expect(find.text('SIP needed'), findsNothing);
    expect(find.text('Suggested mix for a 10 year goal'), findsNothing);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byKey(const ValueKey('goal-ask-advisor')), findsOneWidget);
    expect(find.byKey(const ValueKey('goal-build-plan')), findsOneWidget);
    expect(
      find.textContaining('Past performance does not guarantee'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const ValueKey('goal-ask-advisor')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('sakhi-input')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('horizontal calculator tabs switch tools with fresh defaults', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(480, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final container = ProviderContainer(overrides: testOverrides());
    addTearDown(container.dispose);
    final router = container.read(appRouterProvider);
    router.go('${AppRoutes.calculator}/retirement');
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Plan a goal'), findsOneWidget);
    expect(find.byKey(const ValueKey('calculator-tool-tabs')), findsOneWidget);

    final goalAmount = find.byWidgetPredicate(
      (widget) => widget is TextField && widget.controller?.text == '2500000',
    );
    expect(goalAmount, findsOneWidget);
    await tester.enterText(goalAmount, '1234567');
    await tester.pumpAndSettle();

    await tester.drag(
      find.byKey(const ValueKey('calculator-tool-tabs')),
      const Offset(-1600, 0),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('calculator-tool-tab-sip')));
    await tester.pumpAndSettle();

    expect(find.text('Investment calculators'), findsOneWidget);
    expect(find.text('Monthly SIP'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) => widget is TextField && widget.controller?.text == '15000',
      ),
      findsOneWidget,
    );

    await tester.drag(
      find.byKey(const ValueKey('calculator-tool-tabs')),
      const Offset(1600, 0),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('calculator-tool-tab-education')),
    );
    await tester.pumpAndSettle();

    expect(find.text('Plan a goal'), findsOneWidget);
    expect(
      tester
          .widget<AppPillTab>(
            find.byKey(const ValueKey('calculator-tool-tab-education')),
          )
          .selected,
      isTrue,
    );
    expect(
      find.byWidgetPredicate(
        (widget) => widget is TextField && widget.controller?.text == '2500000',
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('scheme discovery errors stay visible without layout overflow', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: testOverrides(funds: _UnavailableMutualFundRepository()),
    );
    addTearDown(container.dispose);
    final router = container.read(appRouterProvider);
    router.go(AppRoutes.schemeDiscovery);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('browse-group-Equity')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('browse-group-Equity')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('browse-subcategory-Large Cap')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Unable to load schemes.'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text('Large Cap'),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('fund page shows NAV chart, advisor note, facts and actions', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    // The bundled catalog loads with real I/O, so load it outside fake time.
    final repository = AmfiSampleMutualFundRepository();
    await tester.runAsync(() => repository.details('119769'));
    final container = ProviderContainer(
      overrides: testOverrides(funds: repository),
    );
    addTearDown(container.dispose);
    final router = container.read(appRouterProvider);
    router.go('${AppRoutes.schemeDetail}/119769');
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pump();
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();

    expect(find.text('Kotak Contra Fund'), findsOneWidget);
    expect(find.text('NAV (sample)'), findsOneWidget);
    expect(find.text('₹188.5050'), findsOneWidget);
    expect(find.textContaining('% in 1Y'), findsOneWidget);
    expect(find.text('Why your advisor chose this'), findsOneWidget);
    expect(find.text('Exit load'), findsOneWidget);
    expect(find.text('Benchmark'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('nav-range-3Y')));
    await tester.pump();
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();
    expect(find.textContaining('% in 3Y'), findsOneWidget);

    // Investing needs KYC first.
    await tester.tap(find.text('Start a SIP'));
    await tester.pump();
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();
    expect(find.text('Complete KYC'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('empty portfolio says so and links to empty records', (
    tester,
  ) async {
    final container = await _openApp(tester, AppRoutes.portfolio);
    expect(find.textContaining('No holdings yet'), findsOneWidget);
    expect(find.text('XIRR —'), findsOneWidget);

    final router = container.read(appRouterProvider);
    for (final (route, title, message) in [
      (AppRoutes.portfolioHoldings, 'My holdings', 'No holdings yet'),
      (AppRoutes.portfolioSips, 'My SIPs', 'No SIPs yet'),
      (AppRoutes.portfolioOrders, 'Order history', 'No orders yet'),
      (
        AppRoutes.portfolioTransactions,
        'Transaction history',
        'No transactions yet',
      ),
      (AppRoutes.portfolioAllocation, 'Allocation', 'No holdings yet'),
    ]) {
      router.go(route);
      await tester.pumpAndSettle();
      expect(find.text(title), findsWidgets, reason: route);
      expect(find.textContaining(message), findsOneWidget, reason: route);
      expect(tester.takeException(), isNull, reason: route);
    }
  });

  testWidgets('portfolio shows the investor, values, returns and advisor', (
    tester,
  ) async {
    await _openApp(
      tester,
      AppRoutes.portfolio,
      portfolio: FakePortfolioRepository.withRecords(),
      profile: FakeProfileRepository(fullName: 'Asha Rao'),
    );
    expect(find.text('Asha Rao'), findsOneWidget);
    expect(find.text('₹1,70,000'), findsOneWidget);
    expect(find.text('Test Contra Fund'), findsOneWidget);
    // XIRR is null until there is enough history: a dash, not a number.
    expect(find.text('XIRR —'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('portfolio-return-toggle')));
    await tester.pumpAndSettle();
    expect(find.text('Absolute return 13.3%'), findsOneWidget);
    expect(find.text('Your advisor: Test Advisor'), findsOneWidget);
    expect(find.text('Next review: —'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Redeem lists only the investor\'s own holdings', (tester) async {
    final portfolio = FakePortfolioRepository.withRecords()..withFamily = true;
    await _openApp(tester, AppRoutes.portfolio, portfolio: portfolio);
    // The family view shows the spouse's fund...
    expect(find.text('Spouse Index Fund'), findsWidgets);
    await tester.tap(find.byKey(const ValueKey('portfolio-redeem')));
    await tester.pumpAndSettle();
    // ...but it cannot be redeemed from this account.
    final sheet = find.byType(BottomSheet);
    expect(
      find.descendant(of: sheet, matching: find.text('Test Contra Fund')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: sheet, matching: find.text('Spouse Index Fund')),
      findsNothing,
    );
  });

  testWidgets(
    'a paid order whose funds were refused says the money goes back',
    (tester) async {
      Future<void> open(PlacedOrder order) async {
        await tester.pumpWidget(
          ProviderScope(
            key: UniqueKey(),
            overrides: [
              ...testOverrides(),
              orderProvider(order.reference).overrideWith((ref) => order),
            ],
            child: MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Scaffold(
                body: Builder(
                  builder: (context) => TextButton(
                    onPressed: () => showOrderDetails(context, order.reference),
                    child: const Text('open'),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();
      }

      PlacedOrder order(OrderStatus status, List<OrderLine> lines) =>
          PlacedOrder(
            reference: 'SC-ORD-1',
            type: OrderType.lumpsum,
            status: status,
            lines: lines,
            createdAt: DateTime(2026, 12, 10),
            amount: 25000,
            payment: const OrderPayment(status: PaymentStatus.success),
          );

      await open(
        order(OrderStatus.failed, const [
          OrderLine(
            schemeName: 'Test Contra Fund',
            amount: 25000,
            reason: 'Scheme closed for purchase',
          ),
        ]),
      );
      expect(find.byKey(const ValueKey('order-refund-note')), findsOneWidget);
      expect(find.textContaining('₹25,000 you paid goes back'), findsOneWidget);

      await open(
        order(OrderStatus.successful, [
          OrderLine(
            schemeName: 'Test Contra Fund',
            amount: 25000,
            allottedUnits: 132.6,
            allottedNav: 188.5,
            allottedOn: DateTime(2026, 12, 11),
          ),
        ]),
      );
      expect(find.byKey(const ValueKey('order-refund-note')), findsNothing);
    },
  );

  testWidgets('portfolio load failure can be retried', (tester) async {
    final portfolio = FakePortfolioRepository()..failure = 'Server is down.';
    await _openApp(tester, AppRoutes.portfolio, portfolio: portfolio);
    expect(find.text('Server is down.'), findsOneWidget);

    portfolio.failure = null;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.textContaining('No holdings yet'), findsOneWidget);
  });

  testWidgets('signing in again opens the portfolio when KYC is complete', (
    tester,
  ) async {
    late final ProviderContainer container;
    final kyc = _SignedInOnlyOnboardingRepository(
      () => container.read(authenticatedProvider),
    );
    await _completeKyc(tester, kyc);
    container = await _openApp(
      tester,
      AppRoutes.landing,
      kyc: kyc,
      signedIn: false,
    );
    Future<void> signIn() async {
      await tester.tap(find.byKey(const ValueKey('landing-sign-in')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('username-field')),
        'investor',
      );
      await tester.enterText(
        find.byKey(const Key('password-field')),
        'example',
      );
      await tester.tap(find.text('Sign in'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('otp-field')), '123456');
      await tester.tap(find.text('Verify'));
      await tester.pumpAndSettle();
      expect(find.textContaining('No holdings yet'), findsOneWidget);
    }

    await signIn();
    container.read(appRouterProvider).go(AppRoutes.dashboard);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    await signIn();
  });

  const bseLike = ExchangeSetup(
    profileRequired: true,
    profileComplete: false,
    payAfterOrder: true,
    sip: SipCapabilities(stepUp: false, pauseUntilDate: false, resume: false),
    mandateTypes: ['ENACH'],
  );

  test('reads what the exchange allows, and allows everything when unsaid', () {
    final setup = ExchangeSetup.fromJson({
      'profileRequired': true,
      'profileComplete': false,
      'payAfterOrder': true,
      'sip': {'stepUp': false, 'pauseByCount': true, 'resume': false},
      'mandateTypes': ['ENACH'],
    });
    expect(setup.needsProfile, isTrue);
    expect(setup.sip.stepUp, isFalse);
    expect(setup.sip.resume, isFalse);
    expect(setup.sip.pauseByCount, isTrue);
    expect(setup.mandateTypes, ['ENACH']);
    // An older API sends none of this.
    final plain = ExchangeSetup.fromJson(null);
    expect(plain.needsProfile, isFalse);
    expect(plain.sip.resume, isTrue);
    expect(
      OrderLine.fromJson({
        'schemeName': 'F',
        'authUrl': 'https://example.test/c',
      }).authUrl,
      'https://example.test/c',
    );
  });

  testWidgets('an exchange that needs About you blocks investing until done', (
    tester,
  ) async {
    final container = await _openApp(
      tester,
      AppRoutes.dashboard,
      invest: MockInvestRepository(exchange: bseLike),
    );
    unawaited(
      container
          .read(appRouterProvider)
          .push(
            AppRoutes.invest,
            extra: InvestRequest.single(
              mode: InvestMode.sip,
              schemeId: '119769',
              schemeName: 'Kotak Contra Fund',
              assetClass: 'Equity',
              amount: 5000,
            ),
          ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('invest-profile-needed')), findsOneWidget);
    expect(find.text('Complete About you'), findsOneWidget);
    // This exchange cannot raise a SIP every year, so the choice is not offered.
    expect(find.text('Raise SIP 10% every year'), findsNothing);
    final confirm = tester.widget<ElevatedButton>(
      find.byKey(const ValueKey('invest-confirm')),
    );
    expect(confirm.onPressed, isNull);
  });

  testWidgets('a SIP offers only what the exchange allows', (tester) async {
    final portfolio = FakePortfolioRepository.withRecords()
      ..sipCapabilities = bseLike.sip;
    await _openApp(tester, AppRoutes.portfolioSips, portfolio: portfolio);
    await tester.tap(find.byKey(const ValueKey('sip-sip-1')));
    await tester.pumpAndSettle();
    // Pause by instalments is allowed here; pausing then shows no way to resume early.
    expect(find.byKey(const ValueKey('sip-pause')), findsOneWidget);
    await tester.tap(find.text('Pause SIP'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('sip-pause-confirm')));
    await tester.tap(find.byKey(const ValueKey('sip-pause-confirm')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('sip-resume')), findsNothing);
    expect(find.byKey(const ValueKey('sip-stop')), findsOneWidget);
  });

  testWidgets('a running SIP can be paused', (tester) async {
    await _openApp(
      tester,
      AppRoutes.portfolioSips,
      portfolio: FakePortfolioRepository.withRecords(),
    );
    await tester.tap(find.byKey(const ValueKey('sip-sip-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pause SIP'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('sip-pause-confirm')));
    await tester.tap(find.byKey(const ValueKey('sip-pause-confirm')));
    await tester.pumpAndSettle();
    expect(find.text('Resume SIP'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('investor home shows the KYC name and links to account screens', (
    tester,
  ) async {
    await _openApp(
      tester,
      AppRoutes.dashboard,
      profile: FakeProfileRepository(fullName: 'Asha Rao'),
    );
    expect(find.text('Welcome, Asha Rao'), findsOneWidget);
    for (final (key, title) in [
      ('profile-bank-accounts', 'Bank accounts'),
      ('profile-mandates', 'Mandates'),
      ('profile-nominees', 'Nominees'),
      ('profile-risk-profile', 'Client risk profile'),
      ('profile-fund-scoring', 'Fund scoring'),
    ]) {
      await tester.ensureVisible(find.byKey(ValueKey(key)));
      await tester.tap(find.byKey(ValueKey(key)));
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: find.byType(AppBar), matching: find.text(title)),
        findsOneWidget,
      );
      await tester.pageBack();
      await tester.pumpAndSettle();
    }
    expect(tester.takeException(), isNull);
  });

  for (final route in [
    AppRoutes.bankAccounts,
    AppRoutes.mandates,
    AppRoutes.nominees,
    AppRoutes.riskProfile,
    AppRoutes.fundScoring,
    AppRoutes.advisorChat,
  ]) {
    testWidgets('$route needs sign-in', (tester) async {
      await _openApp(tester, route, signedIn: false);
      expect(find.text('Welcome back'), findsOneWidget);
    });
  }

  testWidgets('bank account is checked; a failed check is explained', (
    tester,
  ) async {
    final profile = FakeProfileRepository()..nextCheck = BankStatus.failed;
    await _openApp(
      tester,
      AppRoutes.bankAccounts,
      profile: profile,
      kyc: await _completeKyc(tester),
    );
    expect(find.text('No bank account added yet.'), findsOneWidget);

    Future<void> submit(String number, String confirm) async {
      await tester.enterText(find.byKey(const ValueKey('bank-number')), number);
      await tester.enterText(
        find.byKey(const ValueKey('bank-number-confirm')),
        confirm,
      );
      await tester.enterText(
        find.byKey(const ValueKey('bank-ifsc')),
        'hdfc0001234',
      );
      await tester.ensureVisible(find.byKey(const ValueKey('bank-save')));
      await tester.tap(find.byKey(const ValueKey('bank-save')));
      await tester.pumpAndSettle();
    }

    await tester.tap(find.byKey(const ValueKey('bank-add')));
    await tester.pumpAndSettle();
    await submit('123456784821', '123456784822');
    expect(find.text('The account numbers do not match'), findsOneWidget);
    expect(profile.accounts, isEmpty);

    await submit('123456780000', '123456780000');
    expect(
      find.textContaining('The bank could not verify this account'),
      findsOneWidget,
    );

    profile.nextCheck = BankStatus.verified;
    await submit('123456784821', '123456784821');
    expect(find.byKey(const ValueKey('bank-save')), findsNothing);
    expect(find.text('Not verified'), findsOneWidget);
    expect(find.text('Verified'), findsOneWidget);
    expect(profile.accounts.last.ifsc, 'HDFC0001234');
    expect(tester.takeException(), isNull);
  });

  testWidgets('adding a bank account needs KYC first', (tester) async {
    await _openApp(tester, AppRoutes.bankAccounts);
    await tester.tap(find.byKey(const ValueKey('bank-add')));
    await tester.pumpAndSettle();
    expect(find.text('Complete KYC'), findsOneWidget);
    expect(find.byKey(const ValueKey('bank-number')), findsNothing);
  });

  testWidgets('bank accounts load failure can be retried', (tester) async {
    final profile = FakeProfileRepository()..failure = 'Server is down.';
    await _openApp(tester, AppRoutes.bankAccounts, profile: profile);
    expect(find.text('Server is down.'), findsOneWidget);
    profile.failure = null;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('No bank account added yet.'), findsOneWidget);
  });

  testWidgets('mandate needs a verified bank account', (tester) async {
    await _openApp(tester, AppRoutes.mandates);
    expect(find.text('No mandate set up yet.'), findsOneWidget);
    expect(find.text('Add a verified bank account first.'), findsOneWidget);
    expect(find.byKey(const ValueKey('mandate-add')), findsNothing);
  });

  testWidgets('mandate is set up within the allowed limit', (tester) async {
    final profile = FakeProfileRepository(
      accounts: [FakeProfileRepository.verifiedAccount],
    );
    await _openApp(
      tester,
      AppRoutes.mandates,
      profile: profile,
      kyc: await _completeKyc(tester),
    );
    await tester.tap(find.byKey(const ValueKey('mandate-add')));
    await tester.pumpAndSettle();

    Future<void> submit(String amount) async {
      await tester.enterText(
        find.byKey(const ValueKey('mandate-amount')),
        amount,
      );
      await tester.ensureVisible(find.byKey(const ValueKey('mandate-save')));
      await tester.tap(find.byKey(const ValueKey('mandate-save')));
      await tester.pumpAndSettle();
    }

    await submit('100');
    expect(find.text('Enter an amount from ₹500 to ₹1,00,000'), findsOneWidget);
    expect(profile.savedMandates, isEmpty);

    await submit('15000');
    expect(find.text('Up to ₹15,000 a month'), findsOneWidget);
    expect(find.text('Active'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('nominee shares must add up to 100%, or opt out', (tester) async {
    final profile = FakeProfileRepository();
    profile.choice = NomineeChoice(
      optedOut: false,
      nominees: [
        Nominee(
          fullName: 'Ravi Rao',
          relationship: 'Spouse',
          dateOfBirth: DateTime(1990, 5, 4),
          sharePct: 60,
        ),
      ],
    );
    await _openApp(tester, AppRoutes.nominees, profile: profile);
    expect(find.text('Ravi Rao'), findsOneWidget);
    expect(find.text('Spouse · 60%'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('nominee-save')));
    await tester.pumpAndSettle();
    expect(find.textContaining('They now add up to 60%.'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('nominee-0')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('nominee-share')), '100');
    await tester.enterText(find.byKey(const ValueKey('nominee-pan')), 'ABC12');
    await tester.ensureVisible(find.byKey(const ValueKey('nominee-done')));
    await tester.tap(find.byKey(const ValueKey('nominee-done')));
    await tester.pumpAndSettle();
    expect(
      find.text('Enter a valid PAN, for example ABCDE1234F.'),
      findsOneWidget,
    );
    await tester.enterText(
      find.byKey(const ValueKey('nominee-pan')),
      'abcde1234f',
    );
    await tester.tap(find.byKey(const ValueKey('nominee-done')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('nominee-save')));
    await tester.pumpAndSettle();
    expect(profile.choice.nominees.single.sharePct, 100);
    expect(profile.choice.nominees.single.pan, 'ABCDE1234F');
    expect(find.text('Nominees saved.'), findsOneWidget);
  });

  testWidgets('About you needs every answer and the declarations', (
    tester,
  ) async {
    final profile = FakeProfileRepository();
    await _openApp(tester, AppRoutes.aboutYou, profile: profile);
    Future<void> tap(String key, {bool lift = false}) async {
      final finder = find.byKey(ValueKey(key));
      await tester.ensureVisible(finder);
      if (lift) {
        // Clear of the bottom navigation bar.
        await tester.drag(
          find.byType(SingleChildScrollView).first,
          const Offset(0, -120),
        );
        await tester.pumpAndSettle();
      }
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    Future<void> choose(String key, String label) async {
      await tap(key);
      await tester.tap(find.text(label).last);
      await tester.pumpAndSettle();
    }

    Future<void> type(String key, String text) async {
      final finder = find.byKey(ValueKey(key));
      await tester.ensureVisible(finder);
      await tester.enterText(finder, text);
    }

    await tap('about-save', lift: true);
    expect(profile.savedExchangeProfile, isNull);
    expect(find.text('Choose an option'), findsWidgets);

    await choose('about-occupation', 'Salaried');
    await choose('about-income', '₹10 to 25 lakh');
    await choose('about-wealth', 'Salary');
    await choose('about-pep', 'No');
    await choose('about-state', 'Karnataka');
    await type('about-birth-place', 'Pune');
    await type('about-line1', 'Flat 4 | Tower');
    await type('about-city', 'Bengaluru');
    await type('about-pincode', '560038');
    await tap('about-save', lift: true);
    expect(profile.savedExchangeProfile, isNull);
    expect(find.textContaining('letters and numbers only'), findsOneWidget);

    // After a save attempt each error clears as soon as the field is fixed,
    // and each field says what it needs.
    await type('about-line1', '14 Lake View Road');
    await tester.pump();
    expect(find.textContaining('letters and numbers only'), findsNothing);
    await type('about-city', 'Bengaluru | Urban');
    await tester.pump();
    expect(find.textContaining('Enter your city'), findsOneWidget);
    await type('about-city', 'Bengaluru');
    await tester.pump();
    expect(find.textContaining('Enter your city'), findsNothing);
    await tap('about-save', lift: true);
    expect(profile.savedExchangeProfile, isNull);
    expect(find.text('Please tick this to continue.'), findsWidgets);

    await tap('about-born-india', lift: true);
    await tap('about-tax-india', lift: true);
    await tap('about-confirm', lift: true);
    await tap('about-save', lift: true);
    final saved = profile.savedExchangeProfile!;
    expect(saved.occupation, 'SERVICE');
    expect(saved.stateCode, 'KA');
    expect(saved.pincode, '560038');
    expect(saved.addressLine1, '14 Lake View Road');
    expect(saved.addressLine2, isNull);
  });

  testWidgets('investor can choose not to nominate anyone', (tester) async {
    final profile = FakeProfileRepository();
    await _openApp(tester, AppRoutes.nominees, profile: profile);
    expect(find.text('No nominee added yet.'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('nominee-opt-out')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('nominee-save')));
    await tester.pumpAndSettle();
    expect(profile.choice.optedOut, isTrue);
  });

  testWidgets('risk questionnaire needs every answer, then shows the profile', (
    tester,
  ) async {
    // The sample client in the risk-profile sheet.
    const answers = {
      'age': 1,
      'incomeStability': 4,
      'dependants': 3,
      'emergencyFund': 1,
      'emiShare': 4,
      'netWorthShare': 2,
      'experience': 1,
      'marketFall': 3,
      'tradeOff': 2,
      'lossPeriod': 1,
      'objective': 1,
      'swings': 1,
    };
    Future<void> tap(String key) async {
      await tester.ensureVisible(find.byKey(ValueKey(key)));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ValueKey(key)));
      await tester.pumpAndSettle();
    }

    final profile = FakeProfileRepository();
    await _openApp(tester, AppRoutes.riskProfile, profile: profile);
    for (final MapEntry(key: id, value: score) in answers.entries) {
      if (id != 'lossPeriod') await tap('risk-$id-$score');
    }
    await tap('risk-save');
    expect(profile.savedRiskAnswers, isEmpty);
    expect(find.text('Choose an answer'), findsOneWidget);

    await tap('risk-lossPeriod-1');
    await tap('risk-save');
    expect(profile.savedRiskAnswers, [answers]);
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('risk-tier'))).data,
      'Conservative',
    );
    expect(find.text('Moderate'), findsOneWidget);
    expect(find.text('16 Dec 2027'), findsOneWidget);
    expect(find.text('International trip'), findsOneWidget);
    expect(find.text('5 years left'), findsOneWidget);
    expect(find.text('Retiree'), findsOneWidget);
    expect(find.text('1 year left'), findsOneWidget);
    expect(find.text('Short-term goal'), findsOneWidget);

    // Answering again can be abandoned.
    await tap('risk-retake');
    expect(find.text('How old are you?'), findsOneWidget);
    await tester.ensureVisible(find.text('Keep my current profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Keep my current profile'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('risk-tier')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'behaviour questions show when the API has them, and a goal opens its mix',
    (tester) async {
      Future<void> tap(String key) async {
        await tester.ensureVisible(find.byKey(ValueKey(key)));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(ValueKey(key)));
        await tester.pumpAndSettle();
      }

      final profile = FakeProfileRepository()
        ..composureQuestions = true
        ..savedRiskProfile = RiskProfile(
          tier: RiskTier.moderate,
          capacity: RiskTier.moderatelyAggressive,
          tolerance: RiskTier.aggressive,
          validUntil: DateTime(2027, 12, 16),
          expired: false,
          composure: Composure.notPassed,
          sayDoGap: true,
          goals: const [
            GoalPortfolio(
              goalId: '7',
              goalName: 'Retirement',
              years: 19,
              portfolio: ModelPortfolio.growthLite,
            ),
          ],
        );
      await _openApp(tester, AppRoutes.riskProfile, profile: profile);
      expect(find.text('Sold or paused'), findsOneWidget);
      expect(find.byKey(const ValueKey('risk-say-do')), findsOneWidget);

      await tap('risk-goal-7');
      expect(find.byKey(const ValueKey('risk-proposal')), findsOneWidget);
      expect(
        find.text('Growth-lite portfolio, about 8.9% a year expected'),
        findsOneWidget,
      );
      expect(find.text('Large Cap'), findsOneWidget);
      expect(
        find.textContaining('Your advisor will talk to you'),
        findsOneWidget,
      );
      Navigator.of(
        tester.element(find.byKey(const ValueKey('risk-proposal'))),
      ).pop();
      await tester.pumpAndSettle();

      await tap('risk-retake');
      expect(find.text('What you do when markets fall'), findsOneWidget);
      expect(find.text('In a past fall, what did you do?'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('fund scoring says when nothing is scored yet', (tester) async {
    await _openApp(tester, AppRoutes.fundScoring);
    expect(find.textContaining('No fund review yet'), findsOneWidget);
    expect(find.textContaining('npm'), findsNothing);
  });

  testWidgets('fund scoring shows the shelf, failures and factors', (
    tester,
  ) async {
    await _openApp(
      tester,
      AppRoutes.fundScoring,
      fundReview: FundReview.fromJson({
        'id': 4,
        'sourceName': 'funds.csv',
        'status': 'DRAFT',
        'scoredAt': '2026-12-17T06:00:00.000Z',
        'approvedBy': null,
        'validTo': null,
        'concerns': ['Large Cap: 1 fund on the shelf.'],
        'categories': [
          {
            'category': 'Large Cap',
            'funds': [
              {
                'name': 'Sample Large Cap Fund A',
                'score': 88.33,
                'rank': 1,
                'onShelf': true,
                'failures': <String>[],
                'missing': <String>[],
                'coverage': 100,
                'factors': [
                  {
                    'name': 'TER',
                    'weight': 10,
                    'value': 1.65,
                    'percentile': 66.67,
                  },
                ],
              },
              {
                'name': 'Sample Large Cap Fund C',
                'score': 71.7,
                'rank': null,
                'onShelf': false,
                'failures': ['manager tenure under 2 years'],
                'missing': ['Sortino'],
                'coverage': 85,
                'factors': [
                  {
                    'name': 'Sortino',
                    'weight': 15,
                    'value': null,
                    'percentile': null,
                  },
                ],
              },
            ],
          },
          {
            'category': 'Liquid',
            'funds': [
              {
                'name': 'Sample Liquid Fund',
                'score': null,
                'rank': null,
                'onShelf': false,
                'failures': <String>[],
                'missing': ['credit quality'],
                'coverage': 35,
                'factors': <Map<String, Object?>>[],
              },
            ],
          },
        ],
      }),
    );
    expect(find.text('Draft'), findsOneWidget);
    expect(find.text('Large Cap: 1 fund on the shelf.'), findsOneWidget);
    expect(find.text('88.3'), findsOneWidget);
    expect(find.text('On the shelf · rank 1'), findsOneWidget);
    expect(
      find.text(
        'Fails: manager tenure under 2 years\nNo data: Sortino\n'
        'Provisional: 85% of the score has data',
      ),
      findsOneWidget,
    );
    expect(find.text('TER (10%)'), findsNothing);
    await tester.tap(find.text('Sample Large Cap Fund A'));
    await tester.pumpAndSettle();
    expect(find.text('TER (10%)'), findsOneWidget);
    expect(find.text('66.7 (1.65)'), findsOneWidget);

    // One category at a time: a live review has hundreds of funds.
    expect(find.text('Sample Liquid Fund'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('fund-scoring-category')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Liquid (1)').last);
    await tester.pumpAndSettle();
    expect(find.text('Sample Large Cap Fund A'), findsNothing);
    expect(find.text('No data: credit quality'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('an expired risk profile asks for new answers', (tester) async {
    final profile = FakeProfileRepository()
      ..savedRiskProfile = FakeProfileRepository.sampleRiskProfile(
        expired: true,
      );
    await _openApp(tester, AppRoutes.riskProfile, profile: profile);
    expect(find.textContaining('This profile has expired'), findsOneWidget);
  });

  testWidgets('risk questions come from the API, and changed ones reload', (
    tester,
  ) async {
    Future<void> tap(String key) async {
      await tester.ensureVisible(find.byKey(ValueKey(key)));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ValueKey(key)));
      await tester.pumpAndSettle();
    }

    final profile = FakeProfileRepository();
    await _openApp(tester, AppRoutes.riskProfile, profile: profile);
    expect(profile.riskLanguages, ['en']);
    expect(find.text('age answer 1'), findsOneWidget);
    final codes = FakeProfileRepository.sampleRiskQuestionnaire().all.map(
      (question) => question.code,
    );
    for (final code in codes) {
      await tap('risk-$code-2');
    }
    // The advisory team activates new questions while these are answered.
    profile.riskVersion = 2;
    await tap('risk-save');
    expect(profile.savedRiskAnswers, isEmpty);
    expect(find.text('What is your age?'), findsOneWidget);
    expect(find.text('Choose an answer'), findsNothing);

    for (final code in codes) {
      await tap('risk-$code-3');
    }
    await tap('risk-save');
    expect(profile.savedRiskAnswers, [
      {for (final code in codes) code: 3},
    ]);
    expect(find.byKey(const ValueKey('risk-tier')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final signedIn in [true, false]) {
    testWidgets(
      'language and theme changes are ${signedIn ? '' : 'not '}saved to the '
      'account when signed ${signedIn ? 'in' : 'out'}',
      (tester) async {
        addTearDown(() => AppColors.palette = AppPalette.light);
        final profile = FakeProfileRepository();
        final container = await _openApp(
          tester,
          AppRoutes.explore,
          signedIn: signedIn,
          profile: profile,
        );
        // Saving to device storage never completes in tests.
        unawaited(container.read(languageProvider.notifier).select('hi'));
        unawaited(
          container.read(themeProvider.notifier).select(AppThemeChoice.dark),
        );
        await tester.pumpAndSettle();
        expect(
          profile.savedPreferences,
          signedIn ? [('hi', null), (null, 'dark')] : isEmpty,
        );
      },
    );
  }

  testWidgets('advisor chat sends messages and loads replies', (tester) async {
    final assistant = MockAssistantRepository();
    final container = await _openApp(
      tester,
      AppRoutes.assistant,
      assistant: assistant,
    );
    await tester.tap(find.byKey(const ValueKey('sakhi-advisor')).first);
    await tester.pumpAndSettle();
    expect(find.text('Advisor chat'), findsOneWidget);
    expect(find.textContaining('No messages yet'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('advisor-chat-input')),
      'Can we review my plan?',
    );
    await tester.tap(find.byKey(const ValueKey('advisor-chat-send')));
    await tester.pumpAndSettle();
    expect(find.text('Can we review my plan?'), findsOneWidget);

    // A reply shows without reopening the chat.
    assistant.advisorReplies('Yes, on Monday.');
    await tester.pump(const Duration(seconds: 16));
    await tester.pumpAndSettle();
    expect(find.text('Yes, on Monday.'), findsOneWidget);

    container.read(appRouterProvider).go(AppRoutes.explore);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('public pages show text from the API', (tester) async {
    await _openApp(tester, AppRoutes.privacy, signedIn: false);
    expect(find.text('Privacy Policy'), findsOneWidget);
    expect(find.text('Text of the privacy page.'), findsOneWidget);
  });

  testWidgets('mock login without KYC opens the investor home', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: testOverrides(),
        child: const SurgamCapitalApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('landing-sign-in')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('username-field')), 'investor');
    await tester.enterText(find.byKey(const Key('password-field')), 'example');
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(find.textContaining('verification code sent'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('otp-field')), '123456');
    await tester.tap(find.text('Verify'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome to your investor home'), findsOneWidget);
    expect(find.text('Complete your KYC'), findsOneWidget);
    expect(find.byKey(const ValueKey('app-nav-explore')), findsOneWidget);
    expect(find.byKey(const ValueKey('app-nav-portfolio')), findsOneWidget);
    expect(find.byKey(const ValueKey('app-nav-goals')), findsOneWidget);
    expect(find.byKey(const ValueKey('app-nav-profile')), findsOneWidget);
    expect(find.byKey(const ValueKey('app-nav-home')), findsNothing);
    expect(find.byKey(const ValueKey('app-nav-learn')), findsNothing);
    expect(find.byKey(const ValueKey('app-auth-sign-in')), findsNothing);
    expect(find.byKey(const ValueKey('app-auth-sign-up')), findsNothing);
    await tester.tap(find.text('Profile').last);
    await tester.pumpAndSettle();
    expect(find.text('Welcome to your investor home'), findsOneWidget);
    await tester.tap(find.text('Explore funds'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('explore-mutual-funds')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('app-nav-profile')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start KYC'));
    await tester.pumpAndSettle();
    expect(find.text('Complete your KYC'), findsOneWidget);
    expect(find.byKey(const ValueKey('kyc-pan')), findsOneWidget);
    expect(find.byKey(const ValueKey('kyc-aadhaar')), findsOneWidget);
  });

  testWidgets('sign-up verifies mobile by OTP; new KYC ends under review', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        overrides: testOverrides(
          selfie: () async => Uint8List.fromList([1, 2, 3]),
        ),
        child: const SurgamCapitalApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('landing-sign-up')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('signup-username')),
      'priya',
    );
    await tester.enterText(
      find.byKey(const ValueKey('signup-email')),
      'priya@example.com',
    );
    await tester.enterText(
      find.byKey(const ValueKey('signup-mobile')),
      '9876543210',
    );
    await tester.enterText(
      find.byKey(const ValueKey('signup-password')),
      'a-long-password',
    );
    final createAccount = find.widgetWithText(ElevatedButton, 'Create account');
    await tester.ensureVisible(createAccount);
    await tester.tap(createAccount);
    await tester.pumpAndSettle();

    expect(find.text('Verify your mobile number'), findsOneWidget);
    expect(find.textContaining('******3210'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('otp-field')), '123456');
    await tester.tap(find.text('Verify'));
    await tester.pumpAndSettle();

    expect(find.text('Complete your KYC'), findsOneWidget);
    expect(find.byKey(const ValueKey('kyc-skip')), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('kyc-pan')), 'pqrst6789k');
    await tester.enterText(
      find.byKey(const ValueKey('kyc-aadhaar')),
      '234567891234',
    );
    await tester.tap(find.byKey(const ValueKey('kyc-consent')));
    await tester.ensureVisible(find.text('Continue'));
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.textContaining('No existing KYC'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('kyc-otp')), '654321');
    await tester.tap(find.text('Verify OTP'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Take selfie'));
    await tester.pumpAndSettle();

    expect(find.text('Priya Nair'), findsOneWidget);
    expect(find.text('******789K'), findsOneWidget);
    await tester.ensureVisible(find.text('Submit KYC'));
    await tester.tap(find.text('Submit KYC'));
    await tester.pumpAndSettle();

    expect(find.text('KYC under review'), findsOneWidget);
    expect(find.text('Refresh status'), findsOneWidget);
    expect(find.byKey(const ValueKey('kyc-skip')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Build my plan saves the goal and shows it on the portfolio', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final tokenStorage = FakeTokenStorage();
    await tokenStorage.saveTokens(accessToken: 'a', refreshToken: 'r');
    final container = ProviderContainer(
      overrides: testOverrides(tokenStorage: tokenStorage),
    );
    addTearDown(container.dispose);
    final router = container.read(appRouterProvider);
    router.go('${AppRoutes.calculator}/education');
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('goal-build-plan')));
    await tester.pumpAndSettle();

    expect(find.text('Your goals'), findsOneWidget);
    expect(find.text('Child education'), findsOneWidget);
    expect(find.text('Aarav’s education'), findsOneWidget);
    expect(find.textContaining('· on track'), findsOneWidget);
    expect(find.textContaining('· add ₹3,000/mo'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('KYC steps can be switched up to the step reached', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: testOverrides(),
        child: const MaterialApp(home: OnboardingScreen()),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('kyc-pan')), 'PQRST6789K');
    await tester.enterText(
      find.byKey(const ValueKey('kyc-aadhaar')),
      '234567891234',
    );
    await tester.tap(find.byKey(const ValueKey('kyc-consent')));
    await tester.ensureVisible(find.text('Continue'));
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('kyc-otp')), findsOneWidget);

    // Back to step 1: the entered PAN is still there.
    await tester.ensureVisible(find.byKey(const ValueKey('progress-step-1')));
    await tester.tap(find.byKey(const ValueKey('progress-step-1')));
    await tester.pumpAndSettle();
    expect(find.text('PQRST6789K'), findsOneWidget);

    // Step 3 is not reached yet, so it cannot be opened.
    await tester.ensureVisible(find.byKey(const ValueKey('progress-step-3')));
    await tester.tap(find.byKey(const ValueKey('progress-step-3')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('kyc-pan')), findsOneWidget);

    // Forward again to the OTP step.
    await tester.ensureVisible(find.byKey(const ValueKey('progress-step-2')));
    await tester.tap(find.byKey(const ValueKey('progress-step-2')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('kyc-otp')), findsOneWidget);
  });

  testWidgets('app switches to Hindi and Marathi', (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final container = ProviderContainer(overrides: testOverrides());
    addTearDown(container.dispose);
    final router = container.read(appRouterProvider);
    router.go(AppRoutes.language);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const SurgamCapitalApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Apply language'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('language-hi')));
    await tester.tap(find.byKey(const ValueKey('language-apply')));
    await tester.pumpAndSettle();
    router.go(AppRoutes.explore);
    await tester.pumpAndSettle();
    expect(find.text('खोजें'), findsWidgets);
    expect(find.text('सीखें'), findsOneWidget);
    expect(find.text('सखी'), findsOneWidget);

    // The quick toggle offers English and the preferred language only.
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: Scaffold(body: AppLanguageToggle())),
      ),
    );
    expect(find.byKey(const ValueKey('language-toggle-hi')), findsOneWidget);
    expect(find.byKey(const ValueKey('language-toggle-mr')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('language-toggle-en')));
    await tester.pumpAndSettle();
    expect(container.read(languageProvider).current, 'en');
    expect(container.read(languageProvider).preferred, 'hi');

    // Choosing Marathi makes it the preferred language on the toggle.
    // Saving to device storage never completes in tests, so don't await it.
    unawaited(container.read(languageProvider.notifier).select('mr'));
    await tester.pumpAndSettle();
    expect(find.text('म'), findsOneWidget);
    expect(find.text('हि'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Appearance switches between Light, Dark and Rose', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(() => AppColors.palette = AppPalette.light);
    final container = ProviderContainer(overrides: testOverrides());
    addTearDown(container.dispose);
    final router = container.read(appRouterProvider);
    router.go(AppRoutes.appearance);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const SurgamCapitalApp(),
      ),
    );
    await tester.pumpAndSettle();
    Color background() => tester
        .widget<Material>(
          find
              .descendant(
                of: find.byType(Scaffold).last,
                matching: find.byType(Material),
              )
              .first,
        )
        .color!;
    expect(background(), AppPalette.light.background);

    await tester.tap(find.byKey(const ValueKey('theme-dark')));
    await tester.pumpAndSettle();
    expect(container.read(themeProvider), AppThemeChoice.dark);
    expect(background(), AppPalette.dark.background);

    await tester.tap(find.byKey(const ValueKey('theme-rose')));
    await tester.pumpAndSettle();
    expect(background(), AppPalette.rose.background);

    // Other screens pick up the theme too.
    router.go(AppRoutes.explore);
    await tester.pumpAndSettle();
    expect(background(), AppPalette.rose.background);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Sakhi answers quick questions and books a callback', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final container = ProviderContainer(overrides: testOverrides());
    addTearDown(container.dispose);
    final router = container.read(appRouterProvider);
    router.go(AppRoutes.explore);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('sakhi-button')));
    await tester.pumpAndSettle();
    expect(find.textContaining('I’m Sakhi'), findsOneWidget);

    // A quick-question chip, and a typed question.
    await tester.tap(find.text('KYC status'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Sign in to see your KYC status.'),
      findsOneWidget,
    );
    await tester.enterText(
      find.byKey(const ValueKey('sakhi-input')),
      'How do I redeem?',
    );
    await tester.tap(find.byKey(const ValueKey('sakhi-send')));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Redeeming isn’t in the app yet'),
      findsOneWidget,
    );

    await tester.ensureVisible(
      find.byKey(const ValueKey('sakhi-callback')).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('sakhi-callback')).first);
    await tester.pumpAndSettle();
    // Signed out: a valid mobile number is needed.
    await tester.tap(find.byKey(const ValueKey('callback-confirm')));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid 10-digit mobile number'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('callback-mobile')),
      '9876543210',
    );
    await tester.tap(find.byKey(const ValueKey('callback-confirm')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Reference: SC-CB-1001'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('goal details show status; only goals behind offer to invest', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final tokenStorage = FakeTokenStorage();
    await tokenStorage.saveTokens(accessToken: 'a', refreshToken: 'r');
    final container = ProviderContainer(
      overrides: testOverrides(tokenStorage: tokenStorage),
    );
    addTearDown(container.dispose);
    final router = container.read(appRouterProvider);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router),
      ),
    );

    router.go('${AppRoutes.portfolioGoal}/goal-education');
    await tester.pumpAndSettle();
    expect(find.text('On track'), findsOneWidget);
    expect(find.text('Funds for this goal'), findsOneWidget);
    expect(find.text('Mock Flexi Cap Fund'), findsOneWidget);
    expect(find.byKey(const ValueKey('goal-invest')), findsNothing);

    router.go('${AppRoutes.portfolioGoal}/goal-home');
    await tester.pumpAndSettle();
    expect(find.text('Behind by ₹3,000/mo'), findsOneWidget);
    expect(find.text('Add ₹3,000/mo to stay on track'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a goal without an advisor plan says so and cannot invest', (
    tester,
  ) async {
    await _openApp(
      tester,
      '${AppRoutes.portfolioGoal}/goal-home',
      invest: _NoPlanInvestRepository(),
    );
    expect(find.text('Behind by ₹3,000/mo'), findsOneWidget);
    expect(
      find.textContaining('Your advisor has not set a plan for this goal yet'),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('goal-invest')), findsNothing);
  });

  testWidgets('portfolio records can be filtered and opened', (tester) async {
    Future<void> open(Widget screen) async {
      await tester.pumpWidget(
        ProviderScope(
          key: UniqueKey(),
          overrides: testOverrides(
            portfolio: FakePortfolioRepository.withRecords(),
          ),
          child: MaterialApp(home: screen),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: '$screen');
    }

    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await open(const HoldingsScreen());
    expect(find.text('Current value'), findsOneWidget);
    expect(find.text('Test Contra Fund'), findsOneWidget);
    await tester.ensureVisible(find.widgetWithText(AppPillTab, 'Debt'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(AppPillTab, 'Debt'));
    await tester.pumpAndSettle();
    expect(find.text('Test Debt Fund'), findsOneWidget);
    expect(find.text('Test Contra Fund'), findsNothing);

    await open(const SipsScreen());
    expect(find.text('Test Contra Fund'), findsOneWidget);
    await tester.tap(find.text('Paused'));
    await tester.pumpAndSettle();
    expect(find.text('Nothing to show for this filter.'), findsOneWidget);

    await open(const TransactionsScreen());
    // Amount and units are not known yet.
    expect(find.text('SIP · 5 Dec 2026 · — units'), findsOneWidget);

    await open(const AllocationScreen());
    expect(find.text('Equity'), findsWidgets);
    await tester.tap(find.text('Fund house'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await open(const HoldingDetailScreen(holdingId: 'holding-1'));
    expect(find.text('Invest more'), findsOneWidget);
    expect(find.text('Redeem'), findsOneWidget);
    expect(find.text('Folio'), findsOneWidget);
    expect(find.text('₹188.5050 · 11 Dec 2026'), findsOneWidget);
  });

  testWidgets('mock test panel sets any KYC status in one tap', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: testOverrides(),
        child: const MaterialApp(home: OnboardingScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('kyc-test-panel')), findsOneWidget);

    for (final (key, title) in [
      ('kyc-test-completed', 'KYC complete'),
      ('kyc-test-underReview', 'KYC under review'),
      ('kyc-test-rejected', 'KYC needs attention'),
      ('kyc-test-selfieRequired', 'Finish your KYC'),
    ]) {
      await tester.ensureVisible(find.byKey(ValueKey(key)));
      await tester.tap(find.byKey(ValueKey(key)));
      await tester.pumpAndSettle();
      expect(find.text(title), findsWidgets);
    }
    expect(find.text('Take selfie'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('existing KYC completes at once and allows investing', (
    tester,
  ) async {
    final container = ProviderContainer(overrides: testOverrides());
    addTearDown(container.dispose);
    Future<void> pump(Widget screen) async {
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(home: screen),
        ),
      );
      await tester.pumpAndSettle();
    }

    // Before KYC, investing explains why it is blocked.
    await pump(const HoldingDetailScreen(holdingId: 'holding-1'));
    final investMore = find.text('Invest more');
    await tester.ensureVisible(investMore);
    await tester.tap(investMore);
    await tester.pumpAndSettle();
    expect(find.text('Complete KYC'), findsOneWidget);
    await tester.tapAt(const Offset(10, 10)); // dismiss the sheet
    await tester.pumpAndSettle();

    await pump(const OnboardingScreen());
    await tester.enterText(
      find.byKey(const ValueKey('kyc-pan')),
      MockOnboardingRepository.existingKycPan,
    );
    await tester.enterText(
      find.byKey(const ValueKey('kyc-aadhaar')),
      '234567891234',
    );
    await tester.tap(find.byKey(const ValueKey('kyc-consent')));
    await tester.ensureVisible(find.text('Continue'));
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('KYC complete'), findsWidgets);
    expect(
      (await container.read(kycApplicationProvider.future)).canInvest,
      isTrue,
    );
  });

  testWidgets('Start a SIP confirms with OTP and places the order', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final funds = AmfiSampleMutualFundRepository();
    final kyc = MockOnboardingRepository();
    final invest = MockInvestRepository();
    await tester.runAsync(() async {
      await funds.details('119769');
      await kyc.startKyc(
        application: await kyc.startOrResume(),
        pan: MockOnboardingRepository.existingKycPan,
        aadhaarNumber: '234567891234',
      );
    });
    final tokenStorage = FakeTokenStorage();
    await tokenStorage.saveTokens(accessToken: 'a', refreshToken: 'r');
    final container = ProviderContainer(
      overrides: testOverrides(
        tokenStorage: tokenStorage,
        funds: funds,
        onboarding: kyc,
        invest: invest,
      ),
    );
    addTearDown(container.dispose);
    final router = container.read(appRouterProvider);
    router.go('${AppRoutes.schemeDetail}/119769');
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pump();
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Start a SIP'));
    await tester.pumpAndSettle();
    expect(find.text('Confirm your SIP'), findsOneWidget);
    expect(find.text('Kotak Contra Fund'), findsOneWidget);
    expect(find.text('Raise SIP 10% every year'), findsOneWidget);
    expect(find.text('Rohan Nair (spouse)'), findsOneWidget);
    expect(find.text('Confirm with OTP · ₹5,000/mo'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('invest-confirm')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('invest-otp')), '123456');
    await tester.tap(find.text('Confirm'));
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 500)),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('SIP confirmed · SC-ORD-1001'), findsOneWidget);
    final orders = await tester.runAsync(invest.orders);
    expect(orders!.items.single.amount, 5000);
    expect(tester.takeException(), isNull);
  });
}

/// Opens [route] at phone size, with stand-ins for the API.
Future<ProviderContainer> _openApp(
  WidgetTester tester,
  String route, {
  bool signedIn = true,
  MockOnboardingRepository? kyc,
  FakePortfolioRepository? portfolio,
  FakeProfileRepository? profile,
  InvestRepository? invest,
  AssistantRepository? assistant,
  FundReview? fundReview,
}) async {
  tester.view.physicalSize = const Size(412, 915);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final container = ProviderContainer(
    // As in main.dart.
    retry: (_, _) => null,
    overrides: testOverrides(
      tokenStorage: signedIn ? FakeTokenStorage.signedIn() : null,
      onboarding: kyc,
      portfolio: portfolio,
      profile: profile,
      invest: invest,
      assistant: assistant,
      fundReview: fundReview,
    ),
  );
  addTearDown(container.dispose);
  container.read(appRouterProvider).go(route);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const SurgamCapitalApp(),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

/// KYC that is already complete. The mock imitates network delay, so it runs
/// outside fake time.
Future<MockOnboardingRepository> _completeKyc(
  WidgetTester tester, [
  MockOnboardingRepository? repository,
]) async {
  final kyc = repository ?? MockOnboardingRepository();
  await tester.runAsync(
    () async => kyc.startKyc(
      application: await kyc.startOrResume(),
      pan: MockOnboardingRepository.existingKycPan,
      aadhaarNumber: '234567891234',
    ),
  );
  return kyc;
}

/// Like the API, refuses to load KYC while signed out.
class _SignedInOnlyOnboardingRepository extends MockOnboardingRepository {
  _SignedInOnlyOnboardingRepository(this._isSignedIn);

  final bool Function() _isSignedIn;
  bool _ready = false;

  @override
  Future<OnboardingApplication> startOrResume() async {
    // The first call sets up the completed KYC, before the app opens.
    if (_ready && !_isSignedIn()) {
      throw const AppException('Please sign in.', statusCode: 401);
    }
    _ready = true;
    return super.startOrResume();
  }
}

class _NoPlanInvestRepository extends MockInvestRepository {
  @override
  Future<List<InvestLine>> goalPlan(String goalId) async => const [];
}

class _UnavailableMutualFundRepository extends AmfiSampleMutualFundRepository {
  @override
  Future<List<MutualFundFilterOption>> categories() async =>
      throw StateError('Category service unavailable');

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
  }) async => throw StateError('Scheme service unavailable');
}
