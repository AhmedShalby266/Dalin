import 'package:dalin/logic.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('calculateMacros', () {
    test('moderate activity at 83 kg matches the original tracker', () {
      final macros = calculateMacros(83, 'moderate');
      expect(macros.proteinMin, 91);
      expect(macros.proteinMax, 116);
      expect(macros.fatMin, 37);
      expect(macros.fatMax, 54);
      expect(macros.carbMin, 150);
      expect(macros.carbMax, 200);
    });

    test('light activity uses the 1.0–1.25 protein factors', () {
      final macros = calculateMacros(100, 'light');
      expect(macros.proteinMin, 100);
      expect(macros.proteinMax, 125);
    });

    test('high activity uses the 1.2–1.5 protein factors', () {
      final macros = calculateMacros(100, 'high');
      expect(macros.proteinMin, 120);
      expect(macros.proteinMax, 150);
    });
  });

  group('compliancePercent', () {
    test('all meals, habits and water give 100%', () {
      expect(
        compliancePercent(mealsDone: 4, habitsDone: 3, waterCups: 8),
        100,
      );
    });

    test('matches the original formula: meals 50, habits 35, water 15', () {
      // 2/4 meals = 25, 1/3 habits ≈ 11.67, 4/8 water = 7.5 → 44
      expect(
        compliancePercent(mealsDone: 2, habitsDone: 1, waterCups: 4),
        44,
      );
    });

    test('nothing done gives 0%', () {
      expect(
        compliancePercent(mealsDone: 0, habitsDone: 0, waterCups: 0),
        0,
      );
    });
  });

  group('journeyProgress', () {
    test('Ahmed: 104 → 83, target 76 = 21 lost, 7 left, 75%', () {
      final p = journeyProgress(
        startWeight: 104,
        currentWeight: 83,
        targetWeight: 76,
      );
      expect(p.lost, 21);
      expect(p.remaining, 7);
      expect(p.percent, 75);
    });

    test('reaching the target is 100%', () {
      final p = journeyProgress(
        startWeight: 104,
        currentWeight: 76,
        targetWeight: 76,
      );
      expect(p.percent, 100);
      expect(p.remaining, 0);
    });
  });

  group('formatWeight', () {
    test('drops the trailing .0', () {
      expect(formatWeight(83), '83');
      expect(formatWeight(94.5), '94.5');
    });
  });
}
