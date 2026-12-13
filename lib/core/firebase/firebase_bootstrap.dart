import 'dart:async';
import 'dart:ui';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';

import 'firebase_config.dart';

/// Whether Firebase started in this run. Everything that uses Firebase
/// checks this first, so a build without Firebase settings still works.
bool firebaseReady = false;

/// Feature flags with their in-app defaults. The same keys are read by the
/// website, so one change in the Firebase console reaches every platform.
const remoteConfigDefaults = <String, Object>{
  'invest_enabled': true,
  'kyc_enabled': true,
  'assistant_enabled': true,
  'maintenance_message': '',
};

Future<void> initFirebase() async {
  final options = FirebaseConfig.currentPlatform;
  if (options == null) return;
  try {
    await Firebase.initializeApp(options: options);
    firebaseReady = true;
  } catch (error) {
    debugPrint('Firebase did not start: $error');
    return;
  }

  if (!kIsWeb) {
    final crashlytics = FirebaseCrashlytics.instance;
    await crashlytics.setCrashlyticsCollectionEnabled(!kDebugMode);
    FlutterError.onError = crashlytics.recordFlutterFatalError;
    PlatformDispatcher.instance.onError = (error, stack) {
      crashlytics.recordError(error, stack, fatal: true);
      return true;
    };
  }

  unawaited(FirebaseAnalytics.instance.logAppOpen());
  unawaited(_initRemoteConfig());
  unawaited(_initMessaging());
}

Future<void> _initRemoteConfig() async {
  try {
    final config = FirebaseRemoteConfig.instance;
    await config.setConfigSettings(
      RemoteConfigSettings(
        fetchTimeout: const Duration(seconds: 10),
        minimumFetchInterval: kDebugMode
            ? const Duration(minutes: 1)
            : const Duration(hours: 1),
      ),
    );
    await config.setDefaults(remoteConfigDefaults);
    await config.fetchAndActivate();
  } catch (error) {
    debugPrint('Remote Config fetch failed: $error');
  }
}

Future<void> _initMessaging() async {
  if (kIsWeb) return;
  try {
    final messaging = FirebaseMessaging.instance;
    await messaging.requestPermission();
    await messaging.setAutoInitEnabled(true);
    // iOS needs an APNs key in Firebase before a token is issued.
    final token = await messaging.getToken();
    if (kDebugMode && token != null) debugPrint('FCM token: $token');
  } catch (error) {
    debugPrint('Push notifications not available: $error');
  }
}

/// Reads a feature flag, falling back to the in-app default when Firebase
/// is not running.
bool featureFlag(String key) {
  if (!firebaseReady) return remoteConfigDefaults[key] as bool? ?? false;
  return FirebaseRemoteConfig.instance.getBool(key);
}

/// Logs an analytics event when Firebase is running.
void logEvent(String name, [Map<String, Object>? parameters]) {
  if (!firebaseReady) return;
  unawaited(
    FirebaseAnalytics.instance.logEvent(name: name, parameters: parameters),
  );
}
