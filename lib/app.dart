import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/routing/app_router.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_choice.dart';
import 'l10n/l10n.dart';

class SurgamCapitalApp extends ConsumerWidget {
  const SurgamCapitalApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = ref.watch(themeProvider).palette;
    AppColors.palette = palette;
    return MaterialApp.router(
      title: 'Surgam Capital',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.current,
      locale: ref.watch(localeProvider),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      routerConfig: ref.watch(appRouterProvider),
      builder: (context, child) {
        final width = MediaQuery.sizeOf(context).width;
        return _Repaint(
          palette: palette,
          child: Theme(
            data: AppTheme.forWidth(width),
            child: child ?? const SizedBox.shrink(),
          ),
        );
      },
    );
  }
}

/// Rebuilds every screen when the theme changes, since widgets read
/// [AppColors] directly instead of through an inherited widget.
class _Repaint extends StatefulWidget {
  const _Repaint({required this.palette, required this.child});

  final AppPalette palette;
  final Widget child;

  @override
  State<_Repaint> createState() => _RepaintState();
}

class _RepaintState extends State<_Repaint> {
  @override
  void didUpdateWidget(_Repaint oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.palette == widget.palette) return;
    void rebuild(Element element) {
      element.markNeedsBuild();
      // Custom painters read colours while painting, so repaint them too.
      element.renderObject?.markNeedsPaint();
      element.visitChildren(rebuild);
    }

    // The tree can't be walked mid-build, so do it right after this frame.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.visitChildElements(rebuild);
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
