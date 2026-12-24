// DALIN-V12: added streak helpers, dynamic achievements computation, duration and weight-delta formatting.
/// Pure logic for the Dalin nutrition tracker.
///
/// This file has no Flutter imports on purpose, so it can be unit-tested
/// with plain `flutter test`. The formulas replicate the original
/// December 2026 HTML tracker exactly.

import 'data/seed_data.dart';
import 'models.dart';

/// Converts Arabic-Indic (`٠-٩`), Eastern Arabic (`۰-۹`), and Arabic/comma
/// decimal separators (`٫`, `,`) into ASCII digits & `.` before parsing.
String normalizeLocalizedDigits(String raw) {
  const arabicIndic = '٠١٢٣٤٥٦٧٨٩';
  const easternArabic = '۰۱۲۳۴۵۶۷۸۹';
  final buffer = StringBuffer();
  for (final rune in raw.trim().runes) {
    final ch = String.fromCharCode(rune);
    final idxAr = arabicIndic.indexOf(ch);
    if (idxAr != -1) {
      buffer.write(idxAr);
      continue;
    }
    final idxFa = easternArabic.indexOf(ch);
    if (idxFa != -1) {
      buffer.write(idxFa);
      continue;
    }
    if (ch == '٫' || ch == ',') {
      buffer.write('.');
      continue;
    }
    buffer.write(ch);
  }
  return buffer.toString();
}

/// Parses a finite `double` supporting both Western and Arabic numerals.
double? parseLocalizedDouble(String raw) {
  final normalized = normalizeLocalizedDigits(raw);
  if (normalized.isEmpty) return null;
  final parsed = double.tryParse(normalized);
  if (parsed == null || !parsed.isFinite) return null;
  return parsed;
}

/// Parses an `int` supporting both Western and Arabic numerals.
int? parseLocalizedInt(String raw) {
  final normalized = normalizeLocalizedDigits(raw);
  if (normalized.isEmpty) return null;
  return int.tryParse(normalized);
}

/// Total estimated macros and calories logged from completed meals & custom foods.
class LoggedNutrition {
  const LoggedNutrition({
    required this.proteinGrams,
    required this.calories,
    this.carbsGrams = 0,
    this.fatGrams = 0,
  });

  final int proteinGrams;
  final int calories;
  final int carbsGrams;
  final int fatGrams;
}

/// Sums protein, carbs, fats, and calories of all completed meals plus custom foods for a given [DailyLog].
LoggedNutrition dailyLoggedNutrition(DailyLog log) {
  var protein = 0;
  var calories = 0;
  var carbs = 0;
  var fat = 0;
  for (final template in mealTemplates) {
    if (log.completedMeals[template.id] == true && template.options.isNotEmpty) {
      final rawIdx = log.selectedOptions[template.id] ?? 0;
      final idx = rawIdx.clamp(0, template.options.length - 1);
      final opt = template.options[idx];
      protein += opt.proteinGrams;
      calories += opt.calories;
    }
  }
  for (final extra in log.customMeals) {
    protein += extra.proteinGrams;
    calories += extra.calories;
    carbs += extra.carbsGrams;
    fat += extra.fatGrams;
  }
  return LoggedNutrition(
    proteinGrams: protein,
    calories: calories,
    carbsGrams: carbs,
    fatGrams: fat,
  );
}

class DailyStepsPoint {
  const DailyStepsPoint({
    required this.dateIso,
    required this.weekday,
    required this.steps,
    required this.isToday,
  });

  final String dateIso;
  final int weekday; // 1 = Mon .. 7 = Sun
  final int steps;
  final bool isToday;
}

class WeeklyStepsSummary {
  const WeeklyStepsSummary({
    required this.days,
    required this.totalSteps,
    required this.avgSteps,
    required this.prevWeekAvgSteps,
    required this.deltaPercent,
    required this.avgWaterCups,
    required this.avgCompliance,
  });

