import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_localizations.dart';

export 'app_localizations.dart';

/// App languages: code, name in that language, name in English.
const appLanguages = [
  ('en', 'English', ''),
  ('hi', 'हिन्दी', 'Hindi'),
  ('mr', 'मराठी', 'Marathi'),
];

extension AppL10n on BuildContext {
  /// Translated strings for the current language (English as a fallback).
  AppLocalizations get l10n =>
      AppLocalizations.of(this) ?? lookupAppLocalizations(const Locale('en'));
}

/// The chosen app language, remembered on the device.
final localeProvider = NotifierProvider<LocaleController, Locale>(
  LocaleController.new,
);

class LocaleController extends Notifier<Locale> {
  static const _key = 'app_language';

  @override
  Locale build() {
    _restore();
    return const Locale('en');
  }

  Future<void> _restore() async {
    try {
      final code = (await SharedPreferences.getInstance()).getString(_key);
      if (ref.mounted && code != null && code != state.languageCode) {
        state = Locale(code);
      }
    } catch (_) {
      // No saved choice (or storage unavailable): stay in English.
    }
  }

  Future<void> select(String code) async {
    state = Locale(code);
    try {
      await (await SharedPreferences.getInstance()).setString(_key, code);
    } catch (_) {
      // The choice still applies for this session.
    }
  }
}
