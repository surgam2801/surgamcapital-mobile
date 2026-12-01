import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/routing/app_routes.dart';
import '../../authentication/data/authentication_providers.dart';
import '../../portfolio/data/demo_portfolio_repository.dart';
import '../domain/onboarding_application.dart';
import 'api_onboarding_repository.dart';
import 'mock_onboarding_repository.dart';
import 'onboarding_repository.dart';

final onboardingRepositoryProvider = Provider<OnboardingRepository>((ref) {
  if (authMode == 'mock') return MockOnboardingRepository();
  return ApiOnboardingRepository(ref.watch(apiDioProvider));
});

/// The investor's KYC application, shared by the KYC screen, the investor
/// home card and the check before investing. Invalidate it after a change.
final kycApplicationProvider = FutureProvider<OnboardingApplication>(
  (ref) => ref.watch(onboardingRepositoryProvider).startOrResume(),
);

/// Where a signed-in investor starts: the portfolio once KYC is complete,
/// otherwise the investor home, whose KYC card shows what to do next.
/// Builds with the demo portfolio always start on the portfolio.
final signedInHomeProvider = FutureProvider<String>((ref) async {
  if (portfolioDemoMode) return AppRoutes.portfolio;
  try {
    final application = await ref.watch(kycApplicationProvider.future);
    return application.canInvest ? AppRoutes.portfolio : AppRoutes.dashboard;
  } catch (_) {
    return AppRoutes.dashboard;
  }
});

/// Takes a live selfie with the front camera (no gallery), or returns null if
/// the investor cancels.
final selfieCaptureProvider = Provider<Future<Uint8List?> Function()>(
  (ref) => () async {
    final photo = await ImagePicker().pickImage(
      source: ImageSource.camera,
      preferredCameraDevice: CameraDevice.front,
      maxWidth: 1080,
      imageQuality: 80,
    );
    return photo?.readAsBytes();
  },
);
