/// Pure logic for the Dalin nutrition tracker.
///
/// This file has no Flutter imports on purpose, so it can be unit-tested
/// with plain `flutter test`. The formulas replicate the original
/// December 2026 HTML tracker exactly.

/// Daily macro ranges for a given body weight (kg) and activity level.
///
/// Activity: 'light' | 'moderate' | 'high'
/// - Protein: light 1.0–1.25 g/kg, moderate 1.1–1.4 g/kg, high 1.2–1.5 g/kg
/// - Natural fat: 0.45–0.65 g/kg
/// - Natural carb: fixed 150–200 g
class MacroRange {
  const MacroRange({
    required this.proteinMin,
    required this.proteinMax,
    required this.fatMin,
    required this.fatMax,
    required this.carbMin,
    required this.carbMax,
  });

  final int proteinMin;
  final int proteinMax;
  final int fatMin;
  final int fatMax;
  final int carbMin;
  final int carbMax;

  String get proteinLabel => '$proteinMin - $proteinMax';
  String get fatLabel => '$fatMin - $fatMax';
  String get carbLabel => '$carbMin - $carbMax';
}

MacroRange calculateMacros(double weightKg, String activity) {
  var minFactor = 1.0;
  var maxFactor = 1.4;
  if (activity == 'light') {
    minFactor = 1.0;
    maxFactor = 1.25;
  } else if (activity == 'moderate') {
    minFactor = 1.1;
    maxFactor = 1.4;
  } else if (activity == 'high') {
    minFactor = 1.2;
    maxFactor = 1.5;
  }
  return MacroRange(
    proteinMin: (weightKg * minFactor).round(),
    proteinMax: (weightKg * maxFactor).round(),
    fatMin: (weightKg * 0.45).round(),
    fatMax: (weightKg * 0.65).round(),
    carbMin: 150,
    carbMax: 200,
  );
}

/// Daily compliance score (0–100), same formula as the original tracker:
/// completed meals (4) = 50%, habits (3) = 35%, water (8 cups = full) = 15%.
int compliancePercent({
  required int mealsDone,
  required int habitsDone,
  required int waterCups,
}) {
  final waterScore = waterCups >= 8 ? 1.0 : waterCups / 8;
  return (((mealsDone / 4) * 50) + ((habitsDone / 3) * 35) + (waterScore * 15))
      .round()
      .clamp(0, 100);
}

/// Journey progress: kilograms lost so far, kilograms remaining, and the
/// percentage of the whole journey completed (0–100).
class JourneyProgress {
  const JourneyProgress({
    required this.lost,
    required this.remaining,
    required this.percent,
  });

  final double lost;
  final double remaining;
  final double percent;
}

JourneyProgress journeyProgress({
  required double startWeight,
  required double currentWeight,
  required double targetWeight,
}) {
  final lost = (startWeight - currentWeight).clamp(0, double.infinity);
  final remaining = (currentWeight - targetWeight).clamp(0, double.infinity);
  final total = (startWeight - targetWeight).clamp(1, double.infinity);
  final percent = ((lost / total) * 100).clamp(0, 100);
  return JourneyProgress(lost: lost.toDouble(), remaining: remaining.toDouble(), percent: percent.toDouble());
}

/// Formats a weight like the original tracker: 83 instead of 83.0.
String formatWeight(double weight) {
  final text = weight.toStringAsFixed(1);
  return text.endsWith('.0') ? text.substring(0, text.length - 2) : text;
}

/// ISO date (yyyy-MM-dd) for a [DateTime], local time.
String dateKey(DateTime date) {
  final y = date.year.toString().padLeft(4, '0');
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}
