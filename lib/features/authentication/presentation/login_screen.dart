import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_buttons.dart';
import 'auth_form_layout.dart';
import 'google_sign_in_button.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/firebase/firebase_bootstrap.dart';
import '../../../core/firebase/firebase_config.dart';
import '../../onboarding/data/onboarding_providers.dart';
import '../application/auth_state.dart';
import '../data/authentication_providers.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final challenge = await ref
          .read(authenticationRepositoryProvider)
          .login(username: _username.text.trim(), password: _password.text);
      if (!mounted) return;
      if (challenge.expiresInSeconds == 0) {
        // Signed in without an OTP step (Firebase email sign-in).
        final home = await ref.read(signedInHomeProvider.future);
        if (!mounted) return;
        ref.read(authenticatedProvider.notifier).authenticated();
        logEvent('login');
        context.go(home);
        return;
      }
      context.push(AppRoutes.otp, extra: challenge);
    } on AppException catch (error) {
      if (!mounted) return;
      setState(() => _error = error.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'Unable to start login. Please try again.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = AppTheme.isMobileWidth(MediaQuery.sizeOf(context).width);
    return AutofillGroup(
      child: AuthFormLayout(
        formKey: _formKey,
        onBack: () =>
            context.canPop() ? context.pop() : context.go(AppRoutes.landing),
        children: [
          Text(
            'Welcome back',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 6),
          Text(
            FirebaseConfig.authEnabled
                ? 'Sign in with your email and password.'
                : 'Sign in with your username and password.',
            style: TextStyle(color: AppColors.secondaryText),
          ),
          SizedBox(height: isMobile ? 18 : 24),
          TextFormField(
            key: const Key('username-field'),
            controller: _username,
            autofillHints: const [AutofillHints.username],
            keyboardType: FirebaseConfig.authEnabled
                ? TextInputType.emailAddress
                : TextInputType.text,
            decoration: InputDecoration(
              labelText: FirebaseConfig.authEnabled ? 'Email' : 'Username',
              hintText: FirebaseConfig.authEnabled
                  ? 'Enter your email'
                  : 'Enter your username',
            ),
            validator: Validators.requiredUsername,
            textInputAction: TextInputAction.next,
          ),
          SizedBox(height: isMobile ? 12 : 16),
          TextFormField(
            key: const Key('password-field'),
            controller: _password,
            obscureText: _obscure,
            autofillHints: const [AutofillHints.password],
            decoration: InputDecoration(
              labelText: 'Password',
              hintText: 'Enter your password',
              suffixIcon: IconButton(
                key: const Key('password-toggle'),
                tooltip: _obscure ? 'Show password' : 'Hide password',
                onPressed: () => setState(() => _obscure = !_obscure),
                icon: Icon(
                  _obscure
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              ),
            ),
            validator: Validators.requiredPassword,
            onFieldSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => context.push(AppRoutes.forgotPassword),
              child: const Text('Forgot password?'),
            ),
          ),
          if (_error != null) ...[
            Text(_error!, style: TextStyle(color: AppColors.error)),
            const SizedBox(height: 8),
          ],
          PrimaryButton(
            label: 'Sign in',
            loading: _loading,
            onPressed: _submit,
          ),
          const GoogleSignInButton(),
          const SizedBox(height: 16),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Text('New investor?'),
              TextButton(
                onPressed: () => context.push(AppRoutes.registration),
                child: const Text('Create account'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
