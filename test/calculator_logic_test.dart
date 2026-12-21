// DALIN-CALC-V3: numeric checks for the approved calculator example
// (male, 35, 175 cm, 80 kg, waist 95, neck 40, moderate, lose).
import 'package:dalin/logic/calculator_logic.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('calculator example verified 2026-12-17', () {
    test('BMR, maintenance and target calories', () {
      final b = bmr(sex: Sex.male, weightKg: 80, heightCm: 175, age: 35);
      expect(b.round(), 1724);
      expect(
        maintenanceCalories(
            sex: Sex.male,
            weightKg: 80,
            heightCm: 175,
            age: 35,
            activity: Activity.moderate),
        2672,
      );
      expect(
        dailyCalories(
            sex: Sex.male,
            weightKg: 80,
            heightCm: 175,
            age: 35,
            activity: Activity.moderate,
            goal: Goal.lose),
        2172,
      );
    });

    test('body fat US Navy', () {
      final bf =
          bodyFatPercent(sex: Sex.male, heightCm: 175, waistCm: 95, neckCm: 40);
      expect(bf, closeTo(22.7, 0.05));
      expect(80 * bf / 100, closeTo(18.2, 0.05));
      expect(80 - 80 * bf / 100, closeTo(61.8, 0.05));
    });

    test('journey 80 to 70 takes 27 weeks', () {
      final j = journeyDuration(
        sex: Sex.male,
        currentWeightKg: 80,
        targetWeightKg: 70,
        heightCm: 175,
        age: 35,
        activity: Activity.moderate,
        goal: Goal.lose,
      );
      expect(j.status, JourneyStatus.reached);
      expect(j.weeks, 27);
      expect(j.dailyIntakeCalories, 2172);
    });

    test('calories table rises with weight and matches at 80', () {
      final table = caloriesForEachWeight(
        sex: Sex.male,
        heightCm: 175,
        age: 35,
        activity: Activity.moderate,
        goal: Goal.lose,
      );
      expect(table[80], 2172);
      expect(table[50], 1707);
      expect(table[120], 2792);
    });
  });
}
