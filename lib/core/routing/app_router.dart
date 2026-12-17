import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/assistant/presentation/advisor_chat_screen.dart';
import '../../features/assistant/presentation/sakhi_screen.dart';
import '../../features/authentication/presentation/forgot_password_screen.dart';
import '../../features/authentication/presentation/login_screen.dart';
import '../../features/authentication/presentation/otp_screen.dart';
import '../../features/authentication/presentation/reset_password_screen.dart';
import '../../features/authentication/application/auth_state.dart';
import '../../features/authentication/data/authentication_repository.dart';
import '../../features/authentication/data/token_storage.dart';
import '../../features/education/presentation/article_detail_screen.dart';
import '../../features/education/presentation/education_listing_screen.dart';
import '../../features/fund_scoring/presentation/fund_scoring_screen.dart';
import '../../features/goals/presentation/goal_detail_screen.dart';
import '../../features/invest/domain/invest_order.dart';
import '../../features/invest/presentation/invest_screen.dart';
import '../../features/landing/presentation/explore_hub_screen.dart';
import '../../features/calculators/presentation/calculator_landing_screen.dart';
import '../../features/calculators/presentation/calculator_tool_screen.dart';
import '../../features/landing/presentation/landing_screen.dart';
import '../../features/mutual_funds/presentation/scheme_detail_screen.dart';
import '../../features/mutual_funds/presentation/scheme_discovery_screen.dart';
import '../../features/mutual_funds/presentation/scheme_comparison_screen.dart';
import '../../features/mutual_funds/presentation/watchlist_screen.dart';
import '../../features/onboarding/data/onboarding_providers.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/portfolio/presentation/holding_detail_screen.dart';
import '../../features/portfolio/presentation/portfolio_records_screens.dart';
import '../../features/portfolio/presentation/portfolio_screen.dart';
import '../../features/profile/presentation/info_screen.dart';
import '../../features/profile/presentation/appearance_screen.dart';
import '../../features/profile/presentation/bank_accounts_screen.dart';
import '../../features/profile/presentation/language_screen.dart';
import '../../features/profile/presentation/mandates_screen.dart';
import '../../features/profile/presentation/nominees_screen.dart';
import '../../features/profile/presentation/risk_profile_screen.dart';
import '../../features/registration/presentation/registration_screen.dart';
import '../../features/profile/presentation/investor_dashboard_screen.dart';
import 'app_routes.dart';
import '../theme/app_motion.dart';
import '../widgets/app_shell.dart';

/// Tab destinations swap with a short cross-fade instead of a push, so the
/// bottom bar feels like switching, not navigating. Pushed routes keep the
/// platform transition (and the iOS back swipe).
Page<void> _tabPage(GoRouterState state, Widget child) =>
    CustomTransitionPage<void>(
      key: state.pageKey,
      name: state.name,
      child: child,
      transitionDuration: AppMotion.fast,
      reverseTransitionDuration: AppMotion.fast,
      transitionsBuilder: (context, animation, _, child) => FadeTransition(
        opacity: CurvedAnimation(parent: animation, curve: AppMotion.easeOut),
        child: child,
      ),
    );

final appRouterProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: AppRoutes.landing,
    redirect: (context, state) async {
      final path = state.uri.path;
      final isLanding = path == AppRoutes.landing;
      final isProtected =
          path == AppRoutes.dashboard ||
          path == AppRoutes.onboarding ||
          path == AppRoutes.bankAccounts ||
          path == AppRoutes.mandates ||
          path == AppRoutes.nominees ||
          path == AppRoutes.riskProfile ||
          path == AppRoutes.fundScoring ||
          path == AppRoutes.advisorChat ||
          path == AppRoutes.watchlist ||
          path == AppRoutes.invest ||
          path.startsWith(AppRoutes.portfolio);
      if (!isLanding && !isProtected) return null;

      final signedIn =
          ref.read(authenticatedProvider) || await _restoreSession(ref);
      if (isLanding) {
        return signedIn ? await ref.read(signedInHomeProvider.future) : null;
      }
      return signedIn ? null : AppRoutes.login;
    },
    routes: [
      GoRoute(
        path: AppRoutes.landing,
        name: 'landing',
        pageBuilder: (_, state) => _tabPage(state, const LandingScreen()),
      ),
      GoRoute(
        path: AppRoutes.login,
        name: 'login',
        builder: (_, _) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.otp,
        name: 'otp',
        builder: (_, state) => OtpScreen(
          challenge: state.extra is AuthChallenge
              ? state.extra! as AuthChallenge
              : null,
        ),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        name: 'forgot-password',
        builder: (_, _) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: AppRoutes.resetPassword,
        name: 'reset-password',
        builder: (_, state) => ResetPasswordScreen(
          challenge: state.extra is AuthChallenge
              ? state.extra! as AuthChallenge
              : null,
        ),
      ),
      GoRoute(
        path: AppRoutes.registration,
        name: 'register',
        builder: (_, _) => const RegistrationScreen(),
      ),
      GoRoute(
        path: AppRoutes.registrationOtp,
        name: 'register-verify',
        builder: (_, state) => OtpScreen(
          challenge: state.extra is AuthChallenge
              ? state.extra! as AuthChallenge
              : null,
          signUp: true,
        ),
      ),
      GoRoute(
        path: AppRoutes.dashboard,
        name: 'investor-dashboard',
        pageBuilder: (_, state) =>
            _tabPage(state, const InvestorDashboardScreen()),
      ),
      GoRoute(
        path: AppRoutes.explore,
        name: 'explore',
        pageBuilder: (_, state) => _tabPage(state, const ExploreHubScreen()),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        name: 'investor-onboarding',
        builder: (_, _) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.bankAccounts,
        name: 'bank-accounts',
        builder: (_, _) => const BankAccountsScreen(),
      ),
      GoRoute(
        path: AppRoutes.mandates,
        name: 'mandates',
        builder: (_, _) => const MandatesScreen(),
      ),
      GoRoute(
        path: AppRoutes.nominees,
        name: 'nominees',
        builder: (_, _) => const NomineesScreen(),
      ),
      GoRoute(
        path: AppRoutes.riskProfile,
        name: 'risk-profile',
        builder: (_, _) => const RiskProfileScreen(),
      ),
      if (!kReleaseMode)
        GoRoute(
          path: AppRoutes.fundScoring,
          name: 'fund-scoring',
          builder: (_, _) => const FundScoringScreen(),
        ),
      GoRoute(
        path: AppRoutes.portfolio,
        name: 'investor-portfolio',
        pageBuilder: (_, state) => _tabPage(state, const PortfolioScreen()),
      ),
      GoRoute(
        path: '${AppRoutes.portfolioHolding}/:holdingId',
        name: 'portfolio-holding',
        builder: (_, state) =>
            HoldingDetailScreen(holdingId: state.pathParameters['holdingId']!),
      ),
      GoRoute(
        path: '${AppRoutes.portfolioGoal}/:goalId',
        name: 'portfolio-goal',
        builder: (_, state) =>
            GoalDetailScreen(goalId: state.pathParameters['goalId']!),
      ),
      GoRoute(
        path: AppRoutes.portfolioHoldings,
        name: 'portfolio-holdings',
        builder: (_, _) => const HoldingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.portfolioSips,
        name: 'investor-sips',
        builder: (_, _) => const SipsScreen(),
      ),
      GoRoute(
        path: AppRoutes.portfolioTransactions,
        name: 'portfolio-transactions',
        builder: (_, _) => const TransactionsScreen(),
      ),
      GoRoute(
        path: AppRoutes.portfolioOrders,
        name: 'portfolio-orders',
        builder: (_, _) => const OrdersScreen(),
      ),
      GoRoute(
        path: AppRoutes.portfolioAllocation,
        name: 'portfolio-allocation',
        builder: (_, _) => const AllocationScreen(),
      ),
      GoRoute(
        path: AppRoutes.schemeDiscovery,
        name: 'scheme-discovery',
        builder: (_, state) => SchemeDiscoveryScreen(
          initialQuery: state.extra is String ? state.extra! as String : null,
          initialGroup: state.uri.queryParameters['group'],
        ),
      ),
      GoRoute(
        path: AppRoutes.calculators,
        name: 'calculators',
        pageBuilder: (_, state) =>
            _tabPage(state, const CalculatorLandingScreen()),
      ),
      GoRoute(
        path: '${AppRoutes.calculator}/:calculatorId',
        name: 'calculator-tool',
        builder: (_, state) => CalculatorToolScreen(
          calculatorId: state.pathParameters['calculatorId']!,
        ),
      ),
      GoRoute(
        path: '${AppRoutes.schemeDetail}/:schemeId',
        name: 'scheme-detail',
        builder: (_, state) =>
            SchemeDetailScreen(schemeId: state.pathParameters['schemeId']!),
      ),
      GoRoute(
        path: AppRoutes.watchlist,
        name: 'scheme-watchlist',
        builder: (_, _) => const WatchlistScreen(),
      ),
      GoRoute(
        path: AppRoutes.language,
        name: 'language',
        builder: (_, _) => const LanguageScreen(),
      ),
      GoRoute(
        path: AppRoutes.appearance,
        name: 'appearance',
        builder: (_, _) => const AppearanceScreen(),
      ),
      GoRoute(
        path: AppRoutes.assistant,
        name: 'assistant',
        builder: (_, _) => const SakhiScreen(),
      ),
      GoRoute(
        path: AppRoutes.advisorChat,
        name: 'advisor-chat',
        builder: (_, state) => AdvisorChatScreen(
          draft: state.extra is String ? state.extra! as String : null,
        ),
      ),
      GoRoute(
        path: AppRoutes.invest,
        name: 'invest',
        builder: (_, state) => state.extra is InvestRequest
            ? InvestScreen(request: state.extra! as InvestRequest)
            : const InvestorDashboardScreen(),
      ),
      GoRoute(
        path: AppRoutes.compareFunds,
        name: 'scheme-comparison',
        builder: (_, _) => const SchemeComparisonScreen(),
      ),
      GoRoute(
        path: AppRoutes.education,
        name: 'education',
        pageBuilder: (_, state) =>
            _tabPage(state, const EducationListingScreen()),
      ),
      GoRoute(
        path: AppRoutes.article,
        name: 'article',
        builder: (_, state) =>
            ArticleDetailScreen(slug: state.pathParameters['slug']!),
      ),
      GoRoute(
        path: AppRoutes.about,
        name: 'about',
        builder: (_, _) => const InfoScreen(
          title: 'About Us',
          // TODO(owner): replace with the approved company description.
          content:
              'Surgam Capital helps investors learn about mutual funds and invest in them online.',
        ),
      ),
      GoRoute(
        path: AppRoutes.contact,
        name: 'contact',
        builder: (_, _) => const InfoScreen(
          title: 'Contact Us',
          // TODO(owner): add the support email, phone and office address.
          content: 'Contact details will appear here.',
        ),
      ),
      GoRoute(
        path: AppRoutes.privacy,
        name: 'privacy',
        builder: (_, _) => const InfoScreen(
          title: 'Privacy Policy',
          // TODO(owner): replace with the reviewed privacy policy.
          content: 'The privacy policy will appear here.',
        ),
      ),
      GoRoute(
        path: AppRoutes.terms,
        name: 'terms',
        builder: (_, _) => const InfoScreen(
          title: 'Terms and Conditions',
          // TODO(owner): replace with the reviewed terms of use.
          content: 'The terms of use will appear here.',
        ),
      ),
      GoRoute(
        path: AppRoutes.risk,
        name: 'risk',
        builder: (_, _) =>
            const InfoScreen(slug: 'risk', title: 'Risk Disclosure'),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(
        title: const Text('Page not found'),
        actions: const [AppAuthActions()],
      ),
      body: AppAdaptiveBody(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text("We couldn't find that page."),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () => context.go(AppRoutes.landing),
                  child: const Text('Go to home'),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
  ref.listen(authenticatedProvider, (previous, next) => router.refresh());
  // Public pages don't wait for this; they switch to the signed-in
  // navigation once a saved session is found.
  unawaited(_restoreSession(ref));
  ref.onDispose(router.dispose);
  return router;
});

/// Marks the user signed in when tokens from an earlier session are stored.
Future<bool> _restoreSession(Ref ref) async {
  try {
    if (!await ref.read(tokenStorageProvider).hasTokens()) return false;
  } catch (_) {
    return false;
  }
  ref.read(authenticatedProvider.notifier).authenticated();
  return true;
}
