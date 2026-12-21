// DALIN-CALC-V3: منطق حاسبة السعرات الحرارية ونسبة الدهون ومدة الرحلة لتطبيق Dalin
//
// معادلة السعرات: Mifflin-St Jeor (الأدق والأشهر لحساب معدل الحرق الأساسي)
//   رجال:  BMR = 10×الوزن + 6.25×الطول − 5×العمر + 5
//   نساء:  BMR = 10×الوزن + 6.25×الطول − 5×العمر − 161
// سعرات الثبات (TDEE) = BMR × معامل النشاط
// سعرات الهدف        = سعرات الثبات + تعديل الهدف (بحد أدنى 1200 سعرة)
//
// معادلة نسبة الدهون: البحرية الأمريكية (US Navy)
//   رجال: 495 / (1.0324 − 0.19077×log10(الخصر−الرقبة) + 0.15456×log10(الطول)) − 450
//   نساء: 495 / (1.29579 − 0.35004×log10(الخصر+الأرداف−الرقبة) + 0.22100×log10(الطول)) − 450

import 'dart:math' as math;

enum Sex { male, female }

enum Activity {
  sedentary(1.2), // قليل الحركة: مكتب طول اليوم
  light(1.375), // خفيف: تمرين 1-3 أيام/أسبوع
  moderate(1.55), // متوسط: تمرين 3-5 أيام/أسبوع
  active(1.725), // نشيط: تمرين 6-7 أيام/أسبوع
  athlete(1.9); // رياضي: تمرين شديد + شغل بدني

  const Activity(this.factor);
  final double factor;
}

enum Goal {
  loseFast(-750), // نزول سريع: حوالي 0.75 كجم/أسبوع
  lose(-500), // نزول ثابت: حوالي 0.5 كجم/أسبوع
  maintain(0), // ثبات
  gain(300); // زيادة عضل هادية

  const Goal(this.adjustment);
  final int adjustment;
}

/// معدل الحرق الأساسي (سعرة/يوم) لوزن معين.
double bmr({
  required Sex sex,
  required double weightKg,
  required double heightCm,
  required int age,
}) {
  final base = 10 * weightKg + 6.25 * heightCm - 5 * age;
  return sex == Sex.male ? base + 5 : base - 161;
}

/// سعرات الثبات اليومية (TDEE) لوزن ومستوى نشاط معينين.
int maintenanceCalories({
  required Sex sex,
  required double weightKg,
  required double heightCm,
  required int age,
  required Activity activity,
}) {
  final maintenance =
      bmr(sex: sex, weightKg: weightKg, heightCm: heightCm, age: age) *
          activity.factor;
  return maintenance.round();
}

/// السعرات اليومية المستهدفة لوزن معين.
int dailyCalories({
  required Sex sex,
  required double weightKg,
  required double heightCm,
  required int age,
  required Activity activity,
  required Goal goal,
}) {
  final maintenance =
      bmr(sex: sex, weightKg: weightKg, heightCm: heightCm, age: age) *
          activity.factor;
  final target = maintenance + goal.adjustment;
  // حد أمان: ما ننزلش تحت 1200 سعرة مهما كان العجز.
  return target.round().clamp(1200, 10000).toInt();
}

/// جدول سعرات لكل وزن: من [fromKg] إلى [toKg] بخطوة [stepKg].
/// بيرجع خريطة: الوزن -> السعرات اليومية المستهدفة.
Map<double, int> caloriesForEachWeight({
  required Sex sex,
  required double heightCm,
  required int age,
  required Activity activity,
  required Goal goal,
  double fromKg = 50,
  double toKg = 120,
  double stepKg = 5,
}) {
  final table = <double, int>{};
  for (var w = fromKg; w <= toKg; w += stepKg) {
    table[w] = dailyCalories(
      sex: sex,
      weightKg: w,
      heightCm: heightCm,
      age: age,
      activity: activity,
      goal: goal,
    );
  }
  return table;
}

double _log10(double x) => math.log(x) / math.ln10;

