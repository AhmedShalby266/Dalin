import 'package:dalin/data/seed_data.dart';
import 'package:dalin/main.dart';
import 'package:dalin/screens/meals_screen.dart';
import 'package:dalin/state/app_state.dart';
import 'package:dalin/streak/theme_prefs.dart';
import 'package:dalin/theme/app_theme.dart';
import 'package:dalin/widgets/animated_calorie_ring.dart';
import 'package:dalin/widgets/dalin_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppTheme Deep Teal Dark & Warm Light (WCAG AA)', () {
    test('ThemePrefs defaults to Warm Light mode and DalinColors switches reactively', () {
      final prefs = ThemePrefs();
      expect(prefs.themeMode, ThemeMode.light);

      DalinColors.apply(isDark: true);
      expect(DalinColors.bg, const Color(0xFF0A1A1F));
      expect(DalinColors.surface, const Color(0xFF0D2A31));
      expect(DalinColors.surfaceElevated, const Color(0xFF10292F));
      expect(DalinColors.border, const Color(0xFF2C4B52));
      expect(DalinColors.textPrimary, const Color(0xFFF2F7F7));
      expect(DalinColors.textSecondary, const Color(0xFF9FC0C4));
      expect(DalinColors.emerald, const Color(0xFF7CC84A));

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

    test('Deep Teal dark mode uses #0A1A1F bg, #0D2A31 cards, #7CC84A accent, #F5B82E gold', () {
      final dark = AppTheme.amoledDark(isArabic: true);
      expect(dark.brightness, Brightness.dark);
      expect(dark.scaffoldBackgroundColor, const Color(0xFF0A1A1F));
      expect(dark.colorScheme.primary, const Color(0xFF7CC84A));
      expect(dark.colorScheme.secondary, const Color(0xFF7CC84A));
      expect(dark.colorScheme.tertiary, const Color(0xFFF5B82E));
      expect(dark.snackBarTheme.backgroundColor, const Color(0xFF10292F));
      expect(dark.snackBarTheme.actionTextColor, const Color(0xFF60A5FA));
      final ext = dark.extension<DalinThemeTokens>();
      expect(ext, isNotNull);
      expect(ext!.bg, const Color(0xFF0A1A1F));
      expect(ext.surface, const Color(0xFF0D2A31));
      expect(ext.border, const Color(0xFF2C4B52));
      expect(ext.isDark, isTrue);
    });

    test('Warm light mode uses #FAF7F2 beige, #047857 emerald, and #F3EDE4/#1D4ED8 SnackBar', () {
      final light = AppTheme.warmLight(isArabic: true);
      expect(light.brightness, Brightness.light);
      expect(light.scaffoldBackgroundColor, const Color(0xFFFAF7F2));
      expect(light.colorScheme.primary, const Color(0xFF047857));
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
      expect(ext.amber, const Color(0xFFB45309));
      expect(ext.isDark, isFalse);
    });

    testWidgets('DalinPillSwitch toggles state cleanly on tap', (tester) async {
      var value = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.amoledDark(isArabic: true),
          home: StatefulBuilder(
            builder: (context, setState) => Scaffold(
              body: Center(
                child: DalinPillSwitch(
                  value: value,
                  onChanged: (v) => setState(() => value = v),
                ),
              ),
            ),
          ),
        ),
      );
      expect(value, isFalse);
      await tester.tap(find.byType(DalinPillSwitch));
      await tester.pumpAndSettle();
      expect(value, isTrue);
    });
  });

  group('AnimatedCalorieRingCard widget', () {
    testWidgets('renders consumed, remaining calories, and 3 macro targets in Deep Teal Dark on 320px width without overflow',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.amoledDark(isArabic: true),
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 320,
                child: Directionality(
                  textDirection: TextDirection.rtl,
                  child: AnimatedCalorieRingCard(
                    consumedCalories: 1350,
                    targetCalories: 2150,
                    proteinGrams: 120,
                    proteinTarget: 120,
                    carbsGrams: 185,
                    carbsTarget: 200,
                    fatGrams: 55,
                    fatTarget: 60,
                    ar: true,
                    onAddFood: () {},
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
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

  group('Live Light <-> Dark switching in IndexedStack', () {
    testWidgets('const MealsScreen rebuilds immediately with new colors on theme toggle',
        (tester) async {
      final journey = defaultAhmedJourney();
      final appState = AppState(
        journeys: [journey],
        selectedJourneyId: journey.id,
        language: 'ar',
        onboardingCompleted: true,
      );
      final mode = ValueNotifier<ThemeMode>(ThemeMode.light);

      await tester.pumpWidget(
        AppStateScope(
          state: appState,
          child: ValueListenableBuilder<ThemeMode>(
            valueListenable: mode,
            builder: (context, themeMode, _) {
              DalinColors.apply(isDark: themeMode == ThemeMode.dark);
              return MaterialApp(
                theme: AppTheme.warmLight(isArabic: true),
                darkTheme: AppTheme.amoledDark(isArabic: true),
                themeMode: themeMode,
                themeAnimationDuration: Duration.zero,
                home: const Scaffold(
                  body: IndexedStack(
                    index: 0,
                    children: [MealsScreen()],
                  ),
                ),
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Light mode: Meals heading should be Warm Light #111827
      final lightTitle = tester.widget<Text>(find.text('الوجبات'));
      expect(lightTitle.style?.color, const Color(0xFF111827));

      // Switch to Deep Teal Dark mode
      mode.value = ThemeMode.dark;
      await tester.pumpAndSettle();

      final darkTitle = tester.widget<Text>(find.text('الوجبات'));
      expect(darkTitle.style?.color, const Color(0xFFF2F7F7));

      // Switch back to Warm Light mode
      mode.value = ThemeMode.light;
      await tester.pumpAndSettle();

      final restoredTitle = tester.widget<Text>(find.text('الوجبات'));
      expect(restoredTitle.style?.color, const Color(0xFF111827));

      mode.dispose();
    });
  });
}
