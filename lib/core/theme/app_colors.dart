import 'package:flutter/material.dart';

/// Colours of one app theme. Names describe the role, so in Dark "navy" is
/// the (light) heading ink and "blue" the main action colour.
class AppPalette {
  const AppPalette({
    required this.brightness,
    required this.navy,
    required this.blue,
    required this.onBlue,
    required this.teal,
    required this.background,
    required this.surface,
    required this.surfaceRaised,
    required this.inputFill,
    required this.track,
    required this.primaryText,
    required this.secondaryText,
    required this.success,
    required this.warning,
    required this.warningSurface,
    required this.warningBorder,
    required this.error,
    required this.info,
    required this.border,
    required this.hero,
    required this.heroGradient,
    required this.heroMuted,
    required this.heroAccent,
    required this.assistantGradient,
    required this.onAssistant,
  });

  final Brightness brightness;
  final Color navy;
  final Color blue;
  final Color onBlue;
  final Color teal;
  final Color background;
  final Color surface;
  final Color surfaceRaised;
  final Color inputFill;
  final Color track;
  final Color primaryText;
  final Color secondaryText;
  final Color success;
  final Color warning;
  final Color warningSurface;
  final Color warningBorder;
  final Color error;
  final Color info;
  final Color border;

  /// Dark feature panels (white text on top), in every theme.
  final Color hero;
  final List<Color> heroGradient;
  final Color heroMuted;
  final Color heroAccent;

  /// Sakhi's warm saffron launcher and avatar, with dark ink on top.
  final List<Color> assistantGradient;
  final Color onAssistant;

  /// Returns and gains; kept apart from the action colour [blue].
  Color get gain => success;

  /// Losses and negative returns.
  Color get loss => error;

  static const light = AppPalette(
    brightness: Brightness.light,
    navy: Color(0xFF142B45),
    blue: Color(0xFF0E7C72),
    onBlue: Colors.white,
    teal: Color(0xFF2A9A8E),
    background: Color(0xFFF5F7FA),
    surface: Colors.white,
    surfaceRaised: Color(0xFFEEF6F5),
    inputFill: Color(0xFFF8FAFB),
    track: Color(0xFFE0ECEA),
    primaryText: Color(0xFF1E2E3D),
    secondaryText: Color(0xFF5E6E7C),
    success: Color(0xFF157A4A),
    warning: Color(0xFF8A5406),
    warningSurface: Color(0xFFFFF4DF),
    warningBorder: Color(0xFFF0D89C),
    error: Color(0xFFB63A3A),
    info: Color(0xFF416887),
    border: Color(0xFFE0E7E8),
    hero: Color(0xFF142B45),
    heroGradient: [Color(0xFF0E7C72), Color(0xFF0A6A62)],
    heroMuted: Color(0xFFEEF3F7),
    heroAccent: Color(0xFFB5D9CE),
    assistantGradient: [Color(0xFFFFC24D), Color(0xFFFF8A4C)],
    onAssistant: Color(0xFF3A1E00),
  );

  static const dark = AppPalette(
    brightness: Brightness.dark,
    navy: Color(0xFFEEF3F6),
    blue: Color(0xFF3FBFB0),
    onBlue: Color(0xFF041F1C),
    teal: Color(0xFF5CC4B6),
    background: Color(0xFF0F1720),
    surface: Color(0xFF17222D),
    surfaceRaised: Color(0xFF1E2B37),
    inputFill: Color(0xFF1B2732),
    track: Color(0xFF24323F),
    primaryText: Color(0xFFD9E2E8),
    secondaryText: Color(0xFF93A4B3),
    success: Color(0xFF4CC38A),
    warning: Color(0xFFE6A94A),
    warningSurface: Color(0xFF2E2614),
    warningBorder: Color(0xFF5A4720),
    error: Color(0xFFF07A7A),
    info: Color(0xFF8FB3D1),
    border: Color(0xFF263443),
    hero: Color(0xFF223A50),
    heroGradient: [Color(0xFF125E54), Color(0xFF0B3B37)],
    heroMuted: Color(0xFFC9D6E0),
    heroAccent: Color(0xFF9FD8C6),
    assistantGradient: [Color(0xFFFFC24D), Color(0xFFFF8A4C)],
    onAssistant: Color(0xFF3A1E00),
  );

  static const rose = AppPalette(
    brightness: Brightness.light,
    navy: Color(0xFF4A1D3F),
    blue: Color(0xFFA3164F),
    onBlue: Colors.white,
    teal: Color(0xFF8E3BB5),
    background: Color(0xFFFFF6F9),
    surface: Colors.white,
    surfaceRaised: Color(0xFFFDEEF3),
    inputFill: Color(0xFFFFFAFC),
    track: Color(0xFFF6E1EA),
    primaryText: Color(0xFF3A2433),
    secondaryText: Color(0xFF7D6573),
    success: Color(0xFF1A7A50),
    warning: Color(0xFF8A5406),
    warningSurface: Color(0xFFFFF4DF),
    warningBorder: Color(0xFFF0D89C),
    error: Color(0xFFB63A3A),
    info: Color(0xFF6B4C8A),
    border: Color(0xFFF3DCE5),
    hero: Color(0xFF5B1F4F),
    heroGradient: [Color(0xFF7A2259), Color(0xFF5B1F4F)],
    heroMuted: Color(0xFFF6DDEA),
    heroAccent: Color(0xFFFFC2DA),
    assistantGradient: [Color(0xFFFFC27A), Color(0xFFF28A6B)],
    onAssistant: Color(0xFF3A1400),
  );
}

/// The active theme's colours. [AppThemeChoice] switches them and rebuilds
/// the app, so widgets read them like constants.
class AppColors {
  static AppPalette palette = AppPalette.light;

  static Color get navy => palette.navy;
  static Color get blue => palette.blue;
  static Color get onBlue => palette.onBlue;
  static Color get teal => palette.teal;
  static Color get background => palette.background;
  static Color get surface => palette.surface;
  static Color get surfaceRaised => palette.surfaceRaised;
  static Color get inputFill => palette.inputFill;
  static Color get track => palette.track;
  static Color get primaryText => palette.primaryText;
  static Color get secondaryText => palette.secondaryText;
  static Color get success => palette.success;
  static Color get gain => palette.gain;
  static Color get loss => palette.loss;
  static List<Color> get assistantGradient => palette.assistantGradient;
  static Color get onAssistant => palette.onAssistant;
  static Color get warning => palette.warning;
  static Color get warningSurface => palette.warningSurface;
  static Color get warningBorder => palette.warningBorder;
  static Color get error => palette.error;
  static Color get info => palette.info;
  static Color get border => palette.border;
  static Color get hero => palette.hero;
  static List<Color> get heroGradient => palette.heroGradient;
  static Color get heroMuted => palette.heroMuted;
  static Color get heroAccent => palette.heroAccent;
}
