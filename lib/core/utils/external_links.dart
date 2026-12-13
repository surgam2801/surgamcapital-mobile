import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens a link outside the app; false when it could not be opened.
typedef LinkOpener = Future<bool> Function(String url);

/// Opens payment, mandate and report links from the API, and phone numbers.
final linkOpenerProvider = Provider<LinkOpener>(
  (ref) => (url) async {
    final uri = Uri.tryParse(url);
    if (uri == null || !isAllowedLink(uri)) return false;
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  },
);

/// Plain http is for a local backend only, never in a release build.
bool isAllowedLink(Uri uri, {bool releaseMode = kReleaseMode}) =>
    switch (uri.scheme) {
      'https' || 'upi' || 'tel' => true,
      'http' => !releaseMode,
      _ => false,
    };
