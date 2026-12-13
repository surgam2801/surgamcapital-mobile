import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/firebase/firebase_bootstrap.dart';
import '../../../core/firebase/firebase_config.dart';
import '../../../core/network/dio_client.dart';
import 'api_authentication_repository.dart';
import 'authentication_repository.dart';
import 'firebase_authentication_repository.dart';
import 'mock_authentication_repository.dart';
import 'token_storage.dart';
import '../application/auth_state.dart';

/// 'api' (default) or 'mock', set with --dart-define=AUTH_MODE=...
/// Sign-in itself goes through Firebase whenever the build has Firebase
/// settings (see FirebaseConfig); AUTH_MODE still picks the data sources.
const authMode = String.fromEnvironment('AUTH_MODE', defaultValue: 'api');

final authenticationRepositoryProvider = Provider<AuthenticationRepository>((
  ref,
) {
  if (firebaseReady && FirebaseConfig.authEnabled) {
    return FirebaseAuthenticationRepository(
      tokenStorage: ref.watch(tokenStorageProvider),
    );
  }
  if (authMode == 'mock') return MockAuthenticationRepository();
  if (authMode != 'api') {
    throw StateError('Unsupported AUTH_MODE "$authMode". Use "api" or "mock".');
  }

  return ApiAuthenticationRepository(
    dio: ref.watch(apiDioProvider),
    tokenStorage: ref.watch(tokenStorageProvider),
  );
});

final apiDioProvider = Provider((ref) {
  final storage = ref.watch(tokenStorageProvider);
  return DioClient(
    tokenStorage: storage,
    onSessionExpired: () => ref.read(authenticatedProvider.notifier).clear(),
  ).dio;
});
