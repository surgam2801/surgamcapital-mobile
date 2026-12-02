import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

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
      textTheme: GoogleFonts.interTextTheme()
          .apply(
            bodyColor: AppColors.primaryText,
            displayColor: AppColors.primaryText,
          )
          .copyWith(
            headlineLarge: GoogleFonts.inter(
              fontSize: 36,
              height: 1.15,
              fontWeight: FontWeight.w700,
              color: AppColors.navy,
            ),
            headlineMedium: GoogleFonts.inter(
              fontSize: 30,
              height: 1.2,
              fontWeight: FontWeight.w700,
              color: AppColors.navy,
            ),
            headlineSmall: GoogleFonts.inter(
              fontSize: 24,
              height: 1.25,
              fontWeight: FontWeight.w700,
              color: AppColors.navy,
            ),
            titleLarge: GoogleFonts.inter(
              fontSize: 20,
              height: 1.3,
              fontWeight: FontWeight.w600,
              color: AppColors.navy,
            ),
            titleMedium: GoogleFonts.inter(
              fontSize: 16,
              height: 1.4,
              fontWeight: FontWeight.w600,
              color: AppColors.navy,
            ),
            titleSmall: GoogleFonts.inter(
              fontSize: 14,
              height: 1.35,
              fontWeight: FontWeight.w600,
              color: AppColors.navy,
            ),
            bodyLarge: GoogleFonts.inter(
              fontSize: 16,
              height: 1.55,
              color: AppColors.primaryText,
            ),
            bodyMedium: GoogleFonts.inter(
              fontSize: 14,
              height: 1.5,
              color: AppColors.primaryText,
            ),
            bodySmall: GoogleFonts.inter(
              fontSize: 12,
              height: 1.45,
              color: AppColors.secondaryText,
            ),
            labelLarge: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.primaryText,
            ),
            labelMedium: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.primaryText,
            ),
            labelSmall: GoogleFonts.inter(
              fontSize: 12,
              height: 1.35,
              fontWeight: FontWeight.w500,
              color: AppColors.secondaryText,
            ),
          ),
    );

    return base.copyWith(
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.primaryText,
        elevation: 0,
        centerTitle: false,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: GoogleFonts.inter(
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
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.blue, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.error, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.blue,
          foregroundColor: AppColors.onBlue,
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.blue,
          foregroundColor: AppColors.onBlue,
          minimumSize: const Size.fromHeight(48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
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
          minimumSize: const Size(44, 44),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.navy,
          minimumSize: const Size.fromHeight(48),
          side: BorderSide(color: AppColors.border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.blue,
          textStyle: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: AppColors.border),
        ),
        labelTextStyle: WidgetStatePropertyAll(
          GoogleFonts.inter(fontSize: 14, color: AppColors.primaryText),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.hero,
        contentTextStyle: GoogleFonts.inter(fontSize: 14, color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        side: BorderSide(color: AppColors.border),
        labelStyle: GoogleFonts.inter(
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
          (states) => GoogleFonts.inter(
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
        selectedLabelTextStyle: GoogleFonts.inter(
          color: AppColors.navy,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelTextStyle: GoogleFonts.inter(
          color: AppColors.secondaryText,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surface,
        titleTextStyle: base.textTheme.titleLarge,
        contentTextStyle: base.textTheme.bodyMedium,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: AppColors.surface,
        showDragHandle: true,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      ),
    );
  }
}
