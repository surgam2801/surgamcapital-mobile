import '../domain/onboarding_application.dart';

/// KYC onboarding: the investor gives PAN and Aadhaar, confirms an Aadhaar
/// OTP, and the identity details are fetched from the KYC provider.
abstract interface class OnboardingRepository {
  Future<OnboardingApplication> startOrResume();

  /// Sends an OTP to the mobile linked to [aadhaarNumber]. The full Aadhaar
  /// number is passed through to the provider and never stored.
  Future<OnboardingApplication> startKyc({
    required OnboardingApplication application,
    required String pan,
    required String aadhaarNumber,
  });

  /// Verifies the Aadhaar OTP and returns the fetched [KycDetails].
  Future<OnboardingApplication> verifyKycOtp({
    required OnboardingApplication application,
    required String otp,
  });

  /// Investor confirms the fetched details; they are stored and KYC completes.
  Future<OnboardingApplication> confirmKyc(OnboardingApplication application);
}
