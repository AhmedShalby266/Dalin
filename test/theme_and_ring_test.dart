import 'package:dalin/main.dart';
import 'package:dalin/streak/theme_prefs.dart';
import 'package:dalin/theme/app_theme.dart';
import 'package:dalin/widgets/animated_calorie_ring.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppTheme AMOLED Dark & Warm Light (WCAG AA)', () {
    test('ThemePrefs defaults to Warm Light mode and DalinColors switches reactively', () {
      final prefs = ThemePrefs();
      expect(prefs.themeMode, ThemeMode.light);

      DalinColors.apply(isDark: true);
      expect(DalinColors.bg, const Color(0xFF000000));
      expect(DalinColors.surface, const Color(0xFF0E100F));

      DalinColors.apply(isDark: false);
      expect(DalinColors.bg, const Color(0xFFFAF7F2));
      expect(DalinColors.surface, const Color(0xFFFFFFFF));
      expect(DalinColors.border, const Color(0xFFE5DED3));
      expect(DalinColors.inputFill, const Color(0xFFF3F4F6));
      expect(DalinColors.inputBorder, const Color(0xFFD1D5DB));
      expect(DalinColors.focusBorder, const Color(0xFF059669));
      expect(DalinColors.emerald, const Color(0xFF047857));
      expect(DalinColors.emeraldSoft, const Color(0xFFECFDF5));
      expect(DalinColors.textPrimary, const Color(0xFF111827));
      expect(DalinColors.textSecondary, const Color(0xFF374151));
      expect(DalinColors.textMuted, const Color(0xFF6B7280));
    });

    test('AMOLED dark mode uses pure #000000 background and accessible dark SnackBar', () {
      final dark = AppTheme.amoledDark(isArabic: true);
      expect(dark.brightness, Brightness.dark);
      expect(dark.scaffoldBackgroundColor, const Color(0xFF000000));
      expect(dark.colorScheme.primary, const Color(0xFFFF7A45));
      expect(dark.colorScheme.secondary, const Color(0xFF22C58B));
      expect(dark.snackBarTheme.backgroundColor, const Color(0xFF1F2937));
      expect(dark.snackBarTheme.actionTextColor, const Color(0xFF60A5FA));
      final ext = dark.extension<DalinThemeTokens>();
      expect(ext, isNotNull);
      expect(ext!.bg, const Color(0xFF000000));
      expect(ext.isDark, isTrue);
    });

    test('Warm light mode uses #FAF7F2 beige, #047857 emerald, and #F3EDE4/#1D4ED8 SnackBar', () {
      final light = AppTheme.warmLight(isArabic: true);
      expect(light.brightness, Brightness.light);
      expect(light.scaffoldBackgroundColor, const Color(0xFFFAF7F2));
      expect(light.colorScheme.secondary, const Color(0xFF047857));
      expect(light.inputDecorationTheme.fillColor, const Color(0xFFF3F4F6));
      expect(light.snackBarTheme.backgroundColor, const Color(0xFFF3EDE4));
      expect(light.snackBarTheme.actionTextColor, const Color(0xFF1D4ED8));
      expect(light.snackBarTheme.contentTextStyle?.color, const Color(0xFF111827));
      final ext = light.extension<DalinThemeTokens>();
      expect(ext, isNotNull);
      expect(ext!.bg, const Color(0xFFFAF7F2));
      expect(ext.surface, const Color(0xFFFFFFFF));
      expect(ext.border, const Color(0xFFE5DED3));
      expect(ext.emeraldSoft, const Color(0xFFECFDF5));
      expect(ext.focusBorder, const Color(0xFF059669));
      expect(ext.isDark, isFalse);
    });
  });

  group('AnimatedCalorieRingCard widget', () {
    testWidgets('renders consumed, remaining calories, and 3 macro targets in AMOLED Dark',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.amoledDark(isArabic: true),
          home: const Scaffold(
            body: Directionality(
              textDirection: TextDirection.rtl,
              child: AnimatedCalorieRingCard(
                consumedCalories: 1350,
                targetCalories: 2150,
                proteinGrams: 92,
                proteinTarget: 120,
                carbsGrams: 110,
                carbsTarget: 200,
                fatGrams: 38,
                fatTarget: 60,
                ar: true,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('1350'), findsOneWidget);
      expect(find.text('800'), findsOneWidget); // remaining 2150 - 1350
      expect(find.text('سعرة متبقية'), findsOneWidget);
      expect(find.text('بروتين'), findsOneWidget);
      expect(find.text('كارب'), findsOneWidget);
      expect(find.text('دهون'), findsOneWidget);
    });

    testWidgets('shows over-goal indicator when calories exceed target in Warm Light',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.warmLight(isArabic: false),
          home: const Scaffold(
            body: AnimatedCalorieRingCard(
              consumedCalories: 2300,
              targetCalories: 2000,
              proteinGrams: 130,
              proteinTarget: 120,
              carbsGrams: 220,
              carbsTarget: 200,
              fatGrams: 65,
              fatTarget: 60,
              ar: false,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('+300'), findsOneWidget);
      expect(find.text('over goal'), findsOneWidget);
    });
  });
}
