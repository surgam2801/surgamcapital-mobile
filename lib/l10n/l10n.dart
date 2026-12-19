import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../features/profile/data/profile_repository.dart';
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

/// The language shown now, and the investor's preferred language besides
/// English (offered next to EN in the quick toggle).
class AppLanguage {
  const AppLanguage({required this.current, required this.preferred});

  final String current;
  final String preferred;

  Locale get locale => Locale(current);
}

final languageProvider = NotifierProvider<LanguageController, AppLanguage>(
  LanguageController.new,
);

/// Current locale, for MaterialApp.
final localeProvider = Provider<Locale>(
  (ref) => ref.watch(languageProvider).locale,
);

/// Remembers the language choice on the device, and on the investor's
/// account when signed in.
class LanguageController extends Notifier<AppLanguage> {
  static const _currentKey = 'app_language';
  static const _preferredKey = 'preferred_language';

  @override
  AppLanguage build() {
    _restore();
    return const AppLanguage(current: 'en', preferred: 'hi');
  }

  Future<void> _restore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!ref.mounted) return;
      state = AppLanguage(
        current: prefs.getString(_currentKey) ?? state.current,
        preferred: prefs.getString(_preferredKey) ?? state.preferred,
      );
    } catch (_) {
      // No saved choice (or storage unavailable): keep the defaults.
    }
  }

  /// Shows [code]; any language other than English becomes the preferred one.
  Future<void> select(String code) async {
    state = AppLanguage(
      current: code,
      preferred: code == 'en' ? state.preferred : code,
    );
    unawaited(sharePreferences(ref, language: code));
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_currentKey, state.current);
      await prefs.setString(_preferredKey, state.preferred);
    } catch (_) {
      // The choice still applies for this session.
    }
  }
}
