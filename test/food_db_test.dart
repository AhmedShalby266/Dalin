import 'package:dalin/data/seed_data.dart';
import 'package:dalin/features/food_db/data/egyptian_foods_data.dart';
import 'package:dalin/features/food_db/domain/food_item.dart';
import 'package:dalin/features/food_db/presentation/food_search_screen.dart';
import 'package:dalin/logic.dart';
import 'package:dalin/main.dart';
import 'package:dalin/models.dart';
import 'package:dalin/state/app_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Egyptian food database integrity', () {
    test('contains at least 55 unique Egyptian foods across all categories', () {
      expect(egyptianFoodsDatabase.length, greaterThanOrEqualTo(55));
      final ids = <String>{};
      final categories = <FoodCategory>{};
      for (final item in egyptianFoodsDatabase) {
        expect(ids.add(item.id), isTrue, reason: 'Duplicate id: ${item.id}');
        expect(item.nameAr.trim(), isNotEmpty);
        expect(item.nameEn.trim(), isNotEmpty);
        expect(item.caloriesPer100g, greaterThanOrEqualTo(0));
        expect(item.proteinPer100g, greaterThanOrEqualTo(0));
        expect(item.carbsPer100g, greaterThanOrEqualTo(0));
        expect(item.fatPer100g, greaterThanOrEqualTo(0));
        expect(item.servingGrams, greaterThan(0));
        categories.add(item.category);
      }
      expect(categories.length, FoodCategory.values.length);
    });
  });

  group('FoodNutritionCalculator', () {
    final foul = egyptianFoodsDatabase
        .firstWhere((e) => e.id == 'eg_foul_plain');
    final baladi = egyptianFoodsDatabase
        .firstWhere((e) => e.id == 'eg_baladi_bread');
    final chicken = egyptianFoodsDatabase
        .firstWhere((e) => e.id == 'eg_chicken_breast');

    test('computes exact macros per gram for everyday Egyptian portions', () {
      final foul150 = FoodNutritionCalculator.forGrams(foul, 150);
      expect(foul150.grams, 150);
      expect(foul150.calories, 165);
      expect(foul150.proteinGrams, 11);
      expect(foul150.carbsGrams, 29);
      expect(foul150.fatGrams, 1);

      final loaf90 = FoodNutritionCalculator.forGrams(baladi, 90);
      expect(loaf90.calories, (baladi.caloriesPer100g * 0.9).round());
      expect(loaf90.proteinGrams, (baladi.proteinPer100g * 0.9).round());
      expect(loaf90.carbsGrams, (baladi.carbsPer100g * 0.9).round());

      final breast150 = FoodNutritionCalculator.forGrams(chicken, 150);
      expect(breast150.proteinGrams, greaterThanOrEqualTo(45));
      expect(breast150.calories, greaterThan(200));
    });

    test('guards zero, negative, and non-finite gram inputs', () {
      for (final bad in [0.0, -50.0, double.nan, double.infinity]) {
        final r = FoodNutritionCalculator.forGrams(foul, bad);
        expect(r.grams, 0.0);
        expect(r.calories, 0);
        expect(r.proteinGrams, 0);
        expect(r.carbsGrams, 0);
        expect(r.fatGrams, 0);
      }
    });

    test('normalizes Arabic alef, taa marbuta, and diacritics in search', () {
      expect(
        FoodNutritionCalculator.normalizeQuery('  طَعْمِيَّة  '),
        'طعميه',
      );
      expect(
        FoodNutritionCalculator.normalizeQuery('أرز إسكندراني'),
        'ارز اسكندراني',
      );

      // Search with ه instead of ة matches طعمية and its alias فلافل.
      final taameyaHits = FoodNutritionCalculator.search(
        egyptianFoodsDatabase,
        query: 'طعميه',
      );
      expect(taameyaHits.any((e) => e.id == 'eg_taameya'), isTrue);

      final aliasHits = FoodNutritionCalculator.search(
        egyptianFoodsDatabase,
        query: 'كشرى',
      );
      expect(aliasHits.any((e) => e.id == 'eg_koshary'), isTrue);

      final proteinOnly = FoodNutritionCalculator.search(
        egyptianFoodsDatabase,
        category: FoodCategory.protein,
      );
      expect(proteinOnly, isNotEmpty);
      expect(
        proteinOnly.every((e) => e.category == FoodCategory.protein),
        isTrue,
      );
    });
  });

  group('CustomMealEntry & dailyLoggedNutrition 4-macro support', () {
    test('serializes and deserializes extended and legacy JSON', () {
      final entry = CustomMealEntry(
        id: 'cm-1',
        name: 'فول مدمس سادة',
        proteinGrams: 11,
        carbsGrams: 29,
        fatGrams: 1,
        calories: 165,
        grams: 150,
        mealSlot: 'breakfast',
      );
      final roundTrip = CustomMealEntry.fromJson(entry.toJson());
      expect(roundTrip.proteinGrams, 11);
      expect(roundTrip.carbsGrams, 29);
      expect(roundTrip.fatGrams, 1);
      expect(roundTrip.calories, 165);
      expect(roundTrip.grams, 150);
      expect(roundTrip.mealSlot, 'breakfast');

      final legacy = CustomMealEntry.fromJson({
        'id': 'legacy-1',
        'name': 'زبادي لايت',
        'proteinGrams': 10,
        'calories': 110,
      });
      expect(legacy.carbsGrams, 0);
      expect(legacy.fatGrams, 0);
      expect(legacy.grams, isNull);
      expect(legacy.mealSlot, 'snack');
    });

    test('dailyLoggedNutrition sums calories, protein, carbs, and fat', () {
      final log = DailyLog(
        customMeals: [
          CustomMealEntry(
            id: 'cm-1',
            name: 'فول مدمس',
            proteinGrams: 11,
            carbsGrams: 29,
            fatGrams: 1,
            calories: 165,
            grams: 150,
            mealSlot: 'breakfast',
          ),
          CustomMealEntry(
            id: 'cm-2',
            name: 'عيش بلدي',
            proteinGrams: 8,
            carbsGrams: 46,
            fatGrams: 1,
            calories: 234,
            grams: 90,
            mealSlot: 'breakfast',
          ),
        ],
      );
      final logged = dailyLoggedNutrition(log);
      expect(logged.calories, 399);
      expect(logged.proteinGrams, 19);
      expect(logged.carbsGrams, 75);
      expect(logged.fatGrams, 2);
    });

    test('computeWeeklyNutritionSummary calculates 7-day averages & days on target', () {
      final now = DateTime(2026, 12, 22);
      final journey = Journey(
        id: 'j-test',
        name: 'أحمد',
        startWeight: 90,
        startDate: '2026-12-01',
        targetWeight: 80,
        dailyLogs: {
          '2026-12-20': DailyLog(
            customMeals: [
              CustomMealEntry(
                id: 'm1',
                name: 'يوم متزن',
                proteinGrams: 110,
                calories: 1900,
              ),
            ],
          ),
          '2026-12-21': DailyLog(
            customMeals: [
              CustomMealEntry(
                id: 'm2',
                name: 'يوم أعلى من الهدف',
                proteinGrams: 90,
                calories: 2500,
              ),
            ],
          ),
          '2026-12-22': DailyLog(
            customMeals: [
              CustomMealEntry(
                id: 'm3',
                name: 'النهارده',
                proteinGrams: 130,
                calories: 2050,
              ),
            ],
          ),
        },
      );
      final summary = computeWeeklyNutritionSummary(
        journey,
        targetCalories: 2100,
        now: now,
      );
      expect(summary.days.length, 7);
      expect(summary.loggedDays, 3);
      expect(summary.daysOnTarget, 2);
      expect(summary.avgCalories, 2150);
      expect(summary.avgProtein, 110);
    });
  });

  group('EgyptianFoodSearchScreen widget', () {
    testWidgets('filters Egyptian foods live and opens gram calculator sheet',
        (tester) async {
      final journey = defaultAhmedJourney();
      final state = AppState(
        journeys: [journey],
        selectedJourneyId: journey.id,
        language: 'ar',
        onboardingCompleted: true,
      );

      await tester.pumpWidget(
        AppStateScope(
          state: state,
          child: const MaterialApp(
            home: Directionality(
              textDirection: TextDirection.rtl,
              child: EgyptianFoodSearchScreen(dateIso: '2026-12-21'),
            ),
          ),
        ),
      );

      expect(find.text('قاعدة الأطعمة بالجرام'), findsOneWidget);

      await tester.enterText(find.byType(TextField).first, 'كشري');
      await tester.pumpAndSettle();

      final kosharyItem =
          egyptianFoodsDatabase.firstWhere((e) => e.id == 'eg_koshary');
      expect(find.text(kosharyItem.nameAr), findsOneWidget);

      await tester.tap(find.text(kosharyItem.nameAr));
      await tester.pumpAndSettle();

      expect(find.text('الكمية بالجرام'), findsOneWidget);
      expect(find.text('توقيت الوجبة'), findsOneWidget);
    });
  });
}
