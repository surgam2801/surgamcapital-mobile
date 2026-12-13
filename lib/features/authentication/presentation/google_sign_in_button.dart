import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/firebase/firebase_bootstrap.dart';
import '../../../core/firebase/firebase_config.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../onboarding/data/onboarding_providers.dart';
import '../application/auth_state.dart';
import '../data/authentication_providers.dart';
import '../data/firebase_authentication_repository.dart';

/// "Continue with Google", shown only when Firebase and Google sign-in are
/// configured for this build.
class GoogleSignInButton extends ConsumerStatefulWidget {
  const GoogleSignInButton({super.key});

  @override
  ConsumerState<GoogleSignInButton> createState() => _GoogleSignInButtonState();
}

class _GoogleSignInButtonState extends ConsumerState<GoogleSignInButton> {
  bool _loading = false;
  String? _error;

  Future<void> _signIn(FirebaseAuthenticationRepository repo) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final isNew = await repo.signInWithGoogle();
      final home = isNew
          ? AppRoutes.onboarding
          : await ref.read(signedInHomeProvider.future);
      if (!mounted) return;
      ref.read(authenticatedProvider.notifier).authenticated();
      logEvent(isNew ? 'sign_up' : 'login', {'method': 'google'});
      context.go(home);
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = friendlyError(
            error,
            'Google sign-in failed. Please try again.',
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final repo = ref.watch(authenticationRepositoryProvider);
    if (!FirebaseConfig.googleSignInEnabled ||
        repo is! FirebaseAuthenticationRepository) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 12),
        Text(
          'or',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.secondaryText),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          key: const Key('google-sign-in'),
          onPressed: _loading ? null : () => _signIn(repo),
          icon: _loading
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.account_circle_outlined),
          label: const Text('Continue with Google'),
        ),
        if (_error != null) ...[
          const SizedBox(height: 8),
          Text(_error!, style: TextStyle(color: AppColors.error)),
        ],
      ],
    );
  }
}
