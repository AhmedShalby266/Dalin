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
        date: json['date'] as String,
        weight: (json['weight'] as num).toDouble(),
        waist: json['waist'] == null ? null : (json['waist'] as num).toDouble(),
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

class DailyLog {
  DailyLog({
    Map<String, int>? selectedOptions,
    Map<String, bool>? completedMeals,
    Map<String, int>? portions,
    this.water = 0,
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
    return DailyLog(
      selectedOptions: intMap(json['selectedOptions'], empty.selectedOptions),
      completedMeals: boolMap(json['completedMeals'], empty.completedMeals),
      portions: intMap(json['portions'], empty.portions),
      water: (json['water'] as num?)?.toInt() ?? 0,
      habits: boolMap(json['habits'], empty.habits),
    );
  }

  Map<String, dynamic> toJson() => {
        'selectedOptions': selectedOptions,
        'completedMeals': completedMeals,
        'portions': portions,
        'water': water,
        'habits': habits,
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
  })  : weightEntries = weightEntries ?? [],
        dailyLogs = dailyLogs ?? {};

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
      id: json['id'] as String,
      name: json['name'] as String? ?? '',
      startWeight: (json['startWeight'] as num).toDouble(),
      startDate: json['startDate'] as String,
      targetWeight: (json['targetWeight'] as num).toDouble(),
      activity: json['activity'] as String? ?? 'moderate',
      status: json['status'] as String? ?? 'active',
      weightEntries: (json['weightEntries'] as List? ?? [])
          .map((e) => WeightEntry.fromJson(
              e is Map<String, dynamic> ? e : Map<String, dynamic>.from(e as Map)))
          .toList(),
      dailyLogs: logs,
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
      };
}