/// حساب نسبة دهون الجسم (%) بمعادلة البحرية الأمريكية (US Navy).
/// جميع المقاسات بالسنتيمتر ([heightCm], [waistCm], [neckCm], و[hipCm] للنساء).
double bodyFatPercent({
  required Sex sex,
  required double heightCm,
  required double waistCm,
  required double neckCm,
  double? hipCm,
}) {
  if (!heightCm.isFinite || heightCm <= 0) {
    throw ArgumentError.value(
      heightCm,
      'heightCm',
      'الطول يجب أن يكون رقمًا موجبًا',
    );
  }
  if (!waistCm.isFinite || waistCm <= 0) {
    throw ArgumentError.value(
      waistCm,
      'waistCm',
      'محيط الخصر يجب أن يكون رقمًا موجبًا',
    );
  }
  if (!neckCm.isFinite || neckCm <= 0) {
    throw ArgumentError.value(
      neckCm,
      'neckCm',
      'محيط الرقبة يجب أن يكون رقمًا موجبًا',
    );
  }

  final double denominator;
  if (sex == Sex.male) {
    final diff = waistCm - neckCm;
    if (diff <= 0) {
      throw ArgumentError('محيط الخصر يجب أن يكون أكبر من محيط الرقبة');
    }
    denominator = 1.0324 - 0.19077 * _log10(diff) + 0.15456 * _log10(heightCm);
  } else {
    if (hipCm == null || !hipCm.isFinite || hipCm <= 0) {
      throw ArgumentError.value(
        hipCm,
        'hipCm',
        'محيط الأرداف مطلوب ويجب أن يكون رقمًا موجبًا للنساء',
      );
    }
    final diff = waistCm + hipCm - neckCm;
    if (diff <= 0) {
      throw ArgumentError(
        'مجموع محيط الخصر والأرداف يجب أن يكون أكبر من محيط الرقبة',
      );
    }
    denominator = 1.29579 - 0.35004 * _log10(diff) + 0.22100 * _log10(heightCm);
  }

  if (!denominator.isFinite || denominator <= 0) {
    throw ArgumentError('المقاسات المدخلة غير صالحة لحساب نسبة الدهون');
  }

  final percent = 495 / denominator - 450;
  if (!percent.isFinite || percent <= 0 || percent >= 100) {
    throw ArgumentError('المقاسات المدخلة تعطي نسبة دهون غير منطقية');
  }
  return percent;
}

/// حالة محاكاة رحلة الوصول للوزن المستهدف.
enum JourneyStatus {
  alreadyAtTarget, // الوزن الحالي يطابق الهدف بالفعل
  reached, // تم الوصول للهدف ضمن الحد الأقصى للأسابيع
  maintenance, // حالة ثبات (لا يوجد عجز أو فائض لتحريك الوزن)
  impossible, // هدف مستحيل بالسعرات الحالية أو يتجاوز الحد الأقصى
}

/// نتيجة محاكاة رحلة النزول أو الزيادة.
class JourneyResult {
  const JourneyResult({
    required this.status,
    required this.weeks,
    required this.avgWeeklyChangeKg,
    required this.dailyIntakeCalories,
    required this.finalWeightKg,
    this.reason,
  });

  final JourneyStatus status;

  /// عدد الأسابيع اللازمة للوصول للهدف (0 لو وصل بالفعل، null في حالة الثبات أو الاستحالة).
  final int? weeks;

  /// متوسط التغير الأسبوعي بالوزن (كجم/أسبوع؛ سالب للنزول وموجب للزيادة).
  final double avgWeeklyChangeKg;

  /// السعرات اليومية الثابتة خلال الرحلة (هدف اليوم الأول بحد أدنى 1200).
  final int dailyIntakeCalories;

  /// الوزن النهائي بعد انتهاء المحاكاة.
  final double finalWeightKg;

  /// تفسير الحالة عند الثبات أو عدم إمكانية الوصول للهدف.
  final String? reason;

  bool get isReachable =>
      status == JourneyStatus.reached ||
      status == JourneyStatus.alreadyAtTarget;
}

