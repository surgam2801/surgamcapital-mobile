import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';
import 'app_tokens.dart';

/// Inter has no Devanagari glyphs, and Hindi and Marathi ship, so every
/// style falls back to Noto Sans Devanagari.
List<String> get _devanagariFallback => [
  GoogleFonts.notoSansDevanagari().fontFamily!,
];

const _tabular = [FontFeature.tabularFigures()];

/// Inter with the Devanagari fallback. Weights are capped at w700.
TextStyle _inter({
  double? fontSize,
  double? height,
  FontWeight? fontWeight,
  Color? color,
  double? letterSpacing,
  bool tabular = false,
}) =>
    GoogleFonts.inter(
      fontSize: fontSize,
      height: height,
      fontWeight: fontWeight,
      color: color,
      letterSpacing: letterSpacing,
    ).copyWith(
      fontFamilyFallback: _devanagariFallback,
      fontFeatures: tabular ? _tabular : null,
    );

TextStyle? _withFallback(TextStyle? style) =>
    style?.copyWith(fontFamilyFallback: _devanagariFallback);

class AppTheme {
  static const mobileBreakpoint = 600.0;
  static final _themes = <AppPalette, ThemeData>{};

  static bool isMobileWidth(double width) => width < mobileBreakpoint;

  static TextTheme textThemeForWidth(double width, TextTheme textTheme) =>
      isMobileWidth(width) ? compactTextTheme(textTheme) : textTheme;

  static TextTheme compactTextTheme(TextTheme textTheme) => textTheme.copyWith(
    headlineLarge: textTheme.headlineLarge?.copyWith(fontSize: 30, height: 1.1),
    headlineMedium: textTheme.headlineMedium?.copyWith(
      fontSize: 26,
      height: 1.15,
    ),
    headlineSmall: textTheme.headlineSmall?.copyWith(fontSize: 22, height: 1.2),
    titleLarge: textTheme.titleLarge?.copyWith(fontSize: 18, height: 1.25),
    titleMedium: textTheme.titleMedium?.copyWith(fontSize: 15, height: 1.35),
    bodyLarge: textTheme.bodyLarge?.copyWith(fontSize: 15, height: 1.4),
    bodyMedium: textTheme.bodyMedium?.copyWith(height: 1.4),
    bodySmall: textTheme.bodySmall?.copyWith(height: 1.35),
  );

  static ThemeData forWidth(double width) {
    final theme = current;
    if (!isMobileWidth(width)) return theme;

    return theme.copyWith(
      textTheme: textThemeForWidth(width, theme.textTheme),
      inputDecorationTheme: theme.inputDecorationTheme.copyWith(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
      ),
      listTileTheme: theme.listTileTheme.copyWith(minVerticalPadding: 8),
    );
  }

  /// Theme for the active palette ([AppColors.palette]).
  static ThemeData get current =>
      _themes.putIfAbsent(AppColors.palette, _create);

  static bool get _isApple =>
      defaultTargetPlatform == TargetPlatform.iOS ||
      defaultTargetPlatform == TargetPlatform.macOS;

  static TextTheme _fallbackTextTheme(TextTheme t) => t.copyWith(
    displayLarge: _withFallback(t.displayLarge),
    displayMedium: _withFallback(t.displayMedium),
    displaySmall: _withFallback(t.displaySmall),
    headlineLarge: _withFallback(t.headlineLarge),
    headlineMedium: _withFallback(t.headlineMedium),
    headlineSmall: _withFallback(t.headlineSmall),
    titleLarge: _withFallback(t.titleLarge),
    titleMedium: _withFallback(t.titleMedium),
    titleSmall: _withFallback(t.titleSmall),
    bodyLarge: _withFallback(t.bodyLarge),
    bodyMedium: _withFallback(t.bodyMedium),
    bodySmall: _withFallback(t.bodySmall),
    labelLarge: _withFallback(t.labelLarge),
    labelMedium: _withFallback(t.labelMedium),
    labelSmall: _withFallback(t.labelSmall),
  );

