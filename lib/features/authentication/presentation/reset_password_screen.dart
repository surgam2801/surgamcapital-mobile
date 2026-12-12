import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_buttons.dart';
import 'auth_form_layout.dart';
import '../data/authentication_repository.dart';
import '../data/authentication_providers.dart';

class ResetPasswordScreen extends ConsumerStatefulWidget {
  const ResetPasswordScreen({super.key, required this.challenge});

  final AuthChallenge? challenge;

  @override
  ConsumerState<ResetPasswordScreen> createState() =>
      _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _otp = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;
  bool _obscure = true;
  String? _error;

  @override
  void dispose() {
    _otp.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final challenge = widget.challenge;
    if (challenge == null) {
      setState(() => _error = 'Reset request is missing. Please try again.');
      return;
    }
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await ref
          .read(authenticationRepositoryProvider)
          .resetPassword(
            challengeId: challenge.challengeId,
            otp: _otp.text,
            newPassword: _password.text,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password updated. Sign in to continue.')),
      );
      context.go(AppRoutes.login);
    } on AppException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = "We couldn't reset your password. Please try again.",
        );
      }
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
          'Choose a new password',
          style: Theme.of(
            context,
          ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        SizedBox(height: isMobile ? 6 : 8),
        Text(
          'Enter the six-digit reset code sent to your registered mobile and set a new password.',
          style: TextStyle(color: AppColors.secondaryText),
        ),
        SizedBox(height: isMobile ? 18 : 24),
        TextFormField(
          controller: _otp,
          keyboardType: TextInputType.number,
          autofillHints: const [AutofillHints.oneTimeCode],
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          maxLength: 6,
          decoration: const InputDecoration(
            labelText: 'Reset code',
            counterText: '',
          ),
          validator: Validators.otp,
        ),
        SizedBox(height: isMobile ? 12 : 16),
        TextFormField(
          controller: _password,
          obscureText: _obscure,
          autofillHints: const [AutofillHints.newPassword],
          decoration: InputDecoration(
            labelText: 'New password',
            helperText: 'Use at least 12 characters.',
            suffixIcon: IconButton(
              tooltip: _obscure ? 'Show password' : 'Hide password',
              onPressed: () => setState(() => _obscure = !_obscure),
              icon: Icon(
                _obscure
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
              ),
            ),
          ),
          validator: (value) => value != null && value.length >= 12
              ? null
              : 'Password must be at least 12 characters',
        ),
        if (_error != null) ...[
          SizedBox(height: isMobile ? 10 : 12),
          Text(_error!, style: TextStyle(color: AppColors.error)),
        ],
        SizedBox(height: isMobile ? 12 : 16),
        PrimaryButton(
          label: 'Update password',
          loading: _loading,
          onPressed: _submit,
        ),
      ],
    );
  }
}