/// محاكاة أسبوعية لحساب مدة رحلة النزول أو الزيادة من [currentWeightKg] إلى [targetWeightKg].
///
/// كل أسبوع يُعاد حساب BMR وTDEE بالوزن الجديد، بينما تظل السعرات المتناولة ثابتة
/// على هدف اليوم الأول (بحد أدنى 1200 سعرة)، وتغير الوزن الأسبوعي = (المتناول - TDEE) * 7 / 7700،
/// حتى الوصول للهدف أو بلوغ الحد الأقصى ([maxWeeks] = 520 أسبوعًا).
JourneyResult journeyDuration({
  required Sex sex,
  required double currentWeightKg,
  required double targetWeightKg,
  required double heightCm,
  required int age,
  required Activity activity,
  required Goal goal,
  int maxWeeks = 520,
}) {
  if (!currentWeightKg.isFinite || currentWeightKg <= 0) {
    throw ArgumentError.value(
      currentWeightKg,
      'currentWeightKg',
      'الوزن الحالي يجب أن يكون رقمًا موجبًا',
    );
  }
  if (!targetWeightKg.isFinite || targetWeightKg <= 0) {
    throw ArgumentError.value(
      targetWeightKg,
      'targetWeightKg',
      'الوزن المستهدف يجب أن يكون رقمًا موجبًا',
    );
  }
  if (!heightCm.isFinite || heightCm <= 0) {
    throw ArgumentError.value(
      heightCm,
      'heightCm',
      'الطول يجب أن يكون رقمًا موجبًا',
    );
  }
  if (age <= 0) {
    throw ArgumentError.value(age, 'age', 'العمر يجب أن يكون أكبر من صفر');
  }
  if (maxWeeks <= 0) {
    throw ArgumentError.value(
      maxWeeks,
      'maxWeeks',
      'الحد الأقصى للأسابيع يجب أن يكون موجبًا',
    );
  }

  final dailyIntake = dailyCalories(
    sex: sex,
    weightKg: currentWeightKg,
    heightCm: heightCm,
    age: age,
    activity: activity,
    goal: goal,
  );

  if ((targetWeightKg - currentWeightKg).abs() < 1e-9) {
    return JourneyResult(
      status: JourneyStatus.alreadyAtTarget,
      weeks: 0,
      avgWeeklyChangeKg: 0,
      dailyIntakeCalories: dailyIntake,
      finalWeightKg: currentWeightKg,
      reason: 'الوزن الحالي يطابق الوزن المستهدف بالفعل.',
    );
  }

  final wantLoss = targetWeightKg < currentWeightKg;
  final initialTdee = bmr(
        sex: sex,
        weightKg: currentWeightKg,
        heightCm: heightCm,
        age: age,
      ) *
      activity.factor;
  final initialDelta = dailyIntake - initialTdee;

  if (goal == Goal.maintain && initialDelta.abs() < 1.0) {
    return JourneyResult(
      status: JourneyStatus.maintenance,
      weeks: null,
      avgWeeklyChangeKg: 0,
      dailyIntakeCalories: dailyIntake,
      finalWeightKg: currentWeightKg,
      reason:
          'الهدف الحالي هو الثبات؛ اختر هدف نزول أو زيادة للوصول للوزن المستهدف.',
    );
  }

  final initialWeeklyChange = initialDelta * 7 / 7700;
  if (initialWeeklyChange.abs() < 1e-9) {
    return JourneyResult(
      status: JourneyStatus.maintenance,
      weeks: null,
      avgWeeklyChangeKg: 0,
      dailyIntakeCalories: dailyIntake,
      finalWeightKg: currentWeightKg,
      reason: 'السعرات المتناولة مساوية لسعرات الثبات ولا يوجد تغير في الوزن.',
    );
  }

  if (wantLoss && initialWeeklyChange >= 0) {
    return JourneyResult(
      status: JourneyStatus.impossible,
      weeks: null,
      avgWeeklyChangeKg: 0,
      dailyIntakeCalories: dailyIntake,
      finalWeightKg: currentWeightKg,
      reason:
          'لا يمكن النزول بالسعرات الحالية لأنها تساوي أو تزيد عن سعرات الثبات.',
    );
  }

  if (!wantLoss && initialWeeklyChange <= 0) {
    return JourneyResult(
      status: JourneyStatus.impossible,
      weeks: null,
      avgWeeklyChangeKg: 0,
      dailyIntakeCalories: dailyIntake,
      finalWeightKg: currentWeightKg,
      reason: 'لا يمكن زيادة الوزن بالسعرات الحالية لأنها أقل من سعرات الثبات.',
    );
  }

  var weight = currentWeightKg;
  var totalChange = 0.0;

  for (var week = 1; week <= maxWeeks; week++) {
    final currentTdee = bmr(
          sex: sex,
          weightKg: weight,
          heightCm: heightCm,
          age: age,
        ) *
        activity.factor;
    final weeklyChange = (dailyIntake - currentTdee) * 7 / 7700;

    if ((wantLoss && weeklyChange >= 0) || (!wantLoss && weeklyChange <= 0)) {
      return JourneyResult(
        status: JourneyStatus.impossible,
        weeks: null,
        avgWeeklyChangeKg: week > 1 ? totalChange / (week - 1) : 0,
        dailyIntakeCalories: dailyIntake,
        finalWeightKg: weight,
        reason:
            'توقف التغير عند ${weight.toStringAsFixed(1)} كجم قبل الوصول للهدف بالسعرات الحالية.',
      );
    }

    weight += weeklyChange;
    totalChange += weeklyChange;

    final reached =
        wantLoss ? weight <= targetWeightKg : weight >= targetWeightKg;
    if (reached) {
      return JourneyResult(
        status: JourneyStatus.reached,
        weeks: week,
        avgWeeklyChangeKg: totalChange / week,
        dailyIntakeCalories: dailyIntake,
        finalWeightKg: weight,
      );
    }
  }

  return JourneyResult(
    status: JourneyStatus.impossible,
    weeks: null,
    avgWeeklyChangeKg: totalChange / maxWeeks,
    dailyIntakeCalories: dailyIntake,
    finalWeightKg: weight,
    reason:
        'يتعذر الوصول للهدف خلال $maxWeeks أسبوع بالسعرات الحالية؛ يستقر الوزن قرب ${weight.toStringAsFixed(1)} كجم.',
  );
}

