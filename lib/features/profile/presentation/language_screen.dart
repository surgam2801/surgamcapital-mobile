import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_haptics.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../l10n/l10n.dart';

/// Choose the app language. Scheme names, NAVs and legal risk text stay as
/// filed, whatever the language.
class LanguageScreen extends ConsumerStatefulWidget {
  const LanguageScreen({super.key});

  @override
  ConsumerState<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends ConsumerState<LanguageScreen> {
  late String _selected = ref.read(languageProvider).current;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.languageTitle),
        // Opened by a deep link there is nothing to pop: go to Profile.
        leading: context.canPop()
            ? null
            : BackButton(onPressed: () => context.go(AppRoutes.dashboard)),
      ),
      body: AppAdaptiveBody(
        contentMaxWidth: 720,
        bottomAction: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: ElevatedButton(
              key: const ValueKey('language-apply'),
              onPressed: () async {
                await ref.read(languageProvider.notifier).select(_selected);
                if (!context.mounted) return;
                context.canPop()
                    ? context.pop()
                    : context.go(AppRoutes.dashboard);
              },
              child: Text(l10n.languageApply),
            ),
          ),
        ),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(l10n.languageIntro),
            const SizedBox(height: 12),
            Card(
              child: Column(
                children: [
                  for (final (index, (code, native, english))
                      in appLanguages.indexed) ...[
                    if (index > 0) const Divider(height: 1, indent: 16),
                    MergeSemantics(
                      child: Semantics(
                        inMutuallyExclusiveGroup: true,
                        checked: code == _selected,
                        selected: code == _selected,
                        child: ListTile(
                          key: ValueKey('language-$code'),
                          onTap: () {
                            if (code != _selected) AppHaptics.select();
                            setState(() => _selected = code);
                          },
                          title: Text.rich(
                            TextSpan(
                              text: native,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                              children: [
                                if (english.isNotEmpty)
                                  TextSpan(
                                    text: '  $english',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodySmall,
                                  ),
                              ],
                            ),
                          ),
                          trailing: ExcludeSemantics(
                            child: Icon(
                              code == _selected
                                  ? Icons.radio_button_checked
                                  : Icons.radio_button_unchecked,
                              color: code == _selected
                                  ? AppColors.blue
                                  : AppColors.secondaryText,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(AppSpace.lg),
              decoration: BoxDecoration(
                color: AppColors.surfaceRaised,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Text(l10n.languageNote),
            ),
          ],
        ),
      ),
    );
  }
}
