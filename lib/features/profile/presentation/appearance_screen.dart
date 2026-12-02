import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/theme_choice.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../l10n/l10n.dart';

/// Pick Light, Dark or Rose. The choice applies at once.
class AppearanceScreen extends ConsumerWidget {
  const AppearanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final selected = ref.watch(themeProvider);
    final options = {
      AppThemeChoice.light: (l10n.themeLight, l10n.themeLightNote),
      AppThemeChoice.dark: (l10n.themeDark, l10n.themeDarkNote),
      AppThemeChoice.rose: (l10n.themeRose, l10n.themeRoseNote),
    };
    return Scaffold(
      appBar: AppBar(title: Text(l10n.appearanceTitle)),
      body: AppAdaptiveBody(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(l10n.appearanceIntro),
            const SizedBox(height: 12),
            Card(
              child: Column(
                children: [
                  for (final (index, MapEntry(key: choice, value: (name, note)))
                      in options.entries.indexed) ...[
                    if (index > 0) const Divider(height: 1, indent: 16),
                    ListTile(
                      key: ValueKey('theme-${choice.name}'),
                      onTap: () =>
                          ref.read(themeProvider.notifier).select(choice),
                      leading: _Swatch(choice.palette),
                      title: Text(
                        name,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(note),
                      trailing: Icon(
                        choice == selected
                            ? Icons.radio_button_checked
                            : Icons.radio_button_unchecked,
                        color: choice == selected
                            ? AppColors.blue
                            : AppColors.secondaryText,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A small preview of a theme: its background with the action colour.
class _Swatch extends StatelessWidget {
  const _Swatch(this.palette);

  final AppPalette palette;

  @override
  Widget build(BuildContext context) => Container(
    width: 40,
    height: 40,
    padding: const EdgeInsets.all(8),
    decoration: BoxDecoration(
      color: palette.background,
      shape: BoxShape.circle,
      border: Border.all(color: AppColors.border),
    ),
    child: DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [palette.blue, palette.heroGradient.last],
        ),
      ),
    ),
  );
}