/// نتيجة حساب عدد الخطوات اليومية (المسافة، السعرات المحروقة، والوقت التقديري).
class StepsMetrics {
  const StepsMetrics({
    required this.steps,
    required this.dailyGoal,
    required this.distanceKm,
    required this.caloriesBurned,
    required this.activeMinutes,
    required this.goalPercent,
    required this.strideMeters,
    this.isExactSyncedDistance = false,
  });

  final int steps;
  final int dailyGoal;
  final double distanceKm;
  final int caloriesBurned;
  final int activeMinutes;
  final int goalPercent;

  /// Effective stride length in meters (calibrated from Health Connect or derived from height).
  final double strideMeters;

  /// True when [distanceKm] came directly from Health Connect (Samsung Health / Google Fit).
  final bool isExactSyncedDistance;
}

/// يحسب المسافة بالكيلومتر والسعرات المحروقة ومدة المشي التقريبية بناءً على
/// عدد الخطوات والطول والوزن والجنس، مع أولوية للأرقام المتزامنة من Health Connect
/// (Samsung Health / Google Fit) للحفاظ على نفس النسبة بين الخطوات والكيلومترات.
StepsMetrics calculateStepsMetrics({
  required int steps,
  required double weightKg,
  required double heightCm,
  required Sex sex,
  int dailyGoal = 8000,
  double? syncedDistanceKm,
  int? syncedActiveCalories,
  double? strideMetersOverride,
}) {
  final safeSteps = steps < 0 ? 0 : steps;
  final safeWeight = weightKg.isFinite && weightKg > 0 ? weightKg : 75.0;
  final safeHeight = heightCm.isFinite && heightCm > 0 ? heightCm : 170.0;
  final safeGoal = dailyGoal > 0 ? dailyGoal : 8000;

  final defaultStride = (safeHeight * (sex == Sex.male ? 0.415 : 0.413)) / 100.0;
  final hasSyncedDistance = syncedDistanceKm != null &&
      syncedDistanceKm.isFinite &&
      syncedDistanceKm > 0;
  final hasStrideOverride = strideMetersOverride != null &&
      strideMetersOverride.isFinite &&
      strideMetersOverride >= 0.40 &&
      strideMetersOverride <= 1.20;

  final double distanceKm;
  final double effectiveStride;
  if (hasSyncedDistance) {
    distanceKm = syncedDistanceKm;
    effectiveStride = safeSteps > 0
        ? ((syncedDistanceKm * 1000.0) / safeSteps).clamp(0.40, 1.20)
        : (hasStrideOverride ? strideMetersOverride : defaultStride);
  } else {
    effectiveStride = hasStrideOverride ? strideMetersOverride : defaultStride;
    distanceKm = (safeSteps * effectiveStride) / 1000.0;
  }

  final hasSyncedCalories =
      syncedActiveCalories != null && syncedActiveCalories > 0;
  // حرق المشي التقريبي ≈ 0.52 سعرة لكل كجم لكل كم لو Health Connect مبعتش السعرات النشطة.
  final caloriesBurned = hasSyncedCalories
      ? syncedActiveCalories
      : (distanceKm * safeWeight * 0.52).round();

  // سرعة مشي معتدلة ≈ 100 خطوة في الدقيقة.
  final activeMinutes = (safeSteps / 100).round();
  final goalPercent = ((safeSteps / safeGoal) * 100).round().clamp(0, 100);

  return StepsMetrics(
    steps: safeSteps,
    dailyGoal: safeGoal,
    distanceKm: distanceKm,
    caloriesBurned: caloriesBurned,
    activeMinutes: activeMinutes,
    goalPercent: goalPercent,
    strideMeters: effectiveStride,
    isExactSyncedDistance: hasSyncedDistance,
  );
}

/// يحسب عدد الخطوات المطلوبة لحرق عدد معين من السعرات الحرارية.
int stepsForCalories({
  required int targetCalories,
  required double weightKg,
  required double heightCm,
  required Sex sex,
  double? strideMetersOverride,
}) {
  if (targetCalories <= 0) return 0;
  final ref = calculateStepsMetrics(
    steps: 1000,
    weightKg: weightKg,
    heightCm: heightCm,
    sex: sex,
    strideMetersOverride: strideMetersOverride,
  );
  if (ref.caloriesBurned <= 0) return 0;
  return ((targetCalories / ref.caloriesBurned) * 1000).round();
}

/// Converts brisk walking duration in minutes into estimated step count (~100 steps/min).
int stepsFromWalkingMinutes(int minutes) {
  if (minutes <= 0) return 0;
  return minutes * 100;
}


