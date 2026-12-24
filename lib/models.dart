// DALIN-V12: extended models with shopping list, sleep, blood pressure, blood sugar, and optional health module flags.
/// Data models for the Dalin nutrition tracker.
/// All models serialize to/from JSON so a whole journey (or the whole app
/// state) can be exported, imported and stored in SharedPreferences.

class WeightEntry {
  WeightEntry({
    required this.date,
    required this.weight,
    this.waist,
    required this.energy,
    this.note = '',
  });

  /// ISO date, e.g. '2026-07-15'.
  final String date;
  final double weight;

  /// Waist circumference in cm, optional.
  final double? waist;

  /// Energy code: 'start' | 'excellent' | 'very_good' | 'average' | 'tired'.
  final String energy;
  final String note;

  factory WeightEntry.fromJson(Map<String, dynamic> json) => WeightEntry(
        date: json['date']?.toString() ?? '',
        weight: (json['weight'] as num?)?.toDouble() ?? 0,
        waist: (json['waist'] as num?)?.toDouble(),
        energy: json['energy'] as String? ?? 'excellent',
        note: json['note'] as String? ?? '',
      );

  Map<String, dynamic> toJson() => {
        'date': date,
        'weight': weight,
        'waist': waist,
        'energy': energy,
        'note': note,
      };
}

/// One custom meal, Egyptian food entry, or quick snack logged outside the fixed templates.
class CustomMealEntry {
  CustomMealEntry({
    required this.id,
    required this.name,
    this.proteinGrams = 0,
    this.carbsGrams = 0,
    this.fatGrams = 0,
    this.calories = 0,
    this.grams,
    this.mealSlot = 'snack',
  });

  final String id;
  final String name;
  final int proteinGrams;
  final int carbsGrams;
  final int fatGrams;
  final int calories;

  /// Optional logged weight in grams (e.g. from the Egyptian food database).
  final double? grams;

  /// Meal slot: 'breakfast' | 'lunch' | 'dinner' | 'snack'.
  final String mealSlot;

  factory CustomMealEntry.fromJson(Map<String, dynamic> json) =>
      CustomMealEntry(
        id: json['id'] as String? ??
            'cm-${DateTime.now().microsecondsSinceEpoch}',
        name: json['name'] as String? ?? '',
        proteinGrams: (json['proteinGrams'] as num?)?.toInt() ?? 0,
        carbsGrams: (json['carbsGrams'] as num?)?.toInt() ?? 0,
        fatGrams: (json['fatGrams'] as num?)?.toInt() ?? 0,
        calories: (json['calories'] as num?)?.toInt() ?? 0,
        grams: (json['grams'] as num?)?.toDouble(),
        mealSlot: json['mealSlot'] as String? ?? 'snack',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'proteinGrams': proteinGrams,
        if (carbsGrams > 0) 'carbsGrams': carbsGrams,
        if (fatGrams > 0) 'fatGrams': fatGrams,
        'calories': calories,
        if (grams != null) 'grams': grams,
        if (mealSlot != 'snack') 'mealSlot': mealSlot,
      };
}

class DailyLog {
  DailyLog({
    Map<String, int>? selectedOptions,
    Map<String, bool>? completedMeals,
    Map<String, int>? portions,
    this.water = 0,
    this.steps = 0,
    this.syncedDistanceKm,
    this.syncedActiveCalories,
    this.stepsSource,
    List<CustomMealEntry>? customMeals,
    Map<String, bool>? habits,
  })  : selectedOptions = selectedOptions ??
            {
              'preworkout': 0,
              'breakfast': 0,
              'lunch': 0,
              'dinner': 0,
            },
        completedMeals = completedMeals ??
            {
              'preworkout': false,
              'breakfast': false,
              'lunch': false,
              'dinner': false,
            },
        portions = portions ??
            {
              'protein': 0,
              'carb': 0,
              'fat': 0,
            },
        customMeals = customMeals ?? [],
        habits = habits ??
            {
              'noSeedOils': false,
              'noAddedSugar': false,
              'workout': false,
            };

  /// Index of the chosen alternative for each meal id.
  final Map<String, int> selectedOptions;

  /// Whether each meal was marked done.
  final Map<String, bool> completedMeals;

  /// Portion counters: protein / carb / fat.
  final Map<String, int> portions;

  /// Water cups drunk today (goal: 8).
  int water;

