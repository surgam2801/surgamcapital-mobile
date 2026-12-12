import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:surgam_capital/core/theme/app_colors.dart';
import 'package:surgam_capital/core/theme/app_theme.dart';
import 'package:surgam_capital/core/theme/app_tokens.dart';

void main() {
  test('shared text roles follow the Goals-page typography palette', () {
    final theme = AppTheme.current;
    final textTheme = theme.textTheme;

    expect(textTheme.titleSmall?.fontSize, 14);
    expect(textTheme.labelLarge?.fontSize, 14);
    expect(textTheme.labelMedium?.fontSize, 12);
    expect(textTheme.labelSmall?.fontSize, 12);
    expect(textTheme.titleSmall?.fontFamily, startsWith('Inter'));
    expect(textTheme.bodyMedium?.fontFamily, startsWith('Inter'));
    expect(textTheme.headlineSmall?.color, AppColors.navy);
    expect(textTheme.bodyMedium?.color, AppColors.primaryText);
    expect(textTheme.bodySmall?.color, AppColors.secondaryText);
  });

  test('text falls back to Devanagari and figures are tabular', () {
    final textTheme = AppTheme.current.textTheme;
    for (final style in [
      textTheme.headlineLarge,
      textTheme.titleMedium,
      textTheme.bodyMedium,
      textTheme.bodySmall,
      textTheme.labelSmall,
    ]) {
      expect(style?.fontFamilyFallback, isNotEmpty);
      expect(style?.fontFamilyFallback?.first, contains('NotoSansDevanagari'));
    }
    for (final style in [
      textTheme.titleLarge,
      textTheme.titleMedium,
      textTheme.headlineSmall,
      textTheme.labelLarge,
      textTheme.bodyMedium,
    ]) {
      expect(style?.fontFeatures, contains(const FontFeature.tabularFigures()));
    }
    expect(textTheme.headlineLarge?.letterSpacing, -0.8);
    expect(textTheme.labelSmall?.letterSpacing, 0.1);
  });

  test('primary buttons share one shape and size', () {
    final theme = AppTheme.current;
    final filled = theme.filledButtonTheme.style!;
    final elevated = theme.elevatedButtonTheme.style!;
    for (final style in [filled, elevated]) {
      expect(
        style.shape?.resolve({}),
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
      );
      expect(style.minimumSize?.resolve({})?.height, 48);
    }
    expect(
      theme.iconButtonTheme.style!.minimumSize?.resolve({}),
      const Size(48, 48),
    );
  });

  test('mobile text theme reduces headings and tightens line spacing', () {
    const baseline = TextTheme(
      headlineLarge: TextStyle(fontSize: 36),
      headlineMedium: TextStyle(fontSize: 30),
      headlineSmall: TextStyle(fontSize: 24),
      titleLarge: TextStyle(fontSize: 20),
      titleMedium: TextStyle(fontSize: 16),
      bodyLarge: TextStyle(fontSize: 16, height: 1.55),
      bodyMedium: TextStyle(fontSize: 14, height: 1.5),
      bodySmall: TextStyle(fontSize: 12, height: 1.45),
    );
    final theme = AppTheme.textThemeForWidth(599, baseline);

    expect(theme.headlineLarge?.fontSize, 30);
    expect(theme.headlineMedium?.fontSize, 26);
    expect(theme.headlineSmall?.fontSize, 22);
    expect(theme.titleLarge?.fontSize, 18);
    expect(theme.titleMedium?.fontSize, 15);
    expect(theme.bodyLarge?.fontSize, 15);
    expect(theme.bodyMedium?.fontSize, 14);
    expect(theme.bodySmall?.fontSize, 12);
    expect(theme.bodyLarge?.height, 1.4);
    expect(theme.bodyMedium?.height, 1.4);
    expect(theme.bodySmall?.height, 1.35);
  });

  test('tablet and desktop typography stays unchanged from 600 dp', () {
    const baseline = TextTheme(headlineLarge: TextStyle(fontSize: 36));

    for (final width in [600.0, 900.0]) {
      expect(AppTheme.isMobileWidth(width), isFalse);
      expect(AppTheme.textThemeForWidth(width, baseline), same(baseline));
    }
    expect(AppTheme.isMobileWidth(599), isTrue);
  });

  testWidgets('mobile typography keeps system text scaling', (tester) async {
    const baseline = TextTheme(bodyLarge: TextStyle(fontSize: 16));
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: const MediaQueryData(
            size: Size(390, 844),
            textScaler: TextScaler.linear(1.3),
          ),
          child: Theme(
            data: ThemeData(
              textTheme: AppTheme.textThemeForWidth(390, baseline),
            ),
            child: Builder(
              builder: (context) => Text(
                'Readable body text',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
          ),
        ),
      ),
    );

    expect(
      MediaQuery.textScalerOf(
        tester.element(find.text('Readable body text')),
      ).scale(15),
      19.5,
    );
  });
}
