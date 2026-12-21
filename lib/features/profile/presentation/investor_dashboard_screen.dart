import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_async_view.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../core/widgets/app_financial_widgets.dart';
import '../../authentication/application/auth_state.dart';
import '../../authentication/data/authentication_providers.dart';
import '../../../l10n/l10n.dart';
import '../../onboarding/data/onboarding_providers.dart';
import '../../onboarding/domain/onboarding_application.dart';
import '../../onboarding/presentation/onboarding_screen.dart';
import '../data/profile_repository.dart';

class InvestorDashboardScreen extends ConsumerStatefulWidget {
  const InvestorDashboardScreen({super.key});

  @override
  ConsumerState<InvestorDashboardScreen> createState() =>
      _InvestorDashboardScreenState();
}

class _InvestorDashboardScreenState
    extends ConsumerState<InvestorDashboardScreen> {
  bool _loggingOut = false;

  Future<void> _logout() async {
    final signedOut = context.l10n.signedOutOnDevice;
    setState(() => _loggingOut = true);
    String? message;
    try {
      await ref.read(authenticationRepositoryProvider).logout();
    } on AppException catch (error) {
      message = error.message;
    } catch (_) {
      message = signedOut;
    } finally {
      await ref.read(authenticatedProvider.notifier).clear();
      if (mounted) {
        context.go(AppRoutes.landing);
        setState(() => _loggingOut = false);
        if (message != null) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(message)));
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = AppTheme.isMobileWidth(MediaQuery.sizeOf(context).width);
    // Known once KYC is done.
    final name = ref.watch(investorProfileProvider).value?.fullName;
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.investorHome),
        actions: [
          TextButton(
            onPressed: _loggingOut ? null : _logout,
            child: Text(
              _loggingOut ? context.l10n.signingOut : context.l10n.signOut,
            ),
          ),
          const AppAuthActions(),
        ],
      ),
      body: AppAdaptiveBody(
        selectedTab: AppTab.profile,
        child: SingleChildScrollView(
          padding: EdgeInsets.all(isMobile ? 16 : 20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1040),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppPageHeader(
                    eyebrow: context.l10n.investorWorkspace,
                    title: name == null
                        ? context.l10n.welcomeInvestorHome
                        : context.l10n.welcomeName(name),
                    subtitle: context.l10n.investorHomeSubtitle,
                  ),
                  AppAsyncView(
                    value: ref.watch(kycApplicationProvider),
                    onRetry: () => ref.invalidate(kycApplicationProvider),
                    builder: (application) => _kycCard(application.status),
                  ),
                  SizedBox(height: isMobile ? 12 : 16),
                  AppSectionHeading(
                    title: context.l10n.explorePlatform,
                    subtitle: context.l10n.explorePlatformNote,
                  ),
                  for (final (key, icon, title, subtitle, route) in [
                    (
                      'profile-risk-profile',
                      Icons.speed_outlined,
                      context.l10n.riskProfile,
                      context.l10n.riskProfileLinkNote,
                      AppRoutes.riskProfile,
                    ),
                    (
                      'profile-about-you',
                      Icons.badge_outlined,
                      context.l10n.aboutYou,
                      context.l10n.aboutYouLinkNote,
                      AppRoutes.aboutYou,
                    ),
                    (
                      'profile-bank-accounts',
                      Icons.account_balance_outlined,
                      context.l10n.bankAccounts,
                      context.l10n.bankAccountsLinkNote,
                      AppRoutes.bankAccounts,
                    ),
                    (
                      'profile-mandates',
                      Icons.event_repeat_outlined,
                      context.l10n.mandates,
                      context.l10n.mandatesLinkNote,
                      AppRoutes.mandates,
                    ),
                    (
                      'profile-nominees',
                      Icons.group_outlined,
                      context.l10n.nominees,
                      context.l10n.nomineesLinkNote,
                      AppRoutes.nominees,
                    ),
                  ]) ...[
                    AppLinkCard(
                      key: ValueKey(key),
                      icon: icon,
                      title: title,
                      subtitle: subtitle,
                      onTap: () => context.push(route),
                    ),
                    const SizedBox(height: 8),
                  ],
                  AppLinkCard(
                    key: const ValueKey('profile-language'),
                    icon: Icons.translate_rounded,
                    title: context.l10n.languageLink,
                    subtitle: context.l10n.languageLinkSubtitle,
                    onTap: () => context.push(AppRoutes.language),
                  ),
                  const SizedBox(height: 8),
                  AppLinkCard(
                    key: const ValueKey('profile-appearance'),
                    icon: Icons.palette_outlined,
                    title: context.l10n.appearanceLink,
                    subtitle: context.l10n.appearanceLinkSubtitle,
                    onTap: () => context.push(AppRoutes.appearance),
                  ),
                  const SizedBox(height: 8),
                  // Temporary place for a staff tool. Never in release builds:
                  // investors must not see scores nobody has signed off.
                  if (!kReleaseMode) ...[
                    AppLinkCard(
                      key: const ValueKey('profile-fund-scoring'),
                      icon: Icons.leaderboard_outlined,
                      title: 'Fund scoring',
                      subtitle: 'Scores and shelf of the latest fund review',
                      onTap: () => context.push(AppRoutes.fundScoring),
                    ),
                    const SizedBox(height: 8),
                  ],
                  for (final (icon, title, subtitle, route) in [
                    (
                      Icons.bookmark_border_rounded,
                      context.l10n.yourWatchlist,
                      context.l10n.yourWatchlistNote,
                      AppRoutes.watchlist,
                    ),
                    (
                      Icons.calculate_outlined,
                      context.l10n.planAnInvestment,
                      context.l10n.planAnInvestmentNote,
                      AppRoutes.calculators,
                    ),
                    (
                      Icons.menu_book_outlined,
                      context.l10n.learnTheBasics,
                      context.l10n.learnTheBasicsNote,
                      AppRoutes.education,
                    ),
                  ]) ...[
                    AppLinkCard(
                      icon: icon,
                      title: title,
                      subtitle: subtitle,
                      onTap: () => context.push(route),
                    ),
                    const SizedBox(height: 8),
                  ],
                  SizedBox(height: isMobile ? 16 : 20),
                  Text(
                    context.l10n.researchDisclaimer,
                    style: TextStyle(color: AppColors.secondaryText),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Next step for the investor, driven by their KYC status.
  Widget _kycCard(KycStatus status) {
    final (title, description) = kycStatusText(status);
    return AppSpotlightPanel(
      compact: true,
      eyebrow: context.l10n.yourKyc,
      title: title,
      description: description,
      icon: status == KycStatus.completed
          ? Icons.verified_rounded
          : Icons.badge_outlined,
      trailing: Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          FilledButton.icon(
            onPressed: () => context.push(AppRoutes.onboarding),
            icon: const Icon(Icons.arrow_forward_rounded),
            label: Text(switch (status) {
              KycStatus.notStarted => context.l10n.startKyc,
              KycStatus.underReview => context.l10n.viewKycStatus,
              KycStatus.completed => context.l10n.viewKycDetails,
              _ => context.l10n.continueKyc,
            }),
          ),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: BorderSide(color: AppColors.heroAccent),
            ),
            onPressed: () => context.go(AppRoutes.explore),
            icon: const Icon(Icons.search_rounded),
            label: Text(context.l10n.exploreFunds),
          ),
        ],
      ),
    );
  }
}
