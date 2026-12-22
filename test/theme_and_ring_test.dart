import 'package:dalin/main.dart';
import 'package:dalin/streak/theme_prefs.dart';
import 'package:dalin/theme/app_theme.dart';
import 'package:dalin/widgets/animated_calorie_ring.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppTheme AMOLED Dark & Warm Light', () {
    test('ThemePrefs defaults to Warm Light mode and DalinColors switches reactively', () {
      final prefs = ThemePrefs();
      expect(prefs.themeMode, ThemeMode.light);

      DalinColors.apply(isDark: true);
      expect(DalinColors.bg, const Color(0xFF000000));
      expect(DalinColors.surface, const Color(0xFF0E100F));

      DalinColors.apply(isDark: false);
      expect(DalinColors.bg, const Color(0xFFFAF6F0));
      expect(DalinColors.surface, const Color(0xFFFFFFFF));
    });

    test('AMOLED dark mode uses pure #000000 background and warm sunset accent', () {
      final dark = AppTheme.amoledDark(isArabic: true);
      expect(dark.brightness, Brightness.dark);
      expect(dark.scaffoldBackgroundColor, const Color(0xFF000000));
      expect(dark.colorScheme.primary, const Color(0xFFFF7A45));
      expect(dark.colorScheme.secondary, const Color(0xFF22C58B));
      final ext = dark.extension<DalinThemeTokens>();
      expect(ext, isNotNull);
      expect(ext!.bg, const Color(0xFF000000));
      expect(ext.isDark, isTrue);
    });

    test('Warm light mode uses #FAF6F0 warm cream background and #FF6B35 accent', () {
      final light = AppTheme.warmLight(isArabic: false);
      expect(light.brightness, Brightness.light);
      expect(light.scaffoldBackgroundColor, const Color(0xFFFAF6F0));
      expect(light.colorScheme.primary, const Color(0xFFFF6B35));
      expect(light.colorScheme.secondary, const Color(0xFF10B981));
      final ext = light.extension<DalinThemeTokens>();
      expect(ext, isNotNull);
      expect(ext!.bg, const Color(0xFFFAF6F0));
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