  final List<DailyStepsPoint> days;
  final int totalSteps;
  final int avgSteps;
  final int prevWeekAvgSteps;

  /// Percentage change vs previous 7-day average, null if previous week had 0 steps.
  final int? deltaPercent;
  final double avgWaterCups;
  final int avgCompliance;
}

/// Computes a 7-day steps, water, and adherence summary ending on [now].
WeeklyStepsSummary computeWeeklyStepsSummary(
  Journey journey, {
  DateTime? now,
}) {
  final ref = now ?? DateTime.now();
  final today = DateTime(ref.year, ref.month, ref.day);
  final days = <DailyStepsPoint>[];

  var totalSteps = 0;
  var totalWater = 0;
  var totalCompliance = 0;
  var loggedDays = 0;

  for (var offset = 6; offset >= 0; offset--) {
    final d = today.subtract(Duration(days: offset));
    final key = dateKey(d);
    final log = journey.dailyLogs[key];
    final s = log?.steps ?? 0;
    totalSteps += s;
    if (log != null) {
      totalWater += log.water;
      totalCompliance += logScore(log);
      loggedDays++;
    }
    days.add(
      DailyStepsPoint(
        dateIso: key,
        weekday: d.weekday,
        steps: s,
        isToday: offset == 0,
      ),
    );
  }

  var prevTotal = 0;
  for (var offset = 13; offset >= 7; offset--) {
    final d = today.subtract(Duration(days: offset));
    prevTotal += journey.dailyLogs[dateKey(d)]?.steps ?? 0;
  }

  final avgSteps = (totalSteps / 7).round();
  final prevAvg = (prevTotal / 7).round();
  final deltaPct = prevAvg > 0
      ? (((avgSteps - prevAvg) / prevAvg) * 100).round()
      : null;

  return WeeklyStepsSummary(
    days: days,
    totalSteps: totalSteps,
    avgSteps: avgSteps,
    prevWeekAvgSteps: prevAvg,
    deltaPercent: deltaPct,
    avgWaterCups: loggedDays > 0 ? totalWater / loggedDays : 0,
    avgCompliance: loggedDays > 0 ? (totalCompliance / loggedDays).round() : 0,
  );
}

class DailyNutritionPoint {
  const DailyNutritionPoint({
    required this.dateIso,
    required this.weekday,
    required this.calories,
    required this.proteinGrams,
    required this.carbsGrams,
    required this.fatGrams,
    required this.isToday,
    required this.onTarget,
  });

  final String dateIso;
  final int weekday; // 1 = Mon .. 7 = Sun
  final int calories;
  final int proteinGrams;
  final int carbsGrams;
  final int fatGrams;
  final bool isToday;
  final bool onTarget;
}

class WeeklyNutritionSummary {
  const WeeklyNutritionSummary({
    required this.days,
    required this.avgCalories,
    required this.avgProtein,
    required this.daysOnTarget,
    required this.loggedDays,
    required this.targetCalories,
  });

  final List<DailyNutritionPoint> days;
  final int avgCalories;
  final int avgProtein;
  final int daysOnTarget;
  final int loggedDays;
  final int targetCalories;
}

