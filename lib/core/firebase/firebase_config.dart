import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Firebase settings come from build-time defines, so nothing about the
/// Firebase project is stored in this public repository. CI writes them from
/// the FIREBASE_CONFIG_JSON secret and passes `--dart-define-from-file`.
/// When they are missing the app runs without Firebase.
class FirebaseConfig {
  const FirebaseConfig._();

  static const _projectId = String.fromEnvironment('FIREBASE_PROJECT_ID');
  static const _senderId = String.fromEnvironment(
    'FIREBASE_MESSAGING_SENDER_ID',
  );
  static const _storageBucket = String.fromEnvironment(
    'FIREBASE_STORAGE_BUCKET',
  );
  static const _authDomain = String.fromEnvironment('FIREBASE_AUTH_DOMAIN');

  static const _androidApiKey = String.fromEnvironment(
    'FIREBASE_ANDROID_API_KEY',
  );
  static const _androidAppId = String.fromEnvironment(
    'FIREBASE_ANDROID_APP_ID',
  );
  static const _iosApiKey = String.fromEnvironment('FIREBASE_IOS_API_KEY');
  static const _iosAppId = String.fromEnvironment('FIREBASE_IOS_APP_ID');
  static const _iosBundleId = String.fromEnvironment('FIREBASE_IOS_BUNDLE_ID');
  static const _webApiKey = String.fromEnvironment('FIREBASE_WEB_API_KEY');
  static const _webAppId = String.fromEnvironment('FIREBASE_WEB_APP_ID');
  static const _measurementId = String.fromEnvironment(
    'FIREBASE_MEASUREMENT_ID',
  );

  /// OAuth client IDs for Google sign-in: the Web client (Android needs it
  /// as the server client ID) and the iOS client.
  static const googleWebClientId = String.fromEnvironment(
    'GOOGLE_WEB_CLIENT_ID',
  );
  static const iosClientId = String.fromEnvironment('FIREBASE_IOS_CLIENT_ID');

  /// Set FIREBASE_AUTH=false to keep the existing sign-in even when Firebase
  /// is configured.
  static const _authFlag = String.fromEnvironment(
    'FIREBASE_AUTH',
    defaultValue: 'true',
  );

  /// The options for the platform the app is running on, or null when this
  /// build has no Firebase settings for it.
  static FirebaseOptions? get currentPlatform {
    if (_projectId.isEmpty || _senderId.isEmpty) return null;
    String? bucket = _storageBucket.isEmpty ? null : _storageBucket;
    if (kIsWeb) {
      if (_webApiKey.isEmpty || _webAppId.isEmpty) return null;
      return FirebaseOptions(
        apiKey: _webApiKey,
        appId: _webAppId,
        messagingSenderId: _senderId,
        projectId: _projectId,
        authDomain: _authDomain.isEmpty ? null : _authDomain,
        storageBucket: bucket,
        measurementId: _measurementId.isEmpty ? null : _measurementId,
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        if (_androidApiKey.isEmpty || _androidAppId.isEmpty) return null;
        return FirebaseOptions(
          apiKey: _androidApiKey,
          appId: _androidAppId,
          messagingSenderId: _senderId,
          projectId: _projectId,
          storageBucket: bucket,
        );
      case TargetPlatform.iOS:
        if (_iosApiKey.isEmpty || _iosAppId.isEmpty) return null;
        return FirebaseOptions(
          apiKey: _iosApiKey,
          appId: _iosAppId,
          messagingSenderId: _senderId,
          projectId: _projectId,
          storageBucket: bucket,
          iosBundleId: _iosBundleId.isEmpty ? null : _iosBundleId,
        );
      default:
        return null;
    }
  }

  static bool get isConfigured => currentPlatform != null;

  static bool get authEnabled => isConfigured && _authFlag != 'false';

  /// Google sign-in needs its OAuth client IDs on top of the Firebase app.
  static bool get googleSignInEnabled {
    if (!authEnabled || kIsWeb) return false;
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      return iosClientId.isNotEmpty;
    }
    return googleWebClientId.isNotEmpty;
  }
}
