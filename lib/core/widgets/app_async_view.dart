import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/l10n.dart';
import '../errors/app_exception.dart';
import '../theme/app_colors.dart';

/// The API's message for [error], or a general one.
String errorMessage(BuildContext context, Object? error) =>
    error is AppException ? error.message : context.l10n.somethingWentWrong;

void showMessage(BuildContext context, String message) => ScaffoldMessenger.of(
  context,
).showSnackBar(SnackBar(content: Text(message)));

/// Shows a loading indicator, the error with a Retry button, or the data.
/// Data already on screen stays there while it is refreshed.
class AppAsyncView<T> extends StatelessWidget {
  const AppAsyncView({
    super.key,
    required this.value,
    required this.onRetry,
    required this.builder,
  });

  final AsyncValue<T> value;
  final VoidCallback onRetry;
  final Widget Function(T data) builder;

  @override
  Widget build(BuildContext context) => value.when(
    data: builder,
    loading: () => const Padding(
      padding: EdgeInsets.all(24),
      child: Center(child: CircularProgressIndicator()),
    ),
    error: (error, _) => AppMessageState(
      icon: Icons.cloud_off_rounded,
      message: errorMessage(context, error),
      action: context.l10n.retry,
      onAction: onRetry,
    ),
  );
}

/// A centred message for empty and error states, with an optional action.
class AppMessageState extends StatelessWidget {
  const AppMessageState({
    super.key,
    required this.message,
    this.icon = Icons.inbox_outlined,
    this.action,
    this.onAction,
  });

  final String message;
  final IconData icon;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(24),
    child: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 36, color: AppColors.secondaryText),
          const SizedBox(height: 8),
          Text(message, textAlign: TextAlign.center),
          if (action != null) ...[
            const SizedBox(height: 12),
            OutlinedButton(onPressed: onAction, child: Text(action!)),
          ],
        ],
      ),
    ),
  );
}