/// Computes a 7-day calories and macros summary ending on [now].
WeeklyNutritionSummary computeWeeklyNutritionSummary(
  Journey journey, {
  required int targetCalories,
  DateTime? now,
}) {
  final ref = now ?? DateTime.now();
  final today = DateTime(ref.year, ref.month, ref.day);
  final safeTarget = targetCalories > 0 ? targetCalories : 2000;
  final days = <DailyNutritionPoint>[];

  var totalKcal = 0;
  var totalProtein = 0;
  var loggedDays = 0;
  var daysOnTarget = 0;

  for (var offset = 6; offset >= 0; offset--) {
    final d = today.subtract(Duration(days: offset));
    final key = dateKey(d);
    final log = journey.dailyLogs[key];
    final nut = log != null
        ? dailyLoggedNutrition(log)
        : const LoggedNutrition(proteinGrams: 0, calories: 0);
    final hasData = nut.calories > 0 || nut.proteinGrams > 0;
    final onTarget = hasData && nut.calories <= safeTarget + 100;
    if (hasData) {
      totalKcal += nut.calories;
      totalProtein += nut.proteinGrams;
      loggedDays++;
      if (onTarget) daysOnTarget++;
    }
    days.add(
      DailyNutritionPoint(
        dateIso: key,
        weekday: d.weekday,
        calories: nut.calories,
        proteinGrams: nut.proteinGrams,
        carbsGrams: nut.carbsGrams,
        fatGrams: nut.fatGrams,
        isToday: offset == 0,
        onTarget: onTarget,
      ),
    );
  }

  return WeeklyNutritionSummary(
    days: days,
    avgCalories: loggedDays > 0 ? (totalKcal / loggedDays).round() : 0,
    avgProtein: loggedDays > 0 ? (totalProtein / loggedDays).round() : 0,
    daysOnTarget: daysOnTarget,
    loggedDays: loggedDays,
    targetCalories: safeTarget,
  );
}

class FastingProgress {
  const FastingProgress({
    required this.isFasting,
    required this.targetHours,
    required this.elapsed,
    required this.remaining,
    required this.percent,
    required this.goalReached,
    this.startTime,
    this.targetEndTime,
  });

  final bool isFasting;
  final int targetHours;
  final Duration elapsed;
  final Duration remaining;
  final double percent; // 0.0 .. 1.0
  final bool goalReached;
  final DateTime? startTime;
  final DateTime? targetEndTime;
}

/// Computes live intermittent fasting elapsed/remaining progress from [config].
FastingProgress computeFastingProgress(
  FastingConfig config, {
  DateTime? now,
}) {
  final target = config.targetHours.clamp(12, 24);
  final start = config.activeStartIso != null
      ? DateTime.tryParse(config.activeStartIso!)
      : null;
  if (start == null) {
    return FastingProgress(
      isFasting: false,
      targetHours: target,
      elapsed: Duration.zero,
      remaining: Duration(hours: target),
      percent: 0,
      goalReached: false,
    );
  }
  final ref = now ?? DateTime.now();
  final rawElapsed = ref.difference(start);
  final elapsed = rawElapsed.isNegative ? Duration.zero : rawElapsed;
  final targetDur = Duration(hours: target);
  final endTime = start.add(targetDur);
  final rem = targetDur - elapsed;
  final remaining = rem.isNegative ? Duration.zero : rem;
  final pct = targetDur.inSeconds > 0
      ? (elapsed.inSeconds / targetDur.inSeconds).clamp(0.0, 1.0)
      : 0.0;
  return FastingProgress(
    isFasting: true,
    targetHours: target,
    elapsed: elapsed,
    remaining: remaining,
    percent: pct,
    goalReached: elapsed >= targetDur,
    startTime: start,
    targetEndTime: endTime,
  );
}

String formatDurationHms(Duration d) {
  final safe = d.isNegative ? Duration.zero : d;
  final h = safe.inHours.toString().padLeft(2, '0');
  final m = (safe.inMinutes % 60).toString().padLeft(2, '0');
  final s = (safe.inSeconds % 60).toString().padLeft(2, '0');
  return '$h:$m:$s';
}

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
  return JourneyProgress(
    lost: lost.toDouble(),
    remaining: remaining.toDouble(),
    percent: percent.toDouble(),
  );
}

/// Formats a weight like the original tracker: 83 instead of 83.0.
String formatWeight(double weight) {
  final text = weight.toStringAsFixed(1);
  return text.endsWith('.0') ? text.substring(0, text.length - 2) : text;
}

