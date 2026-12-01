import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_financial_widgets.dart';
import '../../../core/widgets/app_shell.dart';
import '../data/onboarding_providers.dart';
import '../domain/onboarding_application.dart';

/// KYC completion: PAN + Aadhaar → Aadhaar OTP → confirm fetched details.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _pan = TextEditingController();
  final _aadhaar = TextEditingController();
  final _otp = TextEditingController();
  OnboardingApplication? _application;
  bool _consent = false;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _run(() => ref.read(onboardingRepositoryProvider).startOrResume());
  }

  @override
  void dispose() {
    _pan.dispose();
    _aadhaar.dispose();
    _otp.dispose();
    super.dispose();
  }

  /// Runs one repository call with a shared loading and error state.
  Future<void> _run(Future<OnboardingApplication> Function() call) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final application = await call();
      if (mounted) setState(() => _application = application);
    } on AppException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'Something went wrong. Try again.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _startKyc() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (!_consent) {
      setState(() => _error = 'Please give consent to fetch your KYC details.');
      return;
    }
    _run(
      () => ref
          .read(onboardingRepositoryProvider)
          .startKyc(
            application: _application!,
            pan: _pan.text.trim(),
            aadhaarNumber: Validators.digitsOnly(_aadhaar.text),
          ),
    );
  }

  void _verifyOtp() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    _run(
      () => ref
          .read(onboardingRepositoryProvider)
          .verifyKycOtp(application: _application!, otp: _otp.text),
    );
  }

  void _confirm() => _run(
    () => ref.read(onboardingRepositoryProvider).confirmKyc(_application!),
  );

  @override
  Widget build(BuildContext context) {
    final application = _application;
    return Scaffold(
      appBar: AppBar(title: const Text('Complete KYC')),
      body: AppAdaptiveBody(
        selectedTab: AppTab.profile,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: application == null
                  ? _loadingOrError()
                  : Form(key: _formKey, child: _content(application)),
            ),
          ),
        ),
      ),
    );
  }

  Widget _loadingOrError() => Padding(
    padding: const EdgeInsets.only(top: 48),
    child: Center(
      child: _error == null
          ? const CircularProgressIndicator()
          : Column(
              children: [
                Text(_error!),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () => _run(
                    () =>
                        ref.read(onboardingRepositoryProvider).startOrResume(),
                  ),
                  child: const Text('Retry'),
                ),
              ],
            ),
    ),
  );

  Widget _content(OnboardingApplication application) {
    final (step, panel) = switch (application.status) {
      KycStatus.notStarted => (1, _identityStep()),
      KycStatus.otpSent => (2, _otpStep(application)),
      KycStatus.detailsFetched => (3, _confirmStep(application.details!)),
      KycStatus.completed => (3, _completed(application)),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const AppPageHeader(
          eyebrow: 'KYC',
          title: 'Complete your KYC',
          subtitle:
              'Enter your PAN and Aadhaar. Your details are fetched securely '
              'from official records, so there are no forms to fill.',
        ),
        AppProgressSteps(
          labels: const ['PAN & Aadhaar', 'Verify OTP', 'Confirm details'],
          currentStep: step,
          completed: application.status == KycStatus.completed,
        ),
        const SizedBox(height: 16),
        AppPanel(child: panel),
        if (_error != null) ...[
          const SizedBox(height: 12),
          Text(_error!, style: const TextStyle(color: AppColors.error)),
        ],
        const SizedBox(height: 16),
        const AppSourceNote(
          source: 'Secure',
          caption:
              'KYC takes about 3 minutes using Aadhaar OTP. Only the last four '
              'digits of your Aadhaar are kept.',
        ),
      ],
    );
  }

  Widget _identityStep() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      TextFormField(
        key: const ValueKey('kyc-pan'),
        controller: _pan,
        textCapitalization: TextCapitalization.characters,
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp('[A-Za-z0-9]')),
          LengthLimitingTextInputFormatter(10),
          _UpperCaseFormatter(),
        ],
        decoration: const InputDecoration(
          labelText: 'PAN number',
          hintText: 'ABCDE1234F',
        ),
        validator: Validators.pan,
      ),
      const SizedBox(height: 12),
      TextFormField(
        key: const ValueKey('kyc-aadhaar'),
        controller: _aadhaar,
        keyboardType: TextInputType.number,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(12),
        ],
        decoration: const InputDecoration(
          labelText: 'Aadhaar number',
          hintText: '12-digit Aadhaar number',
        ),
        validator: Validators.aadhaar,
      ),
      const SizedBox(height: 8),
      CheckboxListTile(
        key: const ValueKey('kyc-consent'),
        value: _consent,
        onChanged: (value) => setState(() => _consent = value ?? false),
        contentPadding: EdgeInsets.zero,
        controlAffinity: ListTileControlAffinity.leading,
        title: const Text(
          'I consent to Surgam Capital fetching my KYC details using my PAN '
          'and Aadhaar for investment account opening.',
        ),
      ),
      const SizedBox(height: 8),
      PrimaryButton(label: 'Continue', loading: _loading, onPressed: _startKyc),
    ],
  );

  Widget _otpStep(OnboardingApplication application) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        'Enter the OTP sent to the mobile number linked to Aadhaar '
        '${application.maskedAadhaar} (${application.otpSentTo}).',
      ),
      const SizedBox(height: 12),
      TextFormField(
        key: const ValueKey('kyc-otp'),
        controller: _otp,
        keyboardType: TextInputType.number,
        maxLength: 6,
        decoration: const InputDecoration(
          labelText: 'Six-digit OTP',
          counterText: '',
        ),
        validator: Validators.otp,
      ),
      const SizedBox(height: 12),
      PrimaryButton(
        label: 'Verify and fetch details',
        loading: _loading,
        onPressed: _verifyOtp,
      ),
      TextButton(
        onPressed: _loading ? null : _startKyc,
        child: const Text('Resend OTP'),
      ),
    ],
  );

  Widget _confirmStep(KycDetails details) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      AppSectionHeading(
        title: 'Your details',
        subtitle: 'Fetched from ${details.source}. Check that they are yours.',
      ),
      _detailsList(details),
      const SizedBox(height: 16),
      PrimaryButton(
        label: 'Confirm and complete KYC',
        loading: _loading,
        onPressed: _confirm,
      ),
    ],
  );

  Widget _completed(OnboardingApplication application) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Align(
        alignment: Alignment.centerLeft,
        child: AppStatusBadge(
          label: 'KYC complete',
          icon: Icons.verified_rounded,
          tone: AppStatusTone.success,
        ),
      ),
      const SizedBox(height: 12),
      _detailsList(application.details!),
      const SizedBox(height: 16),
      PrimaryButton(
        label: 'Explore mutual funds',
        onPressed: () => context.go(AppRoutes.explore),
      ),
    ],
  );

  Widget _detailsList(KycDetails details) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (label, value) in [
        ('Name', details.fullName),
        ('Date of birth', details.dateOfBirth),
        ('Gender', details.gender),
        ('Address', details.address),
        ('PAN', _application!.maskedPan ?? '—'),
        ('Aadhaar', _application!.maskedAadhaar ?? '—'),
      ])
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 110,
                child: Text(
                  label,
                  style: const TextStyle(color: AppColors.secondaryText),
                ),
              ),
              Expanded(
                child: Text(
                  value,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
    ],
  );
}

class _UpperCaseFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) => newValue.copyWith(text: newValue.text.toUpperCase());
}
