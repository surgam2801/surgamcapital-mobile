import 'dart:typed_data';

import '../domain/onboarding_application.dart';

/// KYC onboarding.
///
/// [startKyc] checks for an existing KYC record for the PAN. If one exists the
/// application is [KycStatus.completed] straight away. Otherwise the investor
/// e-authenticates with an Aadhaar OTP, uploads a live selfie and submits for
/// review, which can take hours or days ([KycStatus.underReview]).
abstract interface class OnboardingRepository {
  /// The investor's application with its latest KYC status.
  Future<OnboardingApplication> startOrResume();

  /// Checks for existing KYC; if none, sends an OTP to the mobile linked to
  /// [aadhaarNumber]. The full Aadhaar number is never stored.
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

  /// Uploads the live selfie (JPEG) used for the face match.
  Future<OnboardingApplication> uploadSelfie({
    required OnboardingApplication application,
    required Uint8List photo,
  });

  /// Investor confirms the details and submits them for review.
  Future<OnboardingApplication> submitKyc(OnboardingApplication application);
}
