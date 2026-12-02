import 'dart:typed_data';

import '../domain/onboarding_application.dart';
import 'onboarding_repository.dart';

/// Offline stand-in for the KYC provider.
///
/// [existingKycPan] behaves as a PAN that already has KYC; any other valid PAN
/// goes through Aadhaar OTP, selfie and review. Any six-digit OTP works.
/// Submitted applications stay under review (a real review takes hours/days).
class MockOnboardingRepository implements OnboardingRepository {
  static const existingKycPan = 'ABCDE1234F';

  static KycDetails _sampleDetails(String source) => KycDetails(
    fullName: 'Priya Nair',
    dateOfBirth: '1990-04-12',
    gender: 'Female',
    address: '14 Lake View Road, Indiranagar, Bengaluru, Karnataka 560038',
    source: source,
  );

  var _application = const OnboardingApplication(
    applicationId: 'mock-onboarding',
    applicationReference: 'SC-DEMO-0001',
    status: KycStatus.notStarted,
  );

  @override
  Future<OnboardingApplication> startOrResume() async => _application;

  @override
  Future<OnboardingApplication> startKyc({
    required OnboardingApplication application,
    required String pan,
    required String aadhaarNumber,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    final maskedPan = '******${pan.substring(6)}';
    final maskedAadhaar = 'XXXX XXXX ${aadhaarNumber.substring(8)}';
    if (pan == existingKycPan) {
      return _application = _application.copyWith(
        status: KycStatus.completed,
        maskedPan: maskedPan,
        maskedAadhaar: maskedAadhaar,
        details: _sampleDetails('Existing KYC record (KRA, sample data)'),
      );
    }
    return _application = _application.copyWith(
      status: KycStatus.otpSent,
      maskedPan: maskedPan,
      maskedAadhaar: maskedAadhaar,
      otpSentTo: '******3210',
    );
  }

  @override
  Future<OnboardingApplication> verifyKycOtp({
    required OnboardingApplication application,
    required String otp,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    return _application = _application.copyWith(
      status: KycStatus.selfieRequired,
      details: _sampleDetails('Aadhaar e-KYC (sample data)'),
    );
  }

  @override
  Future<OnboardingApplication> uploadSelfie({
    required OnboardingApplication application,
    required Uint8List photo,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    return _application = _application.copyWith(
      status: KycStatus.readyToSubmit,
    );
  }

  @override
  Future<OnboardingApplication> submitKyc(
    OnboardingApplication application,
  ) async => _application = _application.copyWith(
    status: KycStatus.underReview,
    submittedAt: DateTime.now(),
  );

  /// Test helper for the on-screen test panel: jumps straight to [status]
  /// with matching sample data.
  OnboardingApplication jumpTo(KycStatus status) {
    final started = status != KycStatus.notStarted;
    final hasDetails = const {
      KycStatus.selfieRequired,
      KycStatus.readyToSubmit,
      KycStatus.underReview,
      KycStatus.completed,
    }.contains(status);
    return _application = OnboardingApplication(
      applicationId: _application.applicationId,
      applicationReference: _application.applicationReference,
      status: status,
      maskedPan: started ? '******234F' : null,
      maskedAadhaar: started ? 'XXXX XXXX 1234' : null,
      otpSentTo: started ? '******3210' : null,
      details: hasDetails
          ? _sampleDetails('Aadhaar e-KYC (sample data)')
          : null,
      submittedAt:
          status == KycStatus.underReview || status == KycStatus.completed
          ? DateTime.now()
          : null,
      rejectionReason: status == KycStatus.rejected
          ? 'The selfie did not match the Aadhaar photo (sample reason).'
          : null,
    );
  }
}