  /// Daily step count (default goal: 8,000 steps).
  int steps;

  /// Exact distance in km synced from Health Connect (Samsung Health / Google Fit).
  /// Null when steps were entered manually without a synced distance.
  double? syncedDistanceKm;

  /// Exact active calories burned synced from Health Connect, when provided.
  int? syncedActiveCalories;

  /// Friendly origin of synced steps: 'samsung_health' | 'google_fit' | 'samsung_and_fit' | 'health_connect'.
  String? stepsSource;

  /// Extra quick meals or snacks logged today.
  final List<CustomMealEntry> customMeals;

  /// Habits: noSeedOils, noAddedSugar, workout.
  final Map<String, bool> habits;

  int get mealsDone => completedMeals.values.where((v) => v).length;
  int get habitsDone => habits.values.where((v) => v).length;

  factory DailyLog.fromJson(Map<String, dynamic> json) {
    Map<String, int> intMap(dynamic raw, Map<String, int> fallback) {
      if (raw is Map) {
        return raw.map((k, v) => MapEntry(k.toString(), (v as num).toInt()));
      }
      return Map<String, int>.from(fallback);
    }

    Map<String, bool> boolMap(dynamic raw, Map<String, bool> fallback) {
      if (raw is Map) {
        return raw.map((k, v) => MapEntry(k.toString(), v as bool));
      }
      return Map<String, bool>.from(fallback);
    }

    final empty = DailyLog();
    final rawCustom = json['customMeals'] as List? ?? const [];
    return DailyLog(
      selectedOptions: intMap(json['selectedOptions'], empty.selectedOptions),
      completedMeals: boolMap(json['completedMeals'], empty.completedMeals),
      portions: intMap(json['portions'], empty.portions),
      water: (json['water'] as num?)?.toInt() ?? 0,
      steps: (json['steps'] as num?)?.toInt() ?? 0,
      syncedDistanceKm: (json['syncedDistanceKm'] as num?)?.toDouble(),
      syncedActiveCalories: (json['syncedActiveCalories'] as num?)?.toInt(),
      stepsSource: json['stepsSource'] as String?,
      customMeals: rawCustom
          .map((e) => CustomMealEntry.fromJson(
              e is Map<String, dynamic> ? e : Map<String, dynamic>.from(e as Map)))
          .toList(),
      habits: boolMap(json['habits'], empty.habits),
    );
  }

  Map<String, dynamic> toJson() => {
        'selectedOptions': selectedOptions,
        'completedMeals': completedMeals,
        'portions': portions,
        'water': water,
        'steps': steps,
        if (syncedDistanceKm != null) 'syncedDistanceKm': syncedDistanceKm,
        if (syncedActiveCalories != null)
          'syncedActiveCalories': syncedActiveCalories,
        if (stepsSource != null) 'stepsSource': stepsSource,
        if (customMeals.isNotEmpty)
          'customMeals': customMeals.map((e) => e.toJson()).toList(),
        'habits': habits,
      };
}

/// One shopping list item (weekly groceries).
class ShoppingItem {
  ShoppingItem({
    required this.id,
    required this.name,
    this.quantity = '',
    this.checked = false,
  });

  final String id;
  String name;
  String quantity;
  bool checked;

  factory ShoppingItem.fromJson(Map<String, dynamic> json) => ShoppingItem(
        id: json['id'] as String? ??
            'shop-${DateTime.now().microsecondsSinceEpoch}',
        name: json['name'] as String? ?? '',
        quantity: json['quantity'] as String? ?? '',
        checked: json['checked'] as bool? ?? false,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'quantity': quantity,
        'checked': checked,
      };
}

/// One night's sleep record.
class SleepEntry {
  SleepEntry({
    required this.date,
    required this.durationMinutes,
    this.bedtimeHour = 22,
    this.bedtimeMinute = 30,
    this.quality = 'good',
  });

  /// ISO date ('yyyy-MM-dd').
  final String date;
  final int durationMinutes;
  final int bedtimeHour;
  final int bedtimeMinute;

  /// 'good' | 'fair' | 'poor'
  final String quality;

