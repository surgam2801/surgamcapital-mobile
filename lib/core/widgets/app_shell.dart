import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../routing/app_routes.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../../features/authentication/application/auth_state.dart';
import 'app_brand.dart';

class AppShell extends StatelessWidget {
  const AppShell({
    super.key,
    required this.title,
    required this.body,
    this.maxWidth = 1120,
    this.selectedTab,
  });

  final String title;
  final Widget body;
  final double maxWidth;
  final AppTab? selectedTab;

  @override
  Widget build(BuildContext context) {
    final isMobile = AppTheme.isMobileWidth(MediaQuery.sizeOf(context).width);
    final content = SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 16 : 24,
        vertical: isMobile ? 20 : 28,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: body,
        ),
      ),
    );
    return Scaffold(
      appBar: AppBar(title: Text(title), actions: const [AppAuthActions()]),
      body: AppAdaptiveBody(selectedTab: selectedTab, child: content),
    );
  }
}

/// Bottom-bar / rail destinations. Signed-out and signed-in users see a
/// different set of four.
enum AppTab { home, explore, portfolio, goals, learn, profile }

class AppAdaptiveBody extends ConsumerWidget {
  const AppAdaptiveBody({
    super.key,
    required this.child,
    this.selectedTab,
    this.bottomAction,
  });

  final Widget child;

  /// Highlighted destination; null when the screen is not a tab.
  final AppTab? selectedTab;
  final Widget? bottomAction;

  static const _publicTabs = [
    AppTab.home,
    AppTab.explore,
    AppTab.goals,
    AppTab.learn,
  ];

  static const _signedInTabs = [
    AppTab.explore,
    AppTab.portfolio,
    AppTab.goals,
    AppTab.profile,
  ];

  static const _routes = {
    AppTab.home: AppRoutes.landing,
    AppTab.explore: AppRoutes.explore,
    AppTab.portfolio: AppRoutes.portfolio,
    AppTab.goals: AppRoutes.calculators,
    AppTab.learn: AppRoutes.education,
    AppTab.profile: AppRoutes.dashboard,
  };

  static const _destinations = {
    AppTab.home: NavigationDestination(
      key: ValueKey('app-nav-home'),
      icon: Icon(Icons.home_outlined),
      selectedIcon: Icon(Icons.home_rounded),
      label: 'Home',
    ),
    AppTab.explore: NavigationDestination(
      key: ValueKey('app-nav-explore'),
      icon: Icon(Icons.search_rounded),
      label: 'Explore',
    ),
    AppTab.portfolio: NavigationDestination(
      key: ValueKey('app-nav-portfolio'),
      icon: Icon(Icons.business_center_outlined),
      selectedIcon: Icon(Icons.business_center_rounded),
      label: 'Portfolio',
    ),
    AppTab.goals: NavigationDestination(
      key: ValueKey('app-nav-goals'),
      icon: Icon(Icons.calculate_outlined),
      selectedIcon: Icon(Icons.calculate_rounded),
      label: 'Goals',
    ),
    AppTab.learn: NavigationDestination(
      key: ValueKey('app-nav-learn'),
      icon: Icon(Icons.school_outlined),
      selectedIcon: Icon(Icons.school_rounded),
      label: 'Learn',
    ),
    AppTab.profile: NavigationDestination(
      key: ValueKey('app-nav-profile'),
      icon: Icon(Icons.person_outline_rounded),
      selectedIcon: Icon(Icons.person_rounded),
      label: 'Profile',
    ),
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tabs = ref.watch(authenticatedProvider) ? _signedInTabs : _publicTabs;
    final destinations = [for (final tab in tabs) _destinations[tab]!];
    final index = tabs.indexWhere((tab) => tab == selectedTab);
    final railIndex = index < 0 ? null : index;

    void navigate(int index) {
      if (index != railIndex) context.go(_routes[tabs[index]]!);
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 900) {
          return Row(
            children: [
              NavigationRail(
                extended: constraints.maxWidth >= 1200,
                minExtendedWidth: 216,
                selectedIndex: railIndex,
                onDestinationSelected: navigate,
                leading: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
                  child: constraints.maxWidth >= 1200
                      ? const AppBrand(compact: true)
                      : const Icon(
                          Icons.account_balance_rounded,
                          color: AppColors.navy,
                          size: 28,
                        ),
                ),
                destinations: [
                  for (final destination in destinations)
                    NavigationRailDestination(
                      icon: destination.icon,
                      selectedIcon:
                          destination.selectedIcon ?? destination.icon,
                      label: Text(destination.label),
                    ),
                ],
              ),
              const VerticalDivider(width: 1, thickness: 1),
              Expanded(
                child: bottomAction == null
                    ? child
                    : Column(
                        children: [
                          Expanded(child: child),
                          bottomAction!,
                        ],
                      ),
              ),
            ],
          );
        }
        return Column(
          children: [
            Expanded(child: child),
            ?bottomAction,
            if (railIndex != null)
              NavigationBar(
                selectedIndex: railIndex,
                onDestinationSelected: navigate,
                destinations: destinations,
              ),
          ],
        );
      },
    );
  }
}

class AppAuthActions extends ConsumerWidget {
  const AppAuthActions({
    super.key,
    this.signInKey,
    this.signUpKey,
    this.showButtonsOnMobile = false,
  });

