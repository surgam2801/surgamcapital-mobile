import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/profile/data/profile_repository.dart';
import 'app_colors.dart';

/// App themes an investor can pick in Profile → Appearance.
enum AppThemeChoice {
  light(AppPalette.light),
  dark(AppPalette.dark),
  rose(AppPalette.rose);

  const AppThemeChoice(this.palette);

  final AppPalette palette;
}

final themeProvider = NotifierProvider<ThemeController, AppThemeChoice>(
  ThemeController.new,
);

/// Remembers the theme choice on the device, and on the investor's account
/// when signed in.
class ThemeController extends Notifier<AppThemeChoice> {
  static const _key = 'app_theme';

  @override
  AppThemeChoice build() {
    _restore();
    return AppThemeChoice.light;
  }

  Future<void> _restore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!ref.mounted) return;
      final saved = prefs.getString(_key);
      state = AppThemeChoice.values.asNameMap()[saved] ?? state;
    } catch (_) {
      // No saved choice (or storage unavailable): keep Light.
    }
  }

  Future<void> select(AppThemeChoice choice) async {
    state = choice;
    unawaited(sharePreferences(ref, theme: choice.name));
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, choice.name);
    } catch (_) {
      // The choice still applies for this session.
    }
  }
}