  factory SleepEntry.fromJson(Map<String, dynamic> json) => SleepEntry(
        date: json['date']?.toString() ?? '',
        durationMinutes: (json['durationMinutes'] as num?)?.toInt() ?? 420,
        bedtimeHour: (json['bedtimeHour'] as num?)?.toInt() ?? 22,
        bedtimeMinute: (json['bedtimeMinute'] as num?)?.toInt() ?? 30,
        quality: json['quality'] as String? ?? 'good',
      );

  Map<String, dynamic> toJson() => {
        'date': date,
        'durationMinutes': durationMinutes,
        'bedtimeHour': bedtimeHour,
        'bedtimeMinute': bedtimeMinute,
        'quality': quality,
      };
}

/// One blood pressure reading (tracking only, not diagnosis).
class BloodPressureEntry {
  BloodPressureEntry({
    required this.id,
    required this.dateTimeIso,
    required this.systolic,
    required this.diastolic,
    this.context = 'before_breakfast',
    this.note = '',
  });

  final String id;
  final String dateTimeIso;
  final int systolic;
  final int diastolic;

  /// 'before_breakfast' | 'after_meal' | 'evening' | 'rest'
  final String context;
  final String note;

  factory BloodPressureEntry.fromJson(Map<String, dynamic> json) =>
      BloodPressureEntry(
        id: json['id'] as String? ??
            'bp-${DateTime.now().microsecondsSinceEpoch}',
        dateTimeIso: json['dateTimeIso'] as String? ??
            DateTime.now().toIso8601String(),
        systolic: (json['systolic'] as num?)?.toInt() ?? 120,
        diastolic: (json['diastolic'] as num?)?.toInt() ?? 80,
        context: json['context'] as String? ?? 'before_breakfast',
        note: json['note'] as String? ?? '',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'dateTimeIso': dateTimeIso,
        'systolic': systolic,
        'diastolic': diastolic,
        'context': context,
        'note': note,
      };
}

/// One blood sugar reading in mg/dL (tracking only, not diagnosis).
class BloodSugarEntry {
  BloodSugarEntry({
    required this.id,
    required this.dateTimeIso,
    required this.valueMgDl,
    this.timing = 'fasting',
    this.note = '',
  });

  final String id;
  final String dateTimeIso;
  final int valueMgDl;

  /// 'fasting' | 'post_meal' | 'random'
  final String timing;
  final String note;

  factory BloodSugarEntry.fromJson(Map<String, dynamic> json) =>
      BloodSugarEntry(
        id: json['id'] as String? ??
            'bs-${DateTime.now().microsecondsSinceEpoch}',
        dateTimeIso: json['dateTimeIso'] as String? ??
            DateTime.now().toIso8601String(),
        valueMgDl: (json['valueMgDl'] as num?)?.toInt() ?? 100,
        timing: json['timing'] as String? ?? 'fasting',
        note: json['note'] as String? ?? '',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'dateTimeIso': dateTimeIso,
        'valueMgDl': valueMgDl,
        'timing': timing,
        'note': note,
      };
}

/// Visibility toggles for optional extra health modules.
class HealthModulesConfig {
  HealthModulesConfig({
    this.sleepEnabled = true,
    this.bloodPressureEnabled = true,
    this.bloodSugarEnabled = true,
    this.fastingEnabled = true,
  });

  bool sleepEnabled;
  bool bloodPressureEnabled;
  bool bloodSugarEnabled;
  bool fastingEnabled;

