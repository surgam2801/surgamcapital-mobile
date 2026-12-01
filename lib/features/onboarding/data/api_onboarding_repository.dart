import 'package:dio/dio.dart';

import '../../../core/errors/app_exception.dart';
import '../domain/onboarding_application.dart';
import 'onboarding_repository.dart';

/// Production KYC journey. The backend calls the KYC provider (Aadhaar
/// e-KYC / KRA) and returns only masked identifiers and the fetched details.
class ApiOnboardingRepository implements OnboardingRepository {
  ApiOnboardingRepository(this._dio);

  final Dio _dio;

  @override
  Future<OnboardingApplication> startOrResume() =>
      _send('/api/v1/onboarding', const {});

  @override
  Future<OnboardingApplication> startKyc({
    required OnboardingApplication application,
    required String pan,
    required String aadhaarNumber,
  }) => _send('/api/v1/onboarding/${application.applicationId}/kyc/start', {
    'pan': pan,
    'aadhaarNumber': aadhaarNumber,
    'consent': true,
  });

  @override
  Future<OnboardingApplication> verifyKycOtp({
    required OnboardingApplication application,
    required String otp,
  }) => _send(
    '/api/v1/onboarding/${application.applicationId}/kyc/verify-otp',
    {'otp': otp},
  );

  @override
  Future<OnboardingApplication> confirmKyc(OnboardingApplication application) =>
      _send(
        '/api/v1/onboarding/${application.applicationId}/kyc/confirm',
        const {},
      );

  Future<OnboardingApplication> _send(
    String path,
    Map<String, dynamic> data,
  ) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(path, data: data);
      final body = response.data;
      final application = body?['data'];
      if (body?['success'] != true || application is! Map<String, dynamic>) {
        throw const AppException('The KYC response was invalid.');
      }
      return OnboardingApplication.fromJson(application);
    } on DioException catch (error) {
      throw AppException.fromDio(
        error,
        'Unable to complete KYC right now. Please retry.',
      );
    }
  }
}
