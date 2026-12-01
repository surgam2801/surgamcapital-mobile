import '../domain/onboarding_application.dart';
import 'onboarding_repository.dart';

/// Offline stand-in for the KYC provider. Any valid PAN, Aadhaar number and
/// six-digit OTP succeed and return the same sample investor.
class MockOnboardingRepository implements OnboardingRepository {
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
    return _application = OnboardingApplication(
      applicationId: _application.applicationId,
      applicationReference: _application.applicationReference,
      status: KycStatus.otpSent,
      maskedPan: '******${pan.substring(6)}',
      maskedAadhaar: 'XXXX XXXX ${aadhaarNumber.substring(8)}',
      otpSentTo: '******3210',
    );
  }

  @override
  Future<OnboardingApplication> verifyKycOtp({
    required OnboardingApplication application,
    required String otp,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    return _application = OnboardingApplication(
      applicationId: _application.applicationId,
      applicationReference: _application.applicationReference,
      status: KycStatus.detailsFetched,
      maskedPan: _application.maskedPan,
      maskedAadhaar: _application.maskedAadhaar,
      details: const KycDetails(
        fullName: 'Priya Nair',
        dateOfBirth: '1990-04-12',
        gender: 'Female',
        address: '14 Lake View Road, Indiranagar, Bengaluru, Karnataka 560038',
        source: 'Aadhaar e-KYC (sample data)',
      ),
    );
  }

  @override
  Future<OnboardingApplication> confirmKyc(
    OnboardingApplication application,
  ) async => _application = OnboardingApplication(
    applicationId: _application.applicationId,
    applicationReference: _application.applicationReference,
    status: KycStatus.completed,
    maskedPan: _application.maskedPan,
    maskedAadhaar: _application.maskedAadhaar,
    details: _application.details,
  );
}
