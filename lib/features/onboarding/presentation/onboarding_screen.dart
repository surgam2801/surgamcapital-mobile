import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_financial_widgets.dart';
import '../../../core/widgets/app_shell.dart';
import '../data/mock_onboarding_repository.dart';
import '../data/onboarding_providers.dart';
import '../domain/onboarding_application.dart';

/// Short status title and explanation, shared by the KYC screen, the
/// investor home card and the check before investing.
(String, String) kycStatusText(KycStatus status) => switch (status) {
  KycStatus.notStarted => (
    'Complete your KYC',
    'KYC is needed before you can invest. It takes about 3 minutes.',
  ),
  KycStatus.otpSent || KycStatus.selfieRequired || KycStatus.readyToSubmit => (
    'Finish your KYC',
    'You started KYC. Pick up where you left off.',
  ),
  KycStatus.underReview => (
    'KYC under review',
    'Verification usually takes a few hours and can take up to 2 working '
        'days. You can invest once it is approved.',
  ),
  KycStatus.completed => ('KYC complete', 'You are ready to invest.'),
  KycStatus.rejected => (
    'KYC needs attention',
    'Your KYC could not be verified. Please complete it again.',
  ),
};

/// Returns true when the investor may invest. Otherwise explains the KYC
/// status in a bottom sheet with a way to complete it, and returns false.
Future<bool> ensureKycComplete(BuildContext context, WidgetRef ref) async {
  final application = await ref.read(kycApplicationProvider.future);
  if (application.canInvest || !context.mounted) return application.canInvest;
  final (title, description) = kycStatusText(application.status);
  await showModalBottomSheet<void>(
    context: context,
    useSafeArea: true,
    sheetAnimationStyle: const AnimationStyle(
      duration: AppMotion.sheetIn,
      reverseDuration: AppMotion.sheetOut,
      curve: AppMotion.easeOut,
      reverseCurve: AppMotion.exit,
    ),
    builder: (sheetContext) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: Theme.of(sheetContext).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(description),
          const SizedBox(height: 20),
          PrimaryButton(
            label: application.status == KycStatus.underReview
                ? 'View KYC status'
                : 'Complete KYC',
            onPressed: () {
              Navigator.pop(sheetContext);
              context.push(AppRoutes.onboarding);
            },
          ),
        ],
      ),
    ),
  );
  return false;
}