/// Formats net weight change since journey start cleanly (never double-minus).
String formatWeightDeltaSinceStart({
  required double startWeight,
  required double currentWeight,
  required bool ar,
}) {
  final diff = currentWeight - startWeight;
  if (diff.abs() < 0.05) {
    return ar ? 'نفس وزن البداية' : 'Same as start';
  }
  if (diff < 0) {
    final lost = formatWeight(diff.abs());
    return ar ? '−$lost كجم من البداية' : '−$lost kg since start';
  }
  final gained = formatWeight(diff);
  return ar ? '+$gained كجم من البداية' : '+$gained kg since start';
}

/// Formats a duration in minutes as `H:MM`, e.g., 400 -> `6:40`.
String formatDurationHm(int minutes) {
  final safe = minutes < 0 ? 0 : minutes;
  final h = safe ~/ 60;
  final m = safe % 60;
  return '$h:${m.toString().padLeft(2, '0')}';
}

/// ISO date (yyyy-MM-dd) for a [DateTime], local time.
String dateKey(DateTime date) {
  final y = date.year.toString().padLeft(4, '0');
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

/// Compliance score (0–100) for a single [DailyLog].
int logScore(DailyLog log) => compliancePercent(
      mealsDone: log.mealsDone,
      habitsDone: log.habitsDone,
      waterCups: log.water,
    );

/// Current active streak of consecutive days with adherence >= 50%.
int currentStreakDays(Journey journey, {DateTime? now}) {
  final today = now ?? DateTime.now();
  var cursor = DateTime(today.year, today.month, today.day);
  int? scoreFor(DateTime d) {
    final l = journey.dailyLogs[dateKey(d)];
    return l == null ? null : logScore(l);
  }

  if ((scoreFor(cursor) ?? 0) < 50) {
    cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
  }
  var streak = 0;
  while ((scoreFor(cursor) ?? 0) >= 50) {
    streak++;
    cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
  }
  return streak;
}

/// Longest streak of consecutive days with adherence >= 50% across all logs.
int longestStreakDays(Journey journey) {
  final qualifiedDates = <DateTime>[];
  journey.dailyLogs.forEach((key, log) {
    if (logScore(log) >= 50) {
      final parsed = DateTime.tryParse(key);
      if (parsed != null) {
        qualifiedDates.add(DateTime(parsed.year, parsed.month, parsed.day));
      }
    }
  });
  if (qualifiedDates.isEmpty) return 0;
  qualifiedDates.sort();
  var best = 1;
  var run = 1;
  for (var i = 1; i < qualifiedDates.length; i++) {
    final diff = qualifiedDates[i].difference(qualifiedDates[i - 1]).inDays;
    if (diff == 1) {
      run++;
      if (run > best) best = run;
    } else if (diff > 1) {
      run = 1;
    }
  }
  return best;
}

/// One dynamically computed achievement item.
class AchievementItem {
  const AchievementItem({
    required this.id,
    required this.iconKey,
    required this.title,
    required this.subtitle,
    required this.percent,
    required this.unlocked,
    required this.hint,
  });

  final String id;

  /// 'trophy' | 'flame' | 'footprints' | 'target' | 'water' | 'scale' | 'moon' | 'star'
  final String iconKey;
  final String title;
  final String subtitle;

  /// 0..100
  final int percent;
  final bool unlocked;
  final String hint;
}

/// Computes live achievements directly from the user's real [Journey] data.
List<AchievementItem> computeAchievements(
  Journey journey, {
  required bool ar,
  DateTime? now,
}) {
  final progress = journeyProgress(
    startWeight: journey.startWeight,
    currentWeight: journey.currentWeight,
    targetWeight: journey.targetWeight,
  );
  final bestStreak = longestStreakDays(journey);
  final activeStreak = currentStreakDays(journey, now: now);
  final maxStreak = bestStreak > activeStreak ? bestStreak : activeStreak;

  var loggedDays = 0;
  var perfectDays = 0;
  var waterGoalDays = 0;
  var workoutDays = 0;
  for (final log in journey.dailyLogs.values) {
    final s = logScore(log);
    if (s > 0) loggedDays++;
    if (s == 100) perfectDays++;
    if (log.water >= 8) waterGoalDays++;
    if (log.habits['workout'] == true) workoutDays++;
  }

  final goodSleepNights =
      journey.sleepEntries.where((e) => e.durationMinutes >= 420).length;
  final weighIns = journey.weightEntries.length;

  final today = now ?? DateTime.now();
  var weeklySteps = 0;
  for (var i = 0; i < 7; i++) {
    final d = DateTime(today.year, today.month, today.day - i);
    weeklySteps += journey.dailyLogs[dateKey(d)]?.steps ?? 0;
  }

  int pct(num current, num target) {
    if (target <= 0) return 100;
    return ((current / target) * 100).round().clamp(0, 100);
  }

  AchievementItem item({
    required String id,
    required String iconKey,
    required String titleAr,
    required String titleEn,
    required String subAr,
    required String subEn,
    required int progressPct,
    required String hintAr,
    required String hintEn,
  }) {
    final p = progressPct.clamp(0, 100);
    return AchievementItem(
      id: id,
      iconKey: iconKey,
      title: ar ? titleAr : titleEn,
      subtitle: ar ? subAr : subEn,
      percent: p,
      unlocked: p >= 100,
      hint: ar ? hintAr : hintEn,
    );
  }

  return [
    item(
      id: 'first_day',
      iconKey: 'star',
      titleAr: 'أول خطوة',
      titleEn: 'First step',
      subAr: 'سجّل أول يوم التزام',
      subEn: 'Log your first committed day',
      progressPct: pct(loggedDays, 1),
      hintAr: 'سجّل وجبة أو كوب ماء النهارده عشان تفتحه.',
      hintEn: 'Log a meal or cup of water today to unlock.',
    ),
    item(
      id: 'full_week',
      iconKey: 'trophy',
      titleAr: 'أسبوع كامل',
      titleEn: 'Full week',
      subAr: 'تسجيل 7 أيام ورا بعض',
      subEn: '7 consecutive logged days',
      progressPct: pct(maxStreak, 7),
      hintAr: 'حافظ على التزام ≥ 50% لمدة 7 أيام ورا بعض.',
      hintEn: 'Keep >= 50% adherence for 7 days in a row.',
    ),
    item(
      id: 'streak_12',
      iconKey: 'flame',
      titleAr: 'سلسلة 12 يوم',
      titleEn: '12-day streak',
      subAr: 'أطول سلسلة ليك',
      subEn: 'Your longest streak',
      progressPct: pct(maxStreak, 12),
      hintAr: 'وصلت لـ $maxStreak من 12 يوم متواصل.',
      hintEn: 'You reached $maxStreak of 12 consecutive days.',
    ),
    item(
      id: 'first_5kg',
      iconKey: 'target',
      titleAr: 'أول 5 كيلو',
      titleEn: 'First 5 kg',
      subAr: 'من بداية الرحلة',
      subEn: 'Since the start of your journey',
      progressPct: pct(progress.lost, 5),
      hintAr: 'نزلت ${formatWeight(progress.lost)} من 5 كجم حتى الآن.',
      hintEn: 'Lost ${formatWeight(progress.lost)} of 5 kg so far.',
    ),
    item(
      id: 'lost_10kg',
      iconKey: 'target',
      titleAr: 'إنجاز 10 كيلو',
      titleEn: '10 kg milestone',
      subAr: 'تحوّل حقيقي في وزنك',
      subEn: 'Real transformation',
      progressPct: pct(progress.lost, 10),
      hintAr: 'نزلت ${formatWeight(progress.lost)} من 10 كجم.',
      hintEn: 'Lost ${formatWeight(progress.lost)} of 10 kg.',
    ),
    item(
      id: 'halfway_goal',
      iconKey: 'trophy',
      titleAr: 'نص الطريق',
      titleEn: 'Halfway there',
      subAr: '50% من هدف رحلتك',
      subEn: '50% of your journey goal',
      progressPct: pct(progress.percent, 50),
      hintAr: 'أنجزت ${progress.percent.toStringAsFixed(0)}% من رحلتك.',
      hintEn: 'Completed ${progress.percent.toStringAsFixed(0)}% of your goal.',
    ),
    item(
      id: 'goal_reached',
      iconKey: 'trophy',
      titleAr: 'وصلت للهدف',
      titleEn: 'Goal reached',
      subAr: 'حققت الوزن المستهدف',
      subEn: 'Hit your target weight',
      progressPct: pct(progress.percent, 100),
      hintAr: 'باقي ${formatWeight(progress.remaining)} كجم للهدف.',
      hintEn: '${formatWeight(progress.remaining)} kg remaining.',
    ),
    item(
      id: 'steps_50k',
      iconKey: 'footprints',
      titleAr: '50 ألف خطوة',
      titleEn: '50,000 steps',
      subAr: 'في أسبوع واحد',
      subEn: 'In a single week',
      progressPct: pct(weeklySteps, 50000),
      hintAr: 'مشيت $weeklySteps من 50,000 خطوة آخر 7 أيام.',
      hintEn: 'Walked $weeklySteps of 50,000 steps in the last 7 days.',
    ),
    item(
      id: 'workout_10',
      iconKey: 'footprints',
      titleAr: '10 أيام حركة',
      titleEn: '10 active days',
      subAr: 'مشي أو تمرين منتظم',
      subEn: 'Consistent walking or workouts',
      progressPct: pct(workoutDays, 10),
      hintAr: 'علّمت التمرين/المشي $workoutDays من 10 أيام.',
      hintEn: 'Completed $workoutDays of 10 workout days.',
    ),
    item(
      id: 'water_week',
      iconKey: 'water',
      titleAr: 'ترطيب أسبوع',
      titleEn: 'Hydration week',
      subAr: '7 أيام بـ 8 أكواب ماء',
      subEn: '7 days with 8 cups of water',
      progressPct: pct(waterGoalDays, 7),
      hintAr: 'أتمّيت هدف الماء في $waterGoalDays من 7 أيام.',
      hintEn: 'Hit your water goal on $waterGoalDays of 7 days.',
    ),
    item(
      id: 'perfect_day',
      iconKey: 'star',
      titleAr: 'يوم مثالي 100%',
      titleEn: '100% perfect day',
      subAr: 'كل الوجبات والعادات والماء',
      subEn: 'All meals, habits, and water done',
      progressPct: pct(perfectDays, 1),
      hintAr: 'أكمل كل وجبات وعادات ومياه يوم واحد بالكامل.',
      hintEn: 'Complete all meals, habits, and 8 cups in one day.',
    ),
    item(
      id: 'weigh_ins_5',
      iconKey: 'scale',
      titleAr: 'متابعة منتظمة',
      titleEn: 'Consistent weigh-ins',
      subAr: 'تسجيل 5 قياسات وزن',
      subEn: 'Log 5 weight entries',
      progressPct: pct(weighIns, 5),
      hintAr: 'سجّلت $weighIns من 5 قياسات وزن.',
      hintEn: 'Logged $weighIns of 5 weigh-ins.',
    ),
    item(
      id: 'sleep_5',
      iconKey: 'moon',
      titleAr: 'نوم منتظم',
      titleEn: 'Consistent sleep',
      subAr: '5 ليالي بـ 7 ساعات أو أكتر',
      subEn: '5 nights with 7+ hours of sleep',
      progressPct: pct(goodSleepNights, 5),
      hintAr: 'سجّلت $goodSleepNights من 5 ليالي نوم كويس.',
      hintEn: 'Logged $goodSleepNights of 5 restful nights.',
    ),
  ];
}
