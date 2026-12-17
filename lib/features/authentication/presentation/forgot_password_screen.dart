import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/app_routes.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_buttons.dart';
import 'auth_form_layout.dart';
import '../../../core/firebase/firebase_config.dart';
import '../data/authentication_providers.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _identifier = TextEditingController();
  bool _loading = false;
  bool _submitted = false;
  String? _error;

  @override
  void dispose() {
    _identifier.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _loading = true;
      _submitted = false;
      _error = null;
    });
    try {
      final challenge = await ref
          .read(authenticationRepositoryProvider)
          .forgotPassword(identifier: _identifier.text.trim());
      if (!mounted) return;
      setState(() => _submitted = true);
      // Firebase sends a reset link by email, so there is no OTP screen.
      if (challenge.expiresInSeconds == 0) return;
      context.push(AppRoutes.resetPassword, extra: challenge);
    } catch (error) {
      if (!mounted) return;
      setState(
        () => _error = friendlyError(
          error,
          "We couldn't start the password reset. Please try again.",
        ),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = AppTheme.isMobileWidth(MediaQuery.sizeOf(context).width);
    return AuthFormLayout(
      formKey: _formKey,
      onBack: () =>
          context.canPop() ? context.pop() : context.go(AppRoutes.login),
      children: [
        Text(
          'Reset your password',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        SizedBox(height: isMobile ? 6 : 8),
        Text(
          FirebaseConfig.authEnabled
              ? "Enter the email you registered. We'll send you a link to reset your password."
              : 'Enter your username, registered mobile number or email.',
          style: TextStyle(color: AppColors.secondaryText),
        ),
        SizedBox(height: isMobile ? 18 : 24),
        TextFormField(
          controller: _identifier,
          autofillHints: const [AutofillHints.username],
          textInputAction: TextInputAction.done,
          onFieldSubmitted: (_) => _submit(),
          keyboardType: FirebaseConfig.authEnabled
              ? TextInputType.emailAddress
              : TextInputType.text,
          decoration: InputDecoration(
            labelText: FirebaseConfig.authEnabled
                ? 'Registered email'
                : 'Username or registered mobile/email',
          ),
          validator: Validators.requiredIdentifier,
        ),
        if (_error != null) ...[
          SizedBox(height: isMobile ? 10 : 12),
          Text(_error!, style: TextStyle(color: AppColors.error)),
        ],
        if (_submitted) ...[
          SizedBox(height: isMobile ? 10 : 12),
          Text(
            'If the account exists, password reset instructions have been sent.',
            style: TextStyle(color: AppColors.success),
          ),
        ],
        SizedBox(height: isMobile ? 12 : 16),
        PrimaryButton(label: 'Continue', loading: _loading, onPressed: _submit),
        SizedBox(height: isMobile ? 10 : 12),
        Center(
          child: TextButton(
            onPressed: () => context.go(AppRoutes.login),
            child: const Text('Back to sign in'),
          ),
        ),
      ],
    );
  }
}