  final Key? signInKey;
  final Key? signUpKey;
  final bool showButtonsOnMobile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(authenticatedProvider)) return const SizedBox.shrink();
    if (!showButtonsOnMobile &&
        AppTheme.isMobileWidth(MediaQuery.sizeOf(context).width)) {
      return PopupMenuButton<_AuthAction>(
        key: const ValueKey('app-auth-menu'),
        tooltip: 'Sign in or sign up',
        icon: const Icon(Icons.person_outline_rounded),
        onSelected: (action) => context.push(
          action == _AuthAction.signIn
              ? AppRoutes.login
              : AppRoutes.registration,
        ),
        itemBuilder: (_) => [
          PopupMenuItem(
            key: signInKey ?? const ValueKey('app-auth-sign-in'),
            value: _AuthAction.signIn,
            child: const Text('Sign in'),
          ),
          PopupMenuItem(
            key: signUpKey ?? const ValueKey('app-auth-sign-up'),
            value: _AuthAction.signUp,
            child: const Text('Sign up'),
          ),
        ],
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        TextButton(
          key: signInKey ?? const ValueKey('app-auth-sign-in'),
          onPressed: () => context.push(AppRoutes.login),
          child: const Text('Sign in'),
        ),
        TextButton(
          key: signUpKey ?? const ValueKey('app-auth-sign-up'),
          onPressed: () => context.push(AppRoutes.registration),
          child: const Text('Sign up'),
        ),
      ],
    );
  }
}

enum _AuthAction { signIn, signUp }

class AppPageHeader extends StatelessWidget {
  const AppPageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.eyebrow,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final String? eyebrow;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(
      bottom: AppTheme.isMobileWidth(MediaQuery.sizeOf(context).width)
          ? 12
          : 16,
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (eyebrow != null) ...[
                Text(
                  eyebrow!.toUpperCase(),
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppColors.blue,
                    letterSpacing: 1.1,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
              ],
              Text(title, style: Theme.of(context).textTheme.headlineMedium),
              if (subtitle != null) ...[
                const SizedBox(height: 4),
                Text(
                  subtitle!,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppColors.secondaryText,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (trailing != null) ...[const SizedBox(width: 16), trailing!],
      ],
    ),
  );
}

class AppSectionHeading extends StatelessWidget {
  const AppSectionHeading({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(
      bottom: AppTheme.isMobileWidth(MediaQuery.sizeOf(context).width)
          ? 12
          : 16,
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleLarge),
              if (subtitle != null) ...[
                const SizedBox(height: 4),
                Text(
                  subtitle!,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.secondaryText,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (trailing != null) ...[const SizedBox(width: 8), trailing!],
      ],
    ),
  );
}

class AppPanel extends StatelessWidget {
  const AppPanel({super.key, required this.child, this.padding = 20});

  final Widget child;
  final double padding;

  @override
  Widget build(BuildContext context) {
    final isMobile = AppTheme.isMobileWidth(MediaQuery.sizeOf(context).width);
    final effectivePadding = isMobile && padding > 20 ? 20.0 : padding;
    return Card(
      child: Padding(padding: EdgeInsets.all(effectivePadding), child: child),
    );
  }
}

class AppProgressSteps extends StatelessWidget {
  const AppProgressSteps({
    super.key,
    required this.labels,
    required this.currentStep,
    this.completed = false,
  });

  final List<String> labels;
  final int currentStep;
  final bool completed;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var index = 0; index < labels.length; index++) ...[
          SizedBox(
            width: 76,
            child: Column(
              children: [
                CircleAvatar(
                  radius: 13,
                  backgroundColor: index + 1 <= currentStep || completed
                      ? AppColors.blue
                      : const Color(0xFFE7ECEC),
                  foregroundColor: index + 1 <= currentStep || completed
                      ? Colors.white
                      : AppColors.secondaryText,
                  child: index + 1 < currentStep || completed
                      ? const Icon(Icons.check, size: 17)
                      : Text('${index + 1}'),
                ),
                const SizedBox(height: 4),
                Text(
                  labels[index],
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: index + 1 == currentStep
                        ? AppColors.navy
                        : AppColors.secondaryText,
                    fontWeight: index + 1 == currentStep
                        ? FontWeight.w700
                        : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          if (index != labels.length - 1)
            Container(
              width: 12,
              height: 1,
              margin: const EdgeInsets.only(top: 13),
              color: index + 1 < currentStep || completed
                  ? AppColors.blue
                  : AppColors.border,
            ),
        ],
      ],
    ),
  );
}

/// Rounded selectable tab used for horizontal tab rows across the app.
/// A null [onTap] shows the tab as disabled.
class AppPillTab extends StatelessWidget {
  const AppPillTab({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.semanticLabel,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: onTap != null,
    selected: selected,
    label: semanticLabel ?? label,
    child: Material(
      color: selected
          ? AppColors.blue
          : onTap == null
          ? AppColors.background
          : AppColors.surface,
      shape: StadiumBorder(
        side: BorderSide(color: selected ? AppColors.blue : AppColors.border),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: ExcludeSemantics(
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: selected
                    ? Colors.white
                    : onTap == null
                    ? AppColors.secondaryText
                    : AppColors.primaryText,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
