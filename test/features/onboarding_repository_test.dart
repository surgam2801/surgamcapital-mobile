import 'package:flutter_test/flutter_test.dart';
import 'package:surgam_capital/features/onboarding/data/mock_onboarding_repository.dart';
import 'package:surgam_capital/features/onboarding/domain/onboarding_application.dart';

void main() {
  test(
    'mock KYC fetches details after Aadhaar OTP and keeps only masked ids',
    () async {
      final repository = MockOnboardingRepository();
      var application = await repository.startOrResume();
      expect(application.status, KycStatus.notStarted);

      application = await repository.startKyc(
        application: application,
        pan: 'ABCDE1234F',
        aadhaarNumber: '234567891234',
      );
      expect(application.status, KycStatus.otpSent);
      expect(application.maskedPan, '******234F');
      expect(application.maskedAadhaar, 'XXXX XXXX 1234');
      expect(application.details, isNull);

      application = await repository.verifyKycOtp(
        application: application,
        otp: '123456',
      );
      expect(application.status, KycStatus.detailsFetched);
      expect(application.details!.fullName, isNotEmpty);
      expect(application.details!.address, isNotEmpty);

      application = await repository.confirmKyc(application);
      expect(application.status, KycStatus.completed);
      expect((await repository.startOrResume()).status, KycStatus.completed);
    },
  );

  test('API status values map to KYC steps', () {
    expect(KycStatus.fromJson('OTP_SENT'), KycStatus.otpSent);
    expect(KycStatus.fromJson('DETAILS_FETCHED'), KycStatus.detailsFetched);
    expect(KycStatus.fromJson('COMPLETED'), KycStatus.completed);
    expect(KycStatus.fromJson(null), KycStatus.notStarted);
  });
}
