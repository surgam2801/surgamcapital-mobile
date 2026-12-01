import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../../../core/errors/app_exception.dart';
import '../domain/onboarding_application.dart';
import 'onboarding_repository.dart';

/// Production KYC journey. The backend checks the KRA for existing KYC, runs
/// Aadhaar e-KYC and the selfie face match with the provider, and returns only
/// masked identifiers, the fetched details and the current status.
class ApiOnboardingRepository implements OnboardingRepository {
  ApiOnboardingRepository(this._dio);

  final Dio _dio;

  @override
  Future<OnboardingApplication> startOrResume() =>
      _send('/api/v1/onboarding', null);

  @override
  Future<OnboardingApplication> startKyc({
    required OnboardingApplication application,
    required String pan,
    required String aadhaarNumber,
  }) => _send(_path(application, 'start'), {
    'pan': pan,
    'aadhaarNumber': aadhaarNumber,
    'consent': true,
  });

  @override
  Future<OnboardingApplication> verifyKycOtp({
    required OnboardingApplication application,
    required String otp,
  }) => _send(_path(application, 'verify-otp'), {'otp': otp});

  @override
  Future<OnboardingApplication> uploadSelfie({
    required OnboardingApplication application,
    required Uint8List photo,
  }) => _send(
    _path(application, 'selfie'),
    FormData.fromMap({
      'photo': MultipartFile.fromBytes(photo, filename: 'selfie.jpg'),
    }),
  );

  @override
  Future<OnboardingApplication> submitKyc(OnboardingApplication application) =>
      _send(_path(application, 'submit'), null);

  String _path(OnboardingApplication application, String action) =>
      '/api/v1/onboarding/${application.applicationId}/kyc/$action';

  Future<OnboardingApplication> _send(String path, Object? data) async {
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
