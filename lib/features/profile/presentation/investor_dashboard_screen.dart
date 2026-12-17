import 'package:flutter/cupertino.dart' show CupertinoDialogAction;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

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

  Future<void> _confirmLogout() async {
    final confirmed = await showAdaptiveDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog.adaptive(
        title: const Text('Sign out?'),
        content: const Text(
          "You'll need your password or OTP to sign back in.",
        ),
        actions: [
          _adaptiveAction(
            dialogContext,
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          _adaptiveAction(
            dialogContext,
            key: const ValueKey('sign-out-confirm'),
            destructive: true,
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) await _logout();
  }

  Future<void> _logout() async {
    setState(() => _loggingOut = true);
    String? message;
    try {
      await ref.read(authenticationRepositoryProvider).logout();
    } catch (_) {
      // The server call failed, but the local session is cleared anyway.
      message = 'Signed out on this device.';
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
        title: const Text('Home', key: ValueKey('investor-home-title')),
        actions: [
          TextButton(
            key: const ValueKey('sign-out'),
            onPressed: _loggingOut ? null : _confirmLogout,
            child: Text(_loggingOut ? 'Signing out…' : 'Sign out'),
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
                  _kycCard(),
                  SizedBox(height: isMobile ? 20 : 24),
                  const AppSectionHeading(title: 'Research and tools'),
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
                  for (final (icon, title, subtitle, route) in const [
                    (
                      Icons.bookmark_border_rounded,
                      'Your watchlist',
                      'Schemes you saved',
                      AppRoutes.watchlist,
                    ),
                    (
                      Icons.calculate_outlined,
                      'Plan an investment',
                      'SIP, lump sum and goal calculators',
                      AppRoutes.calculators,
                    ),
                    (
                      Icons.menu_book_outlined,
                      'Learn the basics',
                      'Short guides to mutual funds',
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
                    'Research information is not personalised investment advice. KYC and account activation require authorised verification.',
                    style: Theme.of(context).textTheme.bodySmall,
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
  Widget _kycCard() {
    final application = ref.watch(kycApplicationProvider);
    if (application.isLoading && !application.hasValue) {
      return const _KycPlaceholder(
        key: ValueKey('kyc-card-loading'),
        child: Row(
          children: [
            SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 12),
            Expanded(child: Text('Checking your KYC status')),
          ],
        ),
      );
    }
    if (application.hasError && !application.hasValue) {
      return _KycPlaceholder(
        key: const ValueKey('kyc-card-error'),
        child: Row(
          children: [
            Icon(Icons.cloud_off_rounded, color: AppColors.secondaryText),
            const SizedBox(width: 12),
            const Expanded(child: Text("Couldn't check KYC status")),
            TextButton(
              onPressed: () => ref.invalidate(kycApplicationProvider),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }
    final status = application.value?.status ?? KycStatus.notStarted;
    final (title, description) = kycStatusText(status);
    return AppSpotlightPanel(
      compact: true,
      eyebrow: 'Your KYC',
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
              KycStatus.notStarted => 'Start KYC',
              KycStatus.underReview => 'View KYC status',
              KycStatus.completed => 'View KYC details',
              _ => 'Continue KYC',
            }),
          ),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: BorderSide(color: AppColors.heroAccent),
            ),
            onPressed: () => context.go(AppRoutes.explore),
            icon: const Icon(Icons.search_rounded),
            label: const Text('Explore funds'),
          ),
        ],
      ),
    );
  }
}

/// Quiet stand-in for the KYC card while its status loads or fails, so the
/// screen never claims a status it hasn't checked.
class _KycPlaceholder extends StatelessWidget {
  const _KycPlaceholder({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Card(
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 72),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Align(alignment: Alignment.centerLeft, child: child),
      ),
    ),
  );
}

/// A dialog action that looks native on each platform.
Widget _adaptiveAction(
  BuildContext context, {
  Key? key,
  required VoidCallback onPressed,
  required Widget child,
  bool destructive = false,
}) {
  final platform = Theme.of(context).platform;
  if (platform == TargetPlatform.iOS || platform == TargetPlatform.macOS) {
    return CupertinoDialogAction(
      key: key,
      onPressed: onPressed,
      isDestructiveAction: destructive,
      child: child,
    );
  }
  return TextButton(
    key: key,
    onPressed: onPressed,
    style: destructive
        ? TextButton.styleFrom(foregroundColor: AppColors.error)
        : null,
    child: child,
  );
}
