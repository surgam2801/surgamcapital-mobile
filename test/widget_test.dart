import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:surgam_capital/core/widgets/app_shell.dart';
import 'package:surgam_capital/app.dart';
import 'package:surgam_capital/core/routing/app_router.dart';
import 'package:surgam_capital/core/routing/app_routes.dart';
import 'package:surgam_capital/core/theme/app_colors.dart';
import 'package:surgam_capital/core/theme/theme_choice.dart';
import 'package:surgam_capital/core/utils/formatters.dart';
import 'package:surgam_capital/features/assistant/data/assistant_repository.dart';
import 'package:surgam_capital/features/authentication/application/auth_state.dart';
import 'package:surgam_capital/l10n/l10n.dart';
import 'package:surgam_capital/features/authentication/data/authentication_providers.dart';
import 'package:surgam_capital/features/authentication/data/mock_authentication_repository.dart';
import 'package:surgam_capital/features/authentication/data/token_storage.dart';
import 'package:surgam_capital/features/goals/data/goal_repository.dart';
import 'package:surgam_capital/features/invest/data/invest_repository.dart';
import 'package:surgam_capital/features/mutual_funds/data/amfi_sample_mutual_fund_repository.dart';
import 'package:surgam_capital/features/mutual_funds/data/mutual_fund_providers.dart';
import 'package:surgam_capital/features/mutual_funds/domain/mutual_fund_scheme.dart';
import 'package:surgam_capital/features/mutual_funds/presentation/mutual_fund_scheme_card_summary.dart';
import 'package:surgam_capital/features/onboarding/data/mock_onboarding_repository.dart';
import 'package:surgam_capital/features/onboarding/data/onboarding_providers.dart';
import 'package:surgam_capital/features/onboarding/presentation/onboarding_screen.dart';
import 'package:surgam_capital/features/portfolio/data/demo_portfolio_repository.dart';
import 'package:surgam_capital/features/portfolio/presentation/demo_portfolio_screen.dart';
import 'package:surgam_capital/features/portfolio/presentation/server_records.dart';

