import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../routing/app_routes.dart';
import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../theme/app_theme.dart';
import '../theme/app_tokens.dart';
import '../../l10n/l10n.dart';
import '../../features/authentication/application/auth_state.dart';
import 'app_brand.dart';
import 'app_haptics.dart';
import 'pressable.dart';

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
    this.contentMaxWidth,
  });

  final Widget child;

  /// Caps and centres the content on wide screens (tablets, iPads, desktop).
  final double? contentMaxWidth;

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
      icon: Icon(Icons.explore_outlined),
      selectedIcon: Icon(Icons.explore_rounded),
      label: 'Explore',
    ),
    AppTab.portfolio: NavigationDestination(
      key: ValueKey('app-nav-portfolio'),
      icon: Icon(Icons.pie_chart_outline_rounded),
      selectedIcon: Icon(Icons.pie_chart_rounded),
      label: 'Portfolio',
    ),
    AppTab.goals: NavigationDestination(
      key: ValueKey('app-nav-goals'),
      icon: Icon(Icons.flag_outlined),
      selectedIcon: Icon(Icons.flag_rounded),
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
    final l10n = context.l10n;
    final labels = {
      AppTab.home: l10n.navHome,
      AppTab.explore: l10n.navExplore,
      AppTab.portfolio: l10n.navPortfolio,
      AppTab.goals: l10n.navGoals,
      AppTab.learn: l10n.navLearn,
      AppTab.profile: l10n.navProfile,
    };
    final destinations = [
      for (final tab in tabs)
        NavigationDestination(
          key: _destinations[tab]!.key,
          icon: _destinations[tab]!.icon,
          selectedIcon: _destinations[tab]!.selectedIcon,
          label: labels[tab]!,
        ),
    ];
    final index = tabs.indexWhere((tab) => tab == selectedTab);
    final railIndex = index < 0 ? null : index;

    void navigate(int index) {
      if (index == railIndex) return;
      AppHaptics.select();
      context.go(_routes[tabs[index]]!);
    }

    // Sakhi floats above the bottom bar on the main (tab) pages.
    final content = contentMaxWidth == null
        ? child
        : Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: contentMaxWidth!),
              child: child,
            ),
          );
    final body = selectedTab == null
        ? content
        : Stack(
            children: [
              content,
              const Positioned(right: 16, bottom: 16, child: _SakhiButton()),
            ],
          );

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
                      : Icon(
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
                    ? body
                    : Column(
                        children: [
                          Expanded(child: body),
                          bottomAction!,
                        ],
                      ),
              ),
            ],
          );
        }
        return Column(
          children: [
            Expanded(child: body),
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

/// Numbered step indicator. [currentStep] is highlighted; steps up to
/// [reachedStep] are filled and, when [onStepTap] is set, can be tapped to
/// switch between them.
class AppProgressSteps extends StatelessWidget {
  const AppProgressSteps({
    super.key,
    required this.labels,
    required this.currentStep,
    this.reachedStep,
    this.completed = false,
    this.onStepTap,
  });

  final List<String> labels;
  final int currentStep;
  final int? reachedStep;
  final bool completed;
  final ValueChanged<int>? onStepTap;

  @override
  Widget build(BuildContext context) {
    final reached = reachedStep ?? currentStep;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var step = 1; step <= labels.length; step++) ...[
            InkWell(
              key: ValueKey('progress-step-$step'),
              borderRadius: BorderRadius.circular(AppRadius.sm),
              onTap: onStepTap != null && step <= reached && !completed
                  ? () => onStepTap!(step)
                  : null,
              child: SizedBox(
                width: 76,
                child: Column(
                  children: [
                    AnimatedContainer(
                      duration: AppMotion.of(context, AppMotion.fast),
                      curve: AppMotion.easeOut,
                      width: 26,
                      height: 26,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: step <= reached || completed
                            ? AppColors.blue
                            : AppColors.track,
                      ),
                      child: IconTheme.merge(
                        data: IconThemeData(
                          color: step <= reached || completed
                              ? AppColors.onBlue
                              : AppColors.secondaryText,
                        ),
                        child:
                            (step < reached || completed) && step != currentStep
                            ? const Icon(Icons.check, size: 17)
                            : Text(
                                '$step',
                                style: Theme.of(context).textTheme.labelLarge
                                    ?.copyWith(
                                      color: step <= reached || completed
                                          ? AppColors.onBlue
                                          : AppColors.secondaryText,
                                    ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      labels[step - 1],
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: step == currentStep
                            ? AppColors.navy
                            : AppColors.secondaryText,
                        fontWeight: step == currentStep
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (step != labels.length)
              AnimatedContainer(
                duration: AppMotion.of(context, AppMotion.fast),
                curve: AppMotion.easeOut,
                width: 12,
                height: 1,
                margin: const EdgeInsets.only(top: 13),
                color: step < reached || completed
                    ? AppColors.blue
                    : AppColors.border,
              ),
          ],
        ],
      ),
    );
  }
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
  Widget build(BuildContext context) {
    final background = selected
        ? AppColors.blue
        : onTap == null
        ? AppColors.background
        : AppColors.surface;
    final foreground = selected
        ? AppColors.onBlue
        : onTap == null
        ? AppColors.secondaryText
        : AppColors.primaryText;
    final duration = AppMotion.of(context, AppMotion.fast);
    return Semantics(
      button: true,
      enabled: onTap != null,
      selected: selected,
      label: semanticLabel ?? label,
      child: Pressable(
        child: TweenAnimationBuilder<Color?>(
          tween: ColorTween(end: background),
          duration: duration,
          curve: AppMotion.easeOut,
          builder: (context, color, child) => Material(
            color: color,
            shape: StadiumBorder(
              side: BorderSide(
                color: selected ? AppColors.blue : AppColors.border,
              ),
            ),
            child: child,
          ),
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: onTap == null
                ? null
                : () {
                    AppHaptics.select();
                    onTap!();
                  },
            child: ConstrainedBox(
              // Rows with less room (a fixed-height strip) clamp this.
              constraints: const BoxConstraints(minHeight: 48),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.lg),
                child: Center(
                  widthFactor: 1,
                  heightFactor: 1,
                  child: ExcludeSemantics(
                    child: AnimatedDefaultTextStyle(
                      duration: duration,
                      curve: AppMotion.easeOut,
                      style:
                          (Theme.of(context).textTheme.labelLarge ??
                                  const TextStyle())
                              .copyWith(color: foreground),
                      child: Text(label),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Compact tappable row in a card: icon, title, short description, chevron.
class AppLinkCard extends StatelessWidget {
  const AppLinkCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    child: Card(
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: AppColors.blue),
        title: Text(title, style: Theme.of(context).textTheme.titleSmall),
        subtitle: Text(subtitle, maxLines: 2, overflow: TextOverflow.ellipsis),
        trailing: const Icon(Icons.chevron_right_rounded),
      ),
    ),
  );
}

/// Saffron gradient for Sakhi's avatar. Kept const for const decorations;
/// it matches the light palette. Prefer [AppColors.assistantGradient], which
/// follows the active theme.
const sakhiGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFFFFC24D), Color(0xFFFF8A4C)],
);

/// Sakhi's floating button: a saffron chat bubble with dark ink, whose tail
/// points to the corner it sits in.
class _SakhiButton extends StatelessWidget {
  const _SakhiButton();

  static const _shape = BorderRadius.only(
    topLeft: Radius.circular(18),
    topRight: Radius.circular(18),
    bottomLeft: Radius.circular(18),
    bottomRight: Radius.circular(4),
  );

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.assistantGradient;
    final ink = AppColors.onAssistant;
    return Semantics(
      button: true,
      label: 'Ask Sakhi, your help assistant',
      excludeSemantics: true,
      child: Tooltip(
        message: context.l10n.sakhiTooltip,
        excludeFromSemantics: true,
        child: Pressable(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: colors,
              ),
              borderRadius: _shape,
              boxShadow: [
                BoxShadow(
                  color: colors.last.withValues(alpha: .2),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                key: const ValueKey('sakhi-button'),
                borderRadius: _shape,
                onTap: () => context.push(AppRoutes.assistant),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 12, 16, 12),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.chat_bubble_outline_rounded,
                          color: ink,
                          size: 20,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          context.l10n.sakhiName,
                          style: Theme.of(context).textTheme.labelLarge
                              ?.copyWith(
                                color: ink,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Two-way switch: English and the investor's preferred language
/// (set on the Language page).
class AppLanguageToggle extends ConsumerWidget {
  const AppLanguageToggle({super.key});

  static const _short = {'en': 'EN', 'hi': 'हि', 'mr': 'म'};

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(languageProvider);
    return Semantics(
      label: 'Language',
      container: true,
      child: Container(
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final code in ['en', language.preferred])
              Semantics(
                button: true,
                selected: code == language.current,
                child: InkWell(
                  key: ValueKey('language-toggle-$code'),
                  customBorder: const StadiumBorder(),
                  onTap: () {
                    if (code != language.current) AppHaptics.select();
                    ref.read(languageProvider.notifier).select(code);
                  },
                  child: ConstrainedBox(
                    // 48 pt hit area around a compact visual pill.
                    constraints: const BoxConstraints(
                      minWidth: 44,
                      minHeight: 48,
                    ),
                    child: Center(
                      widthFactor: 1,
                      child: AnimatedContainer(
                        duration: AppMotion.of(context, AppMotion.fast),
                        curve: AppMotion.easeOut,
                        constraints: const BoxConstraints(minWidth: 36),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpace.sm,
                          vertical: AppSpace.xs,
                        ),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: code == language.current
                              ? AppColors.blue
                              : AppColors.blue.withValues(alpha: 0),
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                        child: Text(
                          _short[code] ?? code.toUpperCase(),
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: code == language.current
                                ? AppColors.onBlue
                                : AppColors.primaryText,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
