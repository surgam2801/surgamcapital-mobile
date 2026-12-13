import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../core/firebase/firebase_bootstrap.dart';
import '../../../core/firebase/firebase_config.dart';
import '../../authentication/application/auth_state.dart';
import '../../authentication/data/authentication_providers.dart';
import '../../authentication/presentation/google_sign_in_button.dart';

class RegistrationScreen extends ConsumerStatefulWidget {
  const RegistrationScreen({super.key});

  @override
  ConsumerState<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends ConsumerState<RegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _password = TextEditingController();
  final _email = TextEditingController();
  final _mobile = TextEditingController();
  bool _loading = false;
  bool _obscure = true;
  String? _error;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    _email.dispose();
    _mobile.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final challenge = await ref
          .read(authenticationRepositoryProvider)
          .register(
            username: _username.text.trim(),
            password: _password.text,
            email: _email.text.trim(),
            mobileNumber: '+91${Validators.digitsOnly(_mobile.text)}',
          );
      if (!mounted) return;
      if (challenge.expiresInSeconds == 0) {
        // Account created and signed in without an OTP step.
        ref.read(authenticatedProvider.notifier).authenticated();
        logEvent('sign_up');
        context.go(AppRoutes.onboarding);
        return;
      }
      context.push(AppRoutes.registrationOtp, extra: challenge);
    } on AppException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Unable to create your account. Try again.');
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = AppTheme.isMobileWidth(MediaQuery.sizeOf(context).width);
    return AppShell(
      title: 'Create account',
      body: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 620),
        child: Form(
          key: _formKey,
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppPageHeader(
                  eyebrow: 'New account',
                  title: 'Create your investor account',
                  subtitle: FirebaseConfig.authEnabled
                      ? 'Sign up with your email and a password.'
                      : 'We will send an OTP to your mobile number to verify it.',
                ),
                TextFormField(
                  key: const ValueKey('signup-username'),
                  controller: _username,
                  autofillHints: const [AutofillHints.newUsername],
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(labelText: 'Username'),
                  validator: Validators.requiredUsername,
                ),
                SizedBox(height: isMobile ? 10 : 12),
                TextFormField(
                  key: const ValueKey('signup-email'),
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(labelText: 'Email'),
                  validator: (value) =>
                      value != null &&
                          RegExp(
                            r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                          ).hasMatch(value.trim())
                      ? null
                      : 'Enter a valid email address',
                ),
                SizedBox(height: isMobile ? 10 : 12),
                TextFormField(
                  key: const ValueKey('signup-mobile'),
                  controller: _mobile,
                  keyboardType: TextInputType.phone,
                  autofillHints: const [AutofillHints.telephoneNumberNational],
                  textInputAction: TextInputAction.next,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(10),
                  ],
                  decoration: const InputDecoration(
                    labelText: 'Mobile number',
                    prefixText: '+91 ',
                    hintText: '9876543210',
                  ),
                  validator: Validators.indianMobile,
                ),
                SizedBox(height: isMobile ? 10 : 12),
                TextFormField(
                  key: const ValueKey('signup-password'),
                  controller: _password,
                  obscureText: _obscure,
                  autofillHints: const [AutofillHints.newPassword],
                  onFieldSubmitted: (_) => _register(),
                  decoration: InputDecoration(
                    labelText: 'Password',
                    helperText: 'Use at least 12 characters.',
                    suffixIcon: IconButton(
                      key: const ValueKey('signup-password-toggle'),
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
                SizedBox(height: isMobile ? 12 : 16),
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(isMobile ? 16 : 20),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'What happens next',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      SizedBox(height: isMobile ? 10 : 12),
                      Text(
                        FirebaseConfig.authEnabled
                            ? '1. Tell us a little about yourself'
                            : '1. Verify your mobile number with an OTP',
                      ),
                      SizedBox(height: isMobile ? 5 : 6),
                      Text('2. Complete KYC with your PAN and Aadhaar'),
                      SizedBox(height: isMobile ? 5 : 6),
                      Text('3. Explore funds and start investing'),
                    ],
                  ),
                ),
                SizedBox(height: isMobile ? 18 : 24),
                if (_error != null) ...[
                  SizedBox(height: isMobile ? 10 : 12),
                  Text(_error!, style: TextStyle(color: AppColors.error)),
                ],
                SizedBox(height: isMobile ? 12 : 16),
                PrimaryButton(
                  label: 'Create account',
                  loading: _loading,
                  onPressed: _register,
                ),
                const GoogleSignInButton(),
                SizedBox(height: isMobile ? 10 : 12),
                TextButton(
                  onPressed: () => context.go(AppRoutes.login),
                  child: const Text('Back to sign in'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
