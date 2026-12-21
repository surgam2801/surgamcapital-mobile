import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/app_async_view.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../l10n/l10n.dart';
import '../data/content_repository.dart';

/// A public page whose text comes from the API, such as the privacy policy.
class InfoScreen extends ConsumerWidget {
  const InfoScreen({super.key, required this.slug, required this.title});

  final String slug;
  final String title;

  @override
  Widget build(BuildContext context, WidgetRef ref) => AppShell(
    title: title,
    body: AppAsyncView(
      value: ref.watch(pageBodyProvider(slug)),
      onRetry: () => ref.invalidate(pageBodyProvider(slug)),
      builder: (body) => body.trim().isEmpty
          ? AppMessageState(message: context.l10n.pageEmpty)
          : Align(
              alignment: Alignment.centerLeft,
              child: Text(body, style: Theme.of(context).textTheme.bodyLarge),
            ),
    ),
  );
}