  factory HealthModulesConfig.fromJson(Map<String, dynamic>? json) {
    if (json == null) return HealthModulesConfig();
    return HealthModulesConfig(
      sleepEnabled: json['sleepEnabled'] as bool? ?? true,
      bloodPressureEnabled: json['bloodPressureEnabled'] as bool? ?? true,
      bloodSugarEnabled: json['bloodSugarEnabled'] as bool? ?? true,
      fastingEnabled: json['fastingEnabled'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
        'sleepEnabled': sleepEnabled,
        'bloodPressureEnabled': bloodPressureEnabled,
        'bloodSugarEnabled': bloodSugarEnabled,
        'fastingEnabled': fastingEnabled,
      };
}

/// One completed intermittent fasting session.
class FastingSession {
  FastingSession({
    required this.startIso,
    required this.endIso,
    required this.targetHours,
  });

  final String startIso;
  final String endIso;
  final int targetHours;

  int get durationMinutes {
    final s = DateTime.tryParse(startIso);
    final e = DateTime.tryParse(endIso);
    if (s == null || e == null) return 0;
    return e.difference(s).inMinutes.clamp(0, 60 * 72);
  }

  bool get completed => durationMinutes >= targetHours * 60;

  factory FastingSession.fromJson(Map<String, dynamic> json) => FastingSession(
        startIso: json['startIso'] as String? ?? '',
        endIso: json['endIso'] as String? ?? '',
        targetHours: (json['targetHours'] as num?)?.toInt() ?? 16,
      );

  Map<String, dynamic> toJson() => {
        'startIso': startIso,
        'endIso': endIso,
        'targetHours': targetHours,
      };
}

/// Persisted intermittent fasting timer state & history.
class FastingConfig {
  FastingConfig({
    this.targetHours = 16,
    this.activeStartIso,
    List<FastingSession>? history,
  }) : history = history ?? [];

  /// Target fasting window in hours (e.g., 14, 16, 18, 20).
  int targetHours;

  /// ISO timestamp when the current fast started, or null if not fasting.
  String? activeStartIso;

  /// Completed fasting sessions (newest last).
  final List<FastingSession> history;

  bool get isFasting => activeStartIso != null && activeStartIso!.isNotEmpty;

  factory FastingConfig.fromJson(Map<String, dynamic>? json) {
    if (json == null) return FastingConfig();
    final rawHist = json['history'] as List? ?? const [];
    return FastingConfig(
      targetHours: ((json['targetHours'] as num?)?.toInt() ?? 16).clamp(12, 24),
      activeStartIso: json['activeStartIso'] as String?,
      history: rawHist
          .whereType<Map>()
          .map((e) => FastingSession.fromJson(
              e is Map<String, dynamic> ? e : Map<String, dynamic>.from(e)))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'targetHours': targetHours,
        if (activeStartIso != null) 'activeStartIso': activeStartIso,
        if (history.isNotEmpty)
          'history': history.map((e) => e.toJson()).toList(),
      };
}

/// User body measurements and preferences shared between Home and Calculator.
class CalculatorProfile {
  CalculatorProfile({
    this.sex = 'male',
    this.age = 35,
    this.heightCm = 175,
    this.waistCm = 93,
    this.neckCm = 40,
    this.hipCm = 100,
    this.goal = 'lose',
    this.dailyStepsGoal = 8000,
    this.calibratedStrideMeters,
  });

  /// 'male' | 'female'
  String sex;
  int age;
  double heightCm;
  double waistCm;
  double neckCm;
  double hipCm;

  /// 'loseFast' | 'lose' | 'maintain' | 'gain'
  String goal;
  int dailyStepsGoal;

  /// Calibrated stride length (meters) learned from Health Connect synced
  /// steps & distance so manual entries keep the exact same steps-to-km ratio.
  double? calibratedStrideMeters;

  factory CalculatorProfile.fromJson(Map<String, dynamic>? json) {
    if (json == null) return CalculatorProfile();
    return CalculatorProfile(
      sex: json['sex'] as String? ?? 'male',
      age: (json['age'] as num?)?.toInt() ?? 35,
      heightCm: (json['heightCm'] as num?)?.toDouble() ?? 175,
      waistCm: (json['waistCm'] as num?)?.toDouble() ?? 93,
      neckCm: (json['neckCm'] as num?)?.toDouble() ?? 40,
      hipCm: (json['hipCm'] as num?)?.toDouble() ?? 100,
      goal: json['goal'] as String? ?? 'lose',
      dailyStepsGoal: (json['dailyStepsGoal'] as num?)?.toInt() ?? 8000,
      calibratedStrideMeters:
          (json['calibratedStrideMeters'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
        'sex': sex,
        'age': age,
        'heightCm': heightCm,
        'waistCm': waistCm,
        'neckCm': neckCm,
        'hipCm': hipCm,
        'goal': goal,
        'dailyStepsGoal': dailyStepsGoal,
        if (calibratedStrideMeters != null)
          'calibratedStrideMeters': calibratedStrideMeters,
      };
}

/// One person's weight-loss journey. Journeys are fully independent:
/// each has its own weight history and daily logs, and starting a new
/// journey never deletes or touches any other journey.
class Journey {
  Journey({
    required this.id,
    required this.name,
    required this.startWeight,
    required this.startDate,
    required this.targetWeight,
    this.activity = 'moderate',
    this.status = 'active',
    List<WeightEntry>? weightEntries,
    Map<String, DailyLog>? dailyLogs,
    List<SleepEntry>? sleepEntries,
    List<BloodPressureEntry>? bloodPressureEntries,
    List<BloodSugarEntry>? bloodSugarEntries,
  })  : weightEntries = weightEntries ?? [],
        dailyLogs = dailyLogs ?? {},
        sleepEntries = sleepEntries ?? [],
        bloodPressureEntries = bloodPressureEntries ?? [],
        bloodSugarEntries = bloodSugarEntries ?? [];

  final String id;
  String name;
  double startWeight;

  /// ISO date the journey started, e.g. '2026-07-15'.
  String startDate;
  double targetWeight;

  /// Activity level: 'light' | 'moderate' | 'high'.
  String activity;

  /// 'active' | 'completed'.
  String status;

  final List<WeightEntry> weightEntries;

  /// Keyed by ISO date ('yyyy-MM-dd').
  final Map<String, DailyLog> dailyLogs;

  /// Optional sleep logs keyed by date (newest or sorted by date).
  final List<SleepEntry> sleepEntries;

  /// Optional blood pressure readings.
  final List<BloodPressureEntry> bloodPressureEntries;

  /// Optional blood sugar readings.
  final List<BloodSugarEntry> bloodSugarEntries;

  bool get isCompleted => status == 'completed';

  /// Current weight = latest weigh-in, falling back to the start weight.
  double get currentWeight {
    if (weightEntries.isEmpty) return startWeight;
    final sorted = List<WeightEntry>.from(weightEntries)
      ..sort((a, b) => a.date.compareTo(b.date));
    return sorted.last.weight;
  }

  factory Journey.fromJson(Map<String, dynamic> json) {
    final logs = <String, DailyLog>{};
    final rawLogs = json['dailyLogs'];
    if (rawLogs is Map) {
      rawLogs.forEach((key, value) {
        if (value is Map<String, dynamic>) {
          logs[key.toString()] = DailyLog.fromJson(value);
        } else if (value is Map) {
          logs[key.toString()] =
              DailyLog.fromJson(Map<String, dynamic>.from(value));
        }
      });
    }
    return Journey(
      id: json['id']?.toString() ??
          'journey-${DateTime.now().millisecondsSinceEpoch}',
      name: json['name'] as String? ?? '',
      startWeight: (json['startWeight'] as num?)?.toDouble() ?? 80,
      startDate: json['startDate']?.toString() ?? '',
      targetWeight: (json['targetWeight'] as num?)?.toDouble() ?? 70,
      activity: json['activity'] as String? ?? 'moderate',
      status: json['status'] as String? ?? 'active',
      weightEntries: (json['weightEntries'] as List? ?? [])
          .whereType<Map>()
          .map((e) => WeightEntry.fromJson(
              e is Map<String, dynamic>
                  ? e
                  : Map<String, dynamic>.from(e)))
          .toList(),
      dailyLogs: logs,
      sleepEntries: (json['sleepEntries'] as List? ?? [])
          .whereType<Map>()
          .map((e) => SleepEntry.fromJson(
              e is Map<String, dynamic>
                  ? e
                  : Map<String, dynamic>.from(e)))
          .toList(),
      bloodPressureEntries: (json['bloodPressureEntries'] as List? ?? [])
          .whereType<Map>()
          .map((e) => BloodPressureEntry.fromJson(
              e is Map<String, dynamic>
                  ? e
                  : Map<String, dynamic>.from(e)))
          .toList(),
      bloodSugarEntries: (json['bloodSugarEntries'] as List? ?? [])
          .whereType<Map>()
          .map((e) => BloodSugarEntry.fromJson(
              e is Map<String, dynamic>
                  ? e
                  : Map<String, dynamic>.from(e)))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'startWeight': startWeight,
        'startDate': startDate,
        'targetWeight': targetWeight,
        'activity': activity,
        'status': status,
        'weightEntries': weightEntries.map((e) => e.toJson()).toList(),
        'dailyLogs': dailyLogs.map((k, v) => MapEntry(k, v.toJson())),
        'sleepEntries': sleepEntries.map((e) => e.toJson()).toList(),
        'bloodPressureEntries':
            bloodPressureEntries.map((e) => e.toJson()).toList(),
        'bloodSugarEntries':
            bloodSugarEntries.map((e) => e.toJson()).toList(),
      };
}