/// KYC: PAN + Aadhaar → existing KYC found (done), or Aadhaar OTP → live
/// selfie → submit for review.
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
  bool _hideAadhaar = true;

  /// Step the investor switched to; null follows the application status.
  int? _viewStep;
  String? _error;

  @override
  void initState() {
    super.initState();
    _run(
      () => ref.read(kycApplicationProvider.future),
      fallback: "We couldn't load your KYC status. Please try again.",
    );
  }

  @override
  void dispose() {
    _pan.dispose();
    _aadhaar.dispose();
    _otp.dispose();
    super.dispose();
  }

  /// Runs one KYC call with a shared loading and error state, and refreshes
  /// the shared KYC status for other screens.
  Future<void> _run(
    Future<OnboardingApplication> Function() call, {
    required String fallback,
  }) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final application = await call();
      if (!mounted) return;
      setState(() {
        _application = application;
        _viewStep = null;
      });
      ref.invalidate(kycApplicationProvider);
    } on AppException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (_) {
      if (mounted) setState(() => _error = fallback);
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
      fallback: "We couldn't check your PAN and Aadhaar. Please try again.",
    );
  }

  void _verifyOtp() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    _run(
      () => ref
          .read(onboardingRepositoryProvider)
          .verifyKycOtp(application: _application!, otp: _otp.text),
      fallback: "We couldn't verify the OTP. Please try again.",
    );
  }

  Future<void> _takeSelfie() async {
    final photo = await ref.read(selfieCaptureProvider)();
    if (photo == null || !mounted) return;
    await _run(
      () => ref
          .read(onboardingRepositoryProvider)
          .uploadSelfie(application: _application!, photo: photo),
      fallback: "We couldn't upload your selfie. Please try again.",
    );
  }

  void _submit() => _run(
    () => ref.read(onboardingRepositoryProvider).submitKyc(_application!),
    fallback: "We couldn't submit your KYC. Please try again.",
  );

  void _refreshStatus() => _run(
    () => ref.read(onboardingRepositoryProvider).startOrResume(),
    fallback: "We couldn't refresh your KYC status. Please try again.",
  );

  @override
  Widget build(BuildContext context) {
    final application = _application;
    return Scaffold(
      appBar: AppBar(title: const Text('KYC')),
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
                  onPressed: _refreshStatus,
                  child: const Text('Retry'),
                ),
              ],
            ),
    ),
  );

  Widget _content(OnboardingApplication application) {
    final status = application.status;
    final (title, description) = kycStatusText(status);
    final inProgress =
        status != KycStatus.underReview && status != KycStatus.completed;
    final reachedStep = switch (status) {
      KycStatus.otpSent => 2,
      KycStatus.selfieRequired => 3,
      KycStatus.readyToSubmit => 4,
      _ => 1,
    };
    final shownStep = _viewStep ?? reachedStep;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppPageHeader(eyebrow: 'KYC', title: title, subtitle: description),
        if (inProgress) ...[
          AppProgressSteps(
            labels: const ['PAN & Aadhaar', 'Aadhaar OTP', 'Selfie', 'Submit'],
            currentStep: shownStep,
            reachedStep: reachedStep,
            onStepTap: _loading
                ? null
                : (step) => setState(() {
                    _viewStep = step;
                    _error = null;
                  }),
          ),
          const SizedBox(height: 16),
        ],
        AppPanel(
          child: switch (status) {
            KycStatus.underReview => _underReview(application),
            KycStatus.completed => _completed(application),
            _ => switch (shownStep) {
              1 => _identityStep(application),
              2 => _otpStep(application),
              3 => _selfieStep(),
              _ => _submitStep(application),
            },
          },
        ),
        if (_error != null) ...[
          const SizedBox(height: 12),
          Text(_error!, style: TextStyle(color: AppColors.error)),
        ],
        if (inProgress)
          TextButton(
            key: const ValueKey('kyc-skip'),
            onPressed: () async {
              final home = await ref.read(signedInHomeProvider.future);
              if (mounted) context.go(home);
            },
            child: const Text('Skip for now'),
          ),
        const SizedBox(height: 8),
        const AppSourceNote(
          source: 'Secure',
          caption:
              'If you already have KYC, it is confirmed instantly. Otherwise '
              'it takes about 3 minutes with Aadhaar OTP and a selfie. Only the '
              'last four digits of your Aadhaar are kept.',
        ),
        if (ref.read(onboardingRepositoryProvider)
            case final MockOnboardingRepository mock) ...[
          const SizedBox(height: 16),
          _testPanel(mock, status),
        ],
      ],
    );
  }

  /// Mock builds only: jump to any KYC status to test the flows around it.
  Widget _testPanel(MockOnboardingRepository mock, KycStatus current) =>
      Container(
        key: const ValueKey('kyc-test-panel'),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.warning.withValues(alpha: .4)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Test mode · set KYC status',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 2),
            Text(
              'Mock data only. Not shown in production.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final (status, label) in const [
                  (KycStatus.notStarted, 'Not started'),
                  (KycStatus.otpSent, 'OTP sent'),
                  (KycStatus.selfieRequired, 'Selfie step'),
                  (KycStatus.readyToSubmit, 'Review & submit'),
                  (KycStatus.underReview, 'In review'),
                  (KycStatus.completed, 'Completed'),
                  (KycStatus.rejected, 'Rejected'),
                ])
                  AppPillTab(
                    key: ValueKey('kyc-test-${status.name}'),
                    label: label,
                    selected: status == current,
                    onTap: () {
                      setState(() {
                        _application = mock.jumpTo(status);
                        _viewStep = null;
                        _error = null;
                      });
                      ref.invalidate(kycApplicationProvider);
                    },
                  ),
              ],
            ),
          ],
        ),
      );

  Widget _identityStep(OnboardingApplication application) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (application.rejectionReason != null) ...[
        AppSourceNote(
          source: 'Not verified',
          caption: application.rejectionReason!,
          tone: AppStatusTone.warning,
        ),
        const SizedBox(height: 12),
      ],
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
        obscureText: _hideAadhaar,
        enableSuggestions: false,
        autocorrect: false,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(12),
        ],
        decoration: InputDecoration(
          labelText: 'Aadhaar number',
          hintText: '12-digit Aadhaar number',
          suffixIcon: IconButton(
            tooltip: _hideAadhaar
                ? 'Show Aadhaar number'
                : 'Hide Aadhaar number',
            onPressed: () => setState(() => _hideAadhaar = !_hideAadhaar),
            icon: Icon(
              _hideAadhaar
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
            ),
          ),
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
          'I consent to Surgam Capital checking and fetching my KYC details '
          'using my PAN and Aadhaar for investment account opening.',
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
        'No existing KYC was found for your PAN, so let’s complete it now. '
        'Enter the OTP sent to the mobile number linked to Aadhaar '
        '${application.maskedAadhaar} (${application.otpSentTo}).',
      ),
      const SizedBox(height: 12),
      TextFormField(
        key: const ValueKey('kyc-otp'),
        controller: _otp,
        keyboardType: TextInputType.number,
        autofillHints: const [AutofillHints.oneTimeCode],
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        maxLength: 6,
        decoration: const InputDecoration(
          labelText: 'Six-digit OTP',
          counterText: '',
        ),
        validator: Validators.otp,
      ),
      const SizedBox(height: 12),
      PrimaryButton(
        label: 'Verify OTP',
        loading: _loading,
        onPressed: _verifyOtp,
      ),
    ],
  );

  Widget _selfieStep() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Icon(Icons.face_retouching_natural, size: 48, color: AppColors.blue),
      const SizedBox(height: 12),
      const Text(
        'Take a live selfie. It is matched with your Aadhaar photo. Face the '
        'camera in good light, without a cap or sunglasses.',
        textAlign: TextAlign.center,
      ),
      const SizedBox(height: 16),
      PrimaryButton(
        label: 'Take selfie',
        loading: _loading,
        onPressed: _takeSelfie,
      ),
    ],
  );

  Widget _submitStep(OnboardingApplication application) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      AppSectionHeading(
        title: 'Check your details',
        subtitle: 'Fetched from ${application.details!.source}.',
      ),
      _detailsList(application),
      const SizedBox(height: 16),
      PrimaryButton(label: 'Submit KYC', loading: _loading, onPressed: _submit),
    ],
  );

  Widget _underReview(OnboardingApplication application) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Align(
        alignment: Alignment.centerLeft,
        child: AppStatusBadge(
          label: 'Under review',
          icon: Icons.hourglass_top_rounded,
          tone: AppStatusTone.warning,
        ),
      ),
      const SizedBox(height: 12),
      _detailRow(
        'Submitted',
        application.submittedAt == null
            ? '—'
            : formatDate(application.submittedAt!),
      ),
      _detailRow('Reference', application.applicationReference),
      const SizedBox(height: 16),
      OutlinedButton.icon(
        onPressed: _loading ? null : _refreshStatus,
        icon: const Icon(Icons.refresh_rounded),
        label: const Text('Refresh status'),
      ),
      const SizedBox(height: 8),
      PrimaryButton(
        label: 'Explore funds',
        onPressed: () => context.go(AppRoutes.explore),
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
      if (application.details != null) _detailsList(application),
      const SizedBox(height: 16),
      PrimaryButton(
        label: 'Explore funds',
        onPressed: () => context.go(AppRoutes.explore),
      ),
    ],
  );

  Widget _detailsList(OnboardingApplication application) {
    final details = application.details!;
    return Column(
      children: [
        _detailRow('Name', details.fullName),
        _detailRow('Date of birth', details.dateOfBirth),
        _detailRow('Gender', details.gender),
        _detailRow('Address', details.address),
        _detailRow('PAN', application.maskedPan ?? '—'),
        _detailRow('Aadhaar', application.maskedAadhaar ?? '—'),
      ],
    );
  }

  Widget _detailRow(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 110,
          child: Text(label, style: TextStyle(color: AppColors.secondaryText)),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    ),
  );
}

class _UpperCaseFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) => newValue.copyWith(text: newValue.text.toUpperCase());
}