  static ThemeData _create() {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        brightness: AppColors.palette.brightness,
        seedColor: AppColors.navy,
        primary: AppColors.blue,
        onPrimary: AppColors.onBlue,
        secondary: AppColors.teal,
        surface: AppColors.surface,
        onSurface: AppColors.primaryText,
        error: AppColors.error,
      ),
      scaffoldBackgroundColor: AppColors.background,
      textTheme: _fallbackTextTheme(
        GoogleFonts.interTextTheme()
            .apply(
              bodyColor: AppColors.primaryText,
              displayColor: AppColors.primaryText,
            )
            .copyWith(
              headlineLarge: _inter(
                fontSize: 36,
                height: 1.15,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.8,
                color: AppColors.navy,
              ),
              headlineMedium: _inter(
                fontSize: 30,
                height: 1.2,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.6,
                color: AppColors.navy,
                tabular: true,
              ),
              headlineSmall: _inter(
                fontSize: 24,
                height: 1.25,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.4,
                color: AppColors.navy,
                tabular: true,
              ),
              titleLarge: _inter(
                fontSize: 20,
                height: 1.3,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.2,
                color: AppColors.navy,
                tabular: true,
              ),
              titleMedium: _inter(
                fontSize: 16,
                height: 1.4,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.1,
                color: AppColors.navy,
                tabular: true,
              ),
              titleSmall: _inter(
                fontSize: 14,
                height: 1.35,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.1,
                color: AppColors.navy,
              ),
              bodyLarge: _inter(
                fontSize: 16,
                height: 1.55,
                color: AppColors.primaryText,
              ),
              bodyMedium: _inter(
                fontSize: 14,
                height: 1.5,
                color: AppColors.primaryText,
                tabular: true,
              ),
              bodySmall: _inter(
                fontSize: 12,
                height: 1.45,
                color: AppColors.secondaryText,
              ),
              labelLarge: _inter(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.primaryText,
                tabular: true,
              ),
              labelMedium: _inter(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.primaryText,
              ),
              labelSmall: _inter(
                fontSize: 12,
                height: 1.35,
                fontWeight: FontWeight.w500,
                letterSpacing: 0.1,
                color: AppColors.secondaryText,
              ),
            ),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
        },
      ),
      splashFactory: _isApple
          ? NoSplash.splashFactory
          : InkSparkle.splashFactory,
    );

    return base.copyWith(
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.primaryText,
        elevation: 0,
        centerTitle: false,
        scrolledUnderElevation: 0.5,
        shadowColor: AppPalette.light.navy.withValues(alpha: .12),
        surfaceTintColor: Colors.transparent,
        systemOverlayStyle: AppColors.palette.brightness == Brightness.dark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
        titleTextStyle: _inter(
          color: AppColors.navy,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.inputFill,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: AppColors.blue, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: AppColors.error, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.blue,
          foregroundColor: AppColors.onBlue,
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          textStyle: _inter(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.blue,
          foregroundColor: AppColors.onBlue,
          minimumSize: const Size.fromHeight(48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          textStyle: _inter(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: AppColors.blue,
        contentPadding: EdgeInsets.symmetric(horizontal: 16),
        minVerticalPadding: 12,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: AppColors.blue,
        linearTrackColor: AppColors.track,
        circularTrackColor: AppColors.track,
        linearMinHeight: 6,
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: AppColors.navy,
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.navy,
          minimumSize: const Size.fromHeight(48),
          side: BorderSide(color: AppColors.border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          textStyle: _inter(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.blue,
          textStyle: _inter(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          side: BorderSide(color: AppColors.border),
        ),
        labelTextStyle: WidgetStatePropertyAll(
          _inter(fontSize: 14, color: AppColors.primaryText),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.hero,
        contentTextStyle: _inter(fontSize: 14, color: Colors.white),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: BorderSide(color: AppColors.border),
        ),
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
      ),
      dividerTheme: DividerThemeData(
        color: AppColors.border,
        thickness: 1,
        space: 1,
      ),
      chipTheme: base.chipTheme.copyWith(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        side: BorderSide(color: AppColors.border),
        labelStyle: _inter(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppColors.navy,
        ),
        selectedColor: AppColors.blue.withValues(alpha: .1),
        showCheckmark: false,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.surface,
        indicatorColor: AppColors.blue.withValues(alpha: .12),
        elevation: 0,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => _inter(
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w600
                : FontWeight.w500,
          ),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: AppColors.surface,
        indicatorColor: AppColors.blue.withValues(alpha: .12),
        selectedIconTheme: IconThemeData(color: AppColors.blue),
        unselectedIconTheme: IconThemeData(color: AppColors.secondaryText),
        selectedLabelTextStyle: _inter(
          color: AppColors.navy,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelTextStyle: _inter(color: AppColors.secondaryText),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surface,
        titleTextStyle: base.textTheme.titleLarge,
        contentTextStyle: base.textTheme.bodyMedium,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: AppColors.surface,
        showDragHandle: true,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.lg),
          ),
        ),
      ),
    );
  }
}
