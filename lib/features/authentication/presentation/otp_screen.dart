import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_buttons.dart';
import 'auth_form_layout.dart';
import '../application/auth_state.dart';
import '../data/authentication_repository.dart';
import '../../onboarding/data/onboarding_providers.dart';
import '../data/authentication_providers.dart';
import '../../../core/errors/app_exception.dart';

class OtpScreen extends ConsumerStatefulWidget {
  const OtpScreen({super.key, required this.challenge, this.signUp = false});

  final AuthChallenge? challenge;

  /// Verifying a new account's mobile number rather than a sign-in.
  final bool signUp;

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _otp = TextEditingController();
  Timer? _timer;
  late int _seconds;
  bool _loading = false;
  bool _resending = false;
  String? _error;
  @override
  void initState() {
    super.initState();
    _activeChallenge = widget.challenge;
    _seconds = _activeChallenge?.expiresInSeconds ?? 0;
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    if (mounted) {
      setState(() => _seconds = _activeChallenge?.expiresInSeconds ?? 0);
    }
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        if (_seconds > 0) {
          _seconds--;
        } else {
          _timer?.cancel();
        }
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _otp.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final challenge = _activeChallenge;
    if (challenge == null) {
      setState(
        () => _error = 'Login challenge is missing. Please sign in again.',
      );
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await ref
          .read(authenticationRepositoryProvider)
          .verifyOtp(challengeId: challenge.challengeId, otp: _otp.text);
      if (!mounted) return;
      // First, so that the start page depends on this account's KYC.
      ref.read(authenticatedProvider.notifier).authenticated();
      final home = widget.signUp
          ? AppRoutes.onboarding
          : await ref.read(signedInHomeProvider.future);
      if (!mounted) return;
      context.go(home);
    } on AppException catch (error) {
      if (!mounted) return;
      setState(() => _error = error.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'The OTP could not be verified.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _resend() async {
    final challenge = _activeChallenge;
    if (_seconds > 0 || challenge == null) return;
    setState(() {
      _resending = true;
      _error = null;
    });
    try {
      final renewed = await ref
          .read(authenticationRepositoryProvider)
          .resendOtp(challengeId: challenge.challengeId);
      if (!mounted) return;
      setState(() {
        _resending = false;
        _activeChallenge = renewed;
      });
      _startTimer();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _resending = false;
        _error = friendlyError(
          error,
          "We couldn't resend the OTP. Please try again.",
        );
      });
    }
  }

  AuthChallenge? _activeChallenge;

  @override
  Widget build(BuildContext context) {
    final isMobile = AppTheme.isMobileWidth(MediaQuery.sizeOf(context).width);
    return AuthFormLayout(
      formKey: _formKey,
      onBack: () => context.canPop()
          ? context.pop()
          : context.go(
              widget.signUp ? AppRoutes.registration : AppRoutes.login,
            ),
      children: [
        Text(
          widget.signUp ? 'Verify your mobile number' : 'Verify your identity',
          style: Theme.of(
            context,
          ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        SizedBox(height: isMobile ? 6 : 8),
        Text(
          _activeChallenge == null
              ? 'Your login challenge is missing. Return to login and try again.'
              : 'Enter the six-digit verification code sent to ${_activeChallenge!.maskedDestination}.',
          style: TextStyle(color: AppColors.secondaryText),
        ),
        SizedBox(height: isMobile ? 18 : 24),
        TextFormField(
          key: const Key('otp-field'),
          controller: _otp,
          keyboardType: TextInputType.number,
          autofillHints: const [AutofillHints.oneTimeCode],
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          maxLength: 6,
          textAlign: TextAlign.center,
          style: TextStyle(
            letterSpacing: 6,
            fontWeight: FontWeight.w600,
            fontFeatures: const [FontFeature.tabularFigures()],
            fontSize: isMobile ? 18 : 20,
          ),
          decoration: const InputDecoration(
            labelText: 'Six-digit OTP',
            counterText: '',
          ),
          validator: Validators.otp,
        ),
        if (_error != null) ...[
          SizedBox(height: isMobile ? 6 : 8),
          Text(_error!, style: TextStyle(color: AppColors.error)),
        ],
        SizedBox(height: isMobile ? 12 : 16),
        PrimaryButton(label: 'Verify', loading: _loading, onPressed: _verify),
        SizedBox(height: isMobile ? 12 : 16),
        Center(
          child: _seconds > 0
              ? Text('Resend available in $_seconds seconds')
              : TextButton(
                  onPressed: _resending ? null : _resend,
                  child: _resending
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Resend OTP'),
                ),
        ),
        Center(
          child: TextButton(
            onPressed: widget.signUp
                ? () => context.canPop()
                      ? context.pop()
                      : context.go(AppRoutes.registration)
                : () => context.go(AppRoutes.login),
            child: Text(
              widget.signUp ? 'Change sign-up details' : 'Back to sign in',
            ),
          ),
        ),
      ],
    );
  }
}
