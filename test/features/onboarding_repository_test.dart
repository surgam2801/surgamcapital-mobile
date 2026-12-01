import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:surgam_capital/features/onboarding/data/mock_onboarding_repository.dart';
import 'package:surgam_capital/features/onboarding/domain/onboarding_application.dart';

void main() {
  test('existing KYC for the PAN completes immediately', () async {
    final repository = MockOnboardingRepository();
    final application = await repository.startKyc(
      application: await repository.startOrResume(),
      pan: MockOnboardingRepository.existingKycPan,
      aadhaarNumber: '234567891234',
    );

    expect(application.status, KycStatus.completed);
    expect(application.canInvest, isTrue);
    expect(application.details!.source, contains('Existing KYC'));
  });

  test(
    'new KYC goes through Aadhaar OTP and selfie, then waits for review',
    () async {
      final repository = MockOnboardingRepository();
      var application = await repository.startKyc(
        application: await repository.startOrResume(),
        pan: 'PQRST6789K',
        aadhaarNumber: '234567891234',
      );
      expect(application.status, KycStatus.otpSent);
      expect(application.maskedPan, '******789K');
      expect(application.maskedAadhaar, 'XXXX XXXX 1234');

      application = await repository.verifyKycOtp(
        application: application,
        otp: '123456',
      );
      expect(application.status, KycStatus.selfieRequired);
      expect(application.details!.fullName, isNotEmpty);

      application = await repository.uploadSelfie(
        application: application,
        photo: Uint8List(1),
      );
      expect(application.status, KycStatus.readyToSubmit);

      application = await repository.submitKyc(application);
      expect(application.status, KycStatus.underReview);
      expect(application.canInvest, isFalse);
      expect(application.submittedAt, isNotNull);
      expect((await repository.startOrResume()).status, KycStatus.underReview);
    },
  );

  test('API status values map to KYC steps', () {
    expect(KycStatus.fromJson('OTP_SENT'), KycStatus.otpSent);
    expect(KycStatus.fromJson('SELFIE_REQUIRED'), KycStatus.selfieRequired);
    expect(KycStatus.fromJson('READY_TO_SUBMIT'), KycStatus.readyToSubmit);
    expect(KycStatus.fromJson('UNDER_REVIEW'), KycStatus.underReview);
    expect(KycStatus.fromJson('COMPLETED'), KycStatus.completed);
    expect(KycStatus.fromJson('REJECTED'), KycStatus.rejected);
    expect(KycStatus.fromJson(null), KycStatus.notStarted);
  });
}