Widget testApp({TokenStorage? tokenStorage}) {
  return ProviderScope(
    overrides: [
      tokenStorageProvider.overrideWithValue(
        tokenStorage ?? _TestTokenStorage(),
      ),
      onboardingRepositoryProvider.overrideWithValue(
        MockOnboardingRepository(),
      ),
      goalRepositoryProvider.overrideWithValue(MockGoalRepository()),
    ],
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

    expect(find.text('Core Pick'), findsNothing);
    expect(find.text('Regular plan · Growth'), findsOneWidget);
    expect(find.text('Very high risk'), findsOneWidget);
    expect(find.text('3Y +16.1%'), findsOneWidget);
    expect(find.text('5Y +15.4%'), findsOneWidget);
    expect(find.text('Expense 1.60%'), findsOneWidget);
    expect(find.text('Min SIP ₹500'), findsOneWidget);
    final schemeName = tester.widget<Text>(find.text('Sample Flexi Cap Fund'));
    expect(schemeName.style?.fontSize, 14);
    final metric = tester.widget<Text>(find.text('3Y +16.1%'));
    final metricSpans = (metric.textSpan! as TextSpan).children!;
    expect(metricSpans.first.style?.fontSize, 12);
    expect(metricSpans.last.style?.fontSize, 12);
    expect(tester.takeException(), isNull);
  });

  testWidgets('landing page renders public content', (tester) async {
    await tester.pumpWidget(testApp());
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Mutual funds, researched in one app'),
      findsWidgets,
    );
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
    expect(
      find.textContaining('Mutual funds, researched in one app'),
      findsWidgets,
    );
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
        overrides: [
          authenticationRepositoryProvider.overrideWithValue(
            MockAuthenticationRepository(),
          ),
          tokenStorageProvider.overrideWithValue(_TestTokenStorage()),
        ],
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
      of: find.text('Scheme data from AMFI'),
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
    expect(find.text('Calculators for SIP and goals'), findsOneWidget);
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
    final tokenStorage = _TestTokenStorage();
    await tokenStorage.saveTokens(
      accessToken: 'access',
      refreshToken: 'refresh',
    );
    await tester.pumpWidget(testApp(tokenStorage: tokenStorage));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('app-nav-portfolio')));
    await tester.pumpAndSettle();

    expect(
      find.text(portfolioDemoMode ? 'Priya Nair' : 'Investor profile'),
      findsOneWidget,
    );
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
    final container = ProviderContainer(
      overrides: [tokenStorageProvider.overrideWithValue(_TestTokenStorage())],
    );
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
        final tokenStorage = _TestTokenStorage();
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
          overrides: [
            tokenStorageProvider.overrideWithValue(tokenStorage),
            onboardingRepositoryProvider.overrideWithValue(kyc),
            goalRepositoryProvider.overrideWithValue(MockGoalRepository()),
          ],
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
          find.text(
            kycComplete
                ? (portfolioDemoMode ? 'Priya Nair' : 'Investor profile')
                : 'Home',
          ),
          kycComplete ? findsOneWidget : findsWidgets,
        );
        if (!kycComplete) {
          expect(
            find.byKey(const ValueKey('investor-home-title')),
            findsOneWidget,
          );
        }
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
    final container = ProviderContainer(
      overrides: [
        tokenStorageProvider.overrideWithValue(_TestTokenStorage()),
        mutualFundRepositoryProvider.overrideWithValue(
          AmfiSampleMutualFundRepository(),
        ),
      ],
    );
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
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('explore-mutual-funds')),
        matching: find.text('Mutual funds'),
      ),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('explore-coming-soon')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.byKey(const ValueKey('explore-coming-soon')), findsOneWidget);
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
    expect(
      // At most three lines of the 11px compact note text.
      tester.getSize(find.byKey(const ValueKey('explore-source-note'))).height,
      lessThan(72),
    );
    expect(find.textContaining('Not live'), findsWidgets);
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
    expect(tester.getSize(schemeResultCard).height, lessThan(126));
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
    expect(find.text('Direct plan · Growth'), findsWidgets);
    expect(
      find.descendant(
        of: schemeResultCard,
        matching: find.text('Very high risk'),
      ),
      findsOneWidget,
    );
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
    final container = ProviderContainer(
      overrides: [
        mutualFundRepositoryProvider.overrideWithValue(
          AmfiSampleMutualFundRepository(),
        ),
      ],
    );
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
    final container = ProviderContainer(
      overrides: [tokenStorageProvider.overrideWithValue(_TestTokenStorage())],
    );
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

    expect(
      find.descendant(
        of: find.byKey(const ValueKey('goal-ask-advisor')),
        matching: find.text('Talk to our team'),
      ),
      findsOneWidget,
    );
    await tester.ensureVisible(find.byKey(const ValueKey('goal-ask-advisor')));
    await tester.tap(find.byKey(const ValueKey('goal-ask-advisor')));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.textContaining('Sakhi'),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('horizontal calculator tabs switch tools with fresh defaults', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(480, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final container = ProviderContainer(
      overrides: [tokenStorageProvider.overrideWithValue(_TestTokenStorage())],
    );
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
      overrides: [
        tokenStorageProvider.overrideWithValue(_TestTokenStorage()),
        mutualFundRepositoryProvider.overrideWithValue(
          _UnavailableMutualFundRepository(),
        ),
      ],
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
    expect(
      find.text("Couldn't load funds. Check your connection and retry."),
      findsOneWidget,
    );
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
    // Investing is auth-guarded, so sign in to reach the KYC gate.
    final tokenStorage = _TestTokenStorage();
    await tokenStorage.saveTokens(accessToken: 'a', refreshToken: 'r');
    final container = ProviderContainer(
      overrides: [
        tokenStorageProvider.overrideWithValue(tokenStorage),
        mutualFundRepositoryProvider.overrideWithValue(repository),
        onboardingRepositoryProvider.overrideWithValue(
          MockOnboardingRepository(),
        ),
      ],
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

  testWidgets('portfolio navigation shows explicit unsynchronized state', (
    tester,
  ) async {
    final tokenStorage = _TestTokenStorage();
    await tokenStorage.saveTokens(
      accessToken: 'access',
      refreshToken: 'refresh',
    );
    final container = ProviderContainer(
      overrides: [
        tokenStorageProvider.overrideWithValue(tokenStorage),
        goalRepositoryProvider.overrideWithValue(MockGoalRepository()),
        onboardingRepositoryProvider.overrideWithValue(
          MockOnboardingRepository(),
        ),
        serverRecordsProvider(
          ServerRecordKind.sips,
        ).overrideWith((ref) async => <ServerRecord>[]),
      ],
    );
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
    await tester.tap(find.text('Portfolio').last);
    await tester.pumpAndSettle();

    expect(find.text('Investor profile'), findsOneWidget);
    expect(find.text('NOT SYNCED'), findsOneWidget);
    expect(find.text('No synchronized holdings'), findsOneWidget);
    expect(find.text('PORTFOLIO XIRR'), findsOneWidget);
    expect(find.text('My SIPs'), findsOneWidget);
    expect(find.text('Allotment'), findsNothing);
    await tester.ensureVisible(find.text('Holdings').first);
    await tester.tap(find.text('Holdings').first);
    await tester.pumpAndSettle();
    expect(find.text('My holdings'), findsOneWidget);
    expect(find.text('No synchronized holdings'), findsOneWidget);
    await tester.ensureVisible(find.text('Overview').first);
    await tester.tap(find.text('Overview').first);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('My SIPs'));
    await tester.tap(find.text('My SIPs'));
    await tester.pumpAndSettle();
    expect(find.text('No SIPs yet.'), findsOneWidget);
  }, skip: portfolioDemoMode);

  testWidgets(
    'demo portfolio overview shows sample investor, returns and advisor',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: DemoPortfolioScreen())),
      );
      await tester.pumpAndSettle();

      expect(find.text('Priya Nair'), findsOneWidget);
      expect(find.textContaining('DEMO DATA'), findsNothing);
      expect(find.text('₹10,25,000'), findsOneWidget);
      expect(find.text('₹8,50,000'), findsOneWidget);
      expect(find.text('+₹1,75,000'), findsOneWidget);
      expect(find.text('XIRR +14.8%'), findsOneWidget);
      expect(find.text('Absolute return'), findsNothing);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('portfolio-return-toggle')),
          matching: find.byIcon(Icons.swap_horiz_rounded),
        ),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('portfolio-return-toggle')));
      await tester.pumpAndSettle();
      expect(find.text('ABSOLUTE +20.59%'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('portfolio-return-toggle')));
      await tester.pumpAndSettle();
      expect(find.text('XIRR +14.8%'), findsOneWidget);
      expect(find.text('Your advisor: Rahul Kumar'), findsOneWidget);
      expect(find.text('Next review: 12 Dec'), findsOneWidget);
      expect(find.byKey(const ValueKey('advisor-call')), findsOneWidget);
      expect(find.byKey(const ValueKey('advisor-message')), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('demo portfolio tabs render only when demo mode is enabled', (
    tester,
  ) async {
    final tokenStorage = _TestTokenStorage();
    await tokenStorage.saveTokens(
      accessToken: 'access',
      refreshToken: 'refresh',
    );
    final container = ProviderContainer(
      overrides: [tokenStorageProvider.overrideWithValue(tokenStorage)],
    );
    addTearDown(container.dispose);
    final router = container.read(appRouterProvider);
    router.go(AppRoutes.portfolio);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Priya Nair'), findsOneWidget);
    await tester.ensureVisible(find.text('Holdings').first);
    await tester.tap(find.text('Holdings').first);
    await tester.pumpAndSettle();
    expect(find.text('My holdings'), findsOneWidget);
    expect(find.textContaining('[DEMO]'), findsWidgets);
    expect(tester.takeException(), isNull);
  }, skip: !portfolioDemoMode);

  testWidgets('mock login without KYC opens the investor home', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authenticationRepositoryProvider.overrideWithValue(
            MockAuthenticationRepository(),
          ),
          onboardingRepositoryProvider.overrideWithValue(
            MockOnboardingRepository(),
          ),
          mutualFundRepositoryProvider.overrideWithValue(
            AmfiSampleMutualFundRepository(),
          ),
          tokenStorageProvider.overrideWithValue(_TestTokenStorage()),
        ],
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
    expect(find.byKey(const ValueKey('investor-home-title')), findsOneWidget);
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
    expect(find.byKey(const ValueKey('investor-home-title')), findsOneWidget);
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
        overrides: [
          authenticationRepositoryProvider.overrideWithValue(
            MockAuthenticationRepository(),
          ),
          onboardingRepositoryProvider.overrideWithValue(
            MockOnboardingRepository(),
          ),
          selfieCaptureProvider.overrideWithValue(
            () async => Uint8List.fromList([1, 2, 3]),
          ),
          tokenStorageProvider.overrideWithValue(_TestTokenStorage()),
        ],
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
    final tokenStorage = _TestTokenStorage();
    await tokenStorage.saveTokens(accessToken: 'a', refreshToken: 'r');
    final container = ProviderContainer(
      overrides: [
        tokenStorageProvider.overrideWithValue(tokenStorage),
        goalRepositoryProvider.overrideWithValue(MockGoalRepository()),
        onboardingRepositoryProvider.overrideWithValue(
          MockOnboardingRepository(),
        ),
      ],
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
        overrides: [
          onboardingRepositoryProvider.overrideWithValue(
            MockOnboardingRepository(),
          ),
        ],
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
    final container = ProviderContainer(
      overrides: [
        tokenStorageProvider.overrideWithValue(_TestTokenStorage()),
        mutualFundRepositoryProvider.overrideWithValue(
          AmfiSampleMutualFundRepository(),
        ),
      ],
    );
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
    final container = ProviderContainer(
      overrides: [
        tokenStorageProvider.overrideWithValue(_TestTokenStorage()),
        mutualFundRepositoryProvider.overrideWithValue(
          AmfiSampleMutualFundRepository(),
        ),
      ],
    );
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
    final container = ProviderContainer(
      overrides: [
        tokenStorageProvider.overrideWithValue(_TestTokenStorage()),
        mutualFundRepositoryProvider.overrideWithValue(
          AmfiSampleMutualFundRepository(),
        ),
        assistantRepositoryProvider.overrideWithValue(
          MockAssistantRepository(),
        ),
      ],
    );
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
    final tokenStorage = _TestTokenStorage();
    await tokenStorage.saveTokens(accessToken: 'a', refreshToken: 'r');
    final container = ProviderContainer(
      overrides: [
        tokenStorageProvider.overrideWithValue(tokenStorage),
        goalRepositoryProvider.overrideWithValue(MockGoalRepository()),
        investRepositoryProvider.overrideWithValue(MockInvestRepository()),
        onboardingRepositoryProvider.overrideWithValue(
          MockOnboardingRepository(),
        ),
      ],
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
    expect(find.text('[DEMO] Cedar Flexi Cap Fund'), findsOneWidget);
    expect(find.byKey(const ValueKey('goal-invest')), findsNothing);

    router.go('${AppRoutes.portfolioGoal}/goal-home');
    await tester.pumpAndSettle();
    expect(find.text('Behind by ₹3,000/mo'), findsOneWidget);
    expect(find.text('Add ₹3,000/mo to stay on track'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('portfolio sub-pages share one compact layout', (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    Future<void> open(String title, {String? schemeId}) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            investRepositoryProvider.overrideWithValue(MockInvestRepository()),
          ],
          child: MaterialApp(
            home: DemoPortfolioFeatureScreen(
              key: ValueKey(title),
              title: title,
              schemeId: schemeId,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: title);
    }

    await open('My holdings');
    expect(find.text('Current value'), findsOneWidget);
    await tester.tap(find.text('Debt'));
    await tester.pumpAndSettle();
    expect(find.text('[DEMO] Willow Short Duration Fund'), findsOneWidget);
    expect(find.text('[DEMO] Summit Large Cap Fund'), findsNothing);

    await open('My SIPs');
    await tester.ensureVisible(find.text('Paused').first);
    await tester.tap(find.text('Paused').first);
    await tester.pumpAndSettle();
    expect(find.text('[DEMO] Harbor Mid Cap Fund'), findsOneWidget);
    expect(find.text('[DEMO] Summit Large Cap Fund'), findsNothing);

    await open('Order history');
    await tester.ensureVisible(find.text('Failed').first);
    await tester.tap(find.text('Failed').first);
    await tester.pumpAndSettle();
    expect(find.text('[DEMO] Willow Short Duration Fund'), findsOneWidget);

    await open('Transaction history');
    expect(find.text('All'), findsOneWidget);

    await open('Portfolio allocation');
    await tester.ensureVisible(find.text('AMC'));
    await tester.tap(find.text('AMC'));
    await tester.pumpAndSettle();
    expect(find.text('By amc (sample)'), findsOneWidget);

    await open('Holding details', schemeId: 'demo-large-cap');
    expect(find.text('Invest more'), findsOneWidget);
    expect(find.text('Redeem'), findsOneWidget);
    expect(find.text('Folio'), findsOneWidget);
  });

  testWidgets('mock test panel sets any KYC status in one tap', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          onboardingRepositoryProvider.overrideWithValue(
            MockOnboardingRepository(),
          ),
        ],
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
    final container = ProviderContainer(
      overrides: [
        onboardingRepositoryProvider.overrideWithValue(
          MockOnboardingRepository(),
        ),
      ],
    );
    addTearDown(container.dispose);
    // Investing is auth-guarded; a signed-in investor reaches the KYC gate.
    container.read(authenticatedProvider.notifier).authenticated();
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
    await pump(
      const DemoPortfolioFeatureScreen(
        title: 'Holding details',
        schemeId: 'demo-large-cap',
      ),
    );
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
    late final MutualFundScheme scheme;
    await tester.runAsync(() async {
      scheme = await funds.details('119769');
      await kyc.startKyc(
        application: await kyc.startOrResume(),
        pan: MockOnboardingRepository.existingKycPan,
        aadhaarNumber: '234567891234',
      );
    });
    final tokenStorage = _TestTokenStorage();
    await tokenStorage.saveTokens(accessToken: 'a', refreshToken: 'r');
    final container = ProviderContainer(
      overrides: [
        tokenStorageProvider.overrideWithValue(tokenStorage),
        mutualFundRepositoryProvider.overrideWithValue(funds),
        onboardingRepositoryProvider.overrideWithValue(kyc),
        goalRepositoryProvider.overrideWithValue(MockGoalRepository()),
        investRepositoryProvider.overrideWithValue(invest),
      ],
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
    // The yearly step-up is opt-in.
    expect(
      tester
          .widget<SwitchListTile>(find.byKey(const ValueKey('invest-step-up')))
          .value,
      isFalse,
    );
    expect(find.byKey(const ValueKey('invest-step-up-note')), findsNothing);
    expect(find.text('Rohan Nair (spouse)'), findsOneWidget);
    // The SIP amount starts at the scheme minimum.
    final expectedAmount = scheme.minimumSip ?? 500;
    expect(
      find.text('Confirm with OTP · ${formatInr(expectedAmount)}/mo'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('invest-confirm')));
    await tester.pumpAndSettle();
    // The order is placed from inside the OTP sheet.
    expect(find.text('Enter OTP'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('invest-otp')), '123456');
    await tester.tap(find.text('Confirm'));
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 500)),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('SIP confirmed · SC-ORD-1001'), findsOneWidget);
    final orders = await tester.runAsync(invest.orders);
    expect(orders!.single.amount, expectedAmount);
    expect(tester.takeException(), isNull);
  });
}

class _TestTokenStorage implements TokenStorage {
  String? _accessToken;
  String? _refreshToken;

  @override
  Future<void> clear() async {
    _accessToken = null;
    _refreshToken = null;
  }

  @override
  Future<bool> hasTokens() async =>
      _accessToken != null && _refreshToken != null;

  @override
  Future<String?> readAccessToken() async => _accessToken;

  @override
  Future<String?> readRefreshToken() async => _refreshToken;

  @override
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    _accessToken = accessToken;
    _refreshToken = refreshToken;
  }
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
