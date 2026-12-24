// DALIN-V12: persisted onboarding flag, last backup timestamp, shopping list, sleep/BP/sugar trackers, and optional health module toggles.
// DALIN-CALC-V3: calculator + ported code fixes on Ahmed current lib (2026-12-18).
// App state: journeys, selected journey, language, persistence.
//
// One [AppState] holds every journey. Journeys are fully independent and
// starting a new one never deletes or touches another journey.
// State is saved as JSON in SharedPreferences under 'dalin_state_v1'.

import 'dart:async' show unawaited;
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/seed_data.dart';
import '../l10n/app_strings.dart';
import '../logic.dart';
import '../models.dart';
import '../services/health_connect_service.dart';
import '../streak/widget_sync.dart';

class AppState extends ChangeNotifier {
  AppState({
    required List<Journey> journeys,
    required this.selectedJourneyId,
    required this.language,
    this.onboardingCompleted = false,
    this.lastBackupIso,
    this.healthConnectAutoSync = false,
    this.lastHealthSyncIso,
    HealthModulesConfig? healthModules,
    CalculatorProfile? calculatorProfile,
    FastingConfig? fasting,
    List<ShoppingItem>? shoppingList,
    List<String>? favoriteFoodIds,
    this.sleepGoalMinutes = 480,
    this.bedtimeHour = 22,
    this.bedtimeMinute = 30,
    this.bpReminderEnabled = false,
    this.bpReminderHour = 9,
    this.bpReminderMinute = 0,
  })  : _journeys = journeys,
        healthModules = healthModules ?? HealthModulesConfig(),
        calculatorProfile = calculatorProfile ?? CalculatorProfile(),
        fasting = fasting ?? FastingConfig(),
        _shoppingList =
            shoppingList ?? defaultShoppingItems(ar: language == 'ar'),
        _favoriteFoodIds = List<String>.from(
          favoriteFoodIds ?? defaultFavoriteFoodIds,
        );

  static const String storageKey = 'dalin_state_v1';
  static const List<String> defaultFavoriteFoodIds = [
    'eg_foul_plain',
    'eg_baladi_bread',
    'eg_boiled_egg',
    'eg_qareesh',
    'eg_chicken_breast',
  ];

  final List<Journey> _journeys;
  String selectedJourneyId;
  String language; // 'ar' or 'en'
  bool onboardingCompleted;
  String? lastBackupIso;
  bool healthConnectAutoSync;
  String? lastHealthSyncIso;
  final HealthModulesConfig healthModules;
  final CalculatorProfile calculatorProfile;
  final FastingConfig fasting;
  final List<ShoppingItem> _shoppingList;
  final List<String> _favoriteFoodIds;

  // Sleep & BP tracker preferences.
  int sleepGoalMinutes;
  int bedtimeHour;
  int bedtimeMinute;
  bool bpReminderEnabled;
  int bpReminderHour;
  int bpReminderMinute;

  List<Journey> get journeys => List<Journey>.unmodifiable(_journeys);

  List<ShoppingItem> get shoppingList =>
      List<ShoppingItem>.unmodifiable(_shoppingList);

  List<String> get favoriteFoodIds => List<String>.unmodifiable(_favoriteFoodIds);

  bool isFavoriteFood(String foodId) => _favoriteFoodIds.contains(foodId);

  Strings get strings => Strings(language);

  Journey get currentJourney {
    return _journeys.firstWhere(
      (j) => j.id == selectedJourneyId,
      orElse: () => _journeys.first,
    );
  }

  static Future<AppState> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(storageKey);
    if (raw != null) {
      try {
        final data = jsonDecode(raw) as Map<String, dynamic>;
        final journeys = (data['journeys'] as List? ?? [])
            .map((e) => Journey.fromJson(e is Map<String, dynamic>
                ? e
                : Map<String, dynamic>.from(e as Map)))
            .toList();
        if (journeys.isNotEmpty) {
          final lang = data['language'] as String? ?? 'ar';
          final rawShopping = data['shoppingList'] as List?;
          final shopping = rawShopping != null
              ? rawShopping
                  .map((e) => ShoppingItem.fromJson(e is Map<String, dynamic>
                      ? e
                      : Map<String, dynamic>.from(e as Map)))
                  .toList()
              : defaultShoppingItems(ar: lang == 'ar');
          final rawFavs = data['favoriteFoodIds'] as List?;
          final favs = rawFavs != null
              ? rawFavs.map((e) => e.toString()).toList()
              : null;
          final rawModules = data['healthModules'];
          final modules = HealthModulesConfig.fromJson(
            rawModules is Map<String, dynamic>
                ? rawModules
                : (rawModules is Map
                    ? Map<String, dynamic>.from(rawModules)
                    : null),
          );
          final rawProfile = data['calculatorProfile'];
          final profile = CalculatorProfile.fromJson(
            rawProfile is Map<String, dynamic>
                ? rawProfile
                : (rawProfile is Map
                    ? Map<String, dynamic>.from(rawProfile)
                    : null),
          );
          final rawFasting = data['fasting'];
          final fastingCfg = FastingConfig.fromJson(
            rawFasting is Map<String, dynamic>
                ? rawFasting
                : (rawFasting is Map
                    ? Map<String, dynamic>.from(rawFasting)
                    : null),
          );
          return AppState(
            journeys: journeys,
            selectedJourneyId:
                data['selectedJourneyId'] as String? ?? journeys.first.id,
            language: lang,
            onboardingCompleted: data['onboardingCompleted'] as bool? ?? false,
            lastBackupIso: data['lastBackupIso'] as String?,
            healthConnectAutoSync:
                data['healthConnectAutoSync'] as bool? ?? false,
            lastHealthSyncIso: data['lastHealthSyncIso'] as String?,
            healthModules: modules,
            calculatorProfile: profile,
            fasting: fastingCfg,
            shoppingList: shopping,
            favoriteFoodIds: favs,
            sleepGoalMinutes:
                (data['sleepGoalMinutes'] as num?)?.toInt() ?? 480,
            bedtimeHour: (data['bedtimeHour'] as num?)?.toInt() ?? 22,
            bedtimeMinute: (data['bedtimeMinute'] as num?)?.toInt() ?? 30,
            bpReminderEnabled: data['bpReminderEnabled'] as bool? ?? false,
            bpReminderHour: (data['bpReminderHour'] as num?)?.toInt() ?? 9,
            bpReminderMinute: (data['bpReminderMinute'] as num?)?.toInt() ?? 0,
          );
        }
      } catch (_) {
        // Corrupt backup: fall through to the seeded default.
      }
    }
    final journey = defaultAhmedJourney();
    return AppState(
      journeys: [journey],
      selectedJourneyId: journey.id,
      language: 'ar',
      onboardingCompleted: false,
    );
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    final data = {
      'version': 3,
      'language': language,
      'selectedJourneyId': selectedJourneyId,
      'onboardingCompleted': onboardingCompleted,
      'lastBackupIso': lastBackupIso,
      'healthConnectAutoSync': healthConnectAutoSync,
      'lastHealthSyncIso': lastHealthSyncIso,
      'healthModules': healthModules.toJson(),
      'calculatorProfile': calculatorProfile.toJson(),
      'fasting': fasting.toJson(),
      'shoppingList': _shoppingList.map((e) => e.toJson()).toList(),
      'favoriteFoodIds': _favoriteFoodIds,
      'sleepGoalMinutes': sleepGoalMinutes,
      'bedtimeHour': bedtimeHour,
      'bedtimeMinute': bedtimeMinute,
      'bpReminderEnabled': bpReminderEnabled,
      'bpReminderHour': bpReminderHour,
      'bpReminderMinute': bpReminderMinute,
      'journeys': _journeys.map((j) => j.toJson()).toList(),
    };
    await prefs.setString(storageKey, jsonEncode(data));
  }

  Future<void> _saveAndNotify() async {
    await _persist();
    notifyListeners();
    unawaited(WidgetSync.sync(this));
  }

  Future<void> updateCalculatorProfile({
    String? sex,
    int? age,
    double? heightCm,
    double? waistCm,
    double? neckCm,
    double? hipCm,
    String? goal,
    int? dailyStepsGoal,
    double? calibratedStrideMeters,
    bool clearCalibratedStride = false,
  }) async {
    if (sex != null) calculatorProfile.sex = sex;
    if (age != null) calculatorProfile.age = age.clamp(12, 100);
    if (heightCm != null) calculatorProfile.heightCm = heightCm.clamp(100, 240);
    if (waistCm != null) calculatorProfile.waistCm = waistCm.clamp(40, 220);
    if (neckCm != null) calculatorProfile.neckCm = neckCm.clamp(20, 80);
    if (hipCm != null) calculatorProfile.hipCm = hipCm.clamp(50, 220);
    if (goal != null) calculatorProfile.goal = goal;
    if (dailyStepsGoal != null) {
      calculatorProfile.dailyStepsGoal = dailyStepsGoal.clamp(1000, 50000);
    }
    if (clearCalibratedStride) {
      calculatorProfile.calibratedStrideMeters = null;
    } else if (calibratedStrideMeters != null &&
        calibratedStrideMeters.isFinite) {
      calculatorProfile.calibratedStrideMeters =
          calibratedStrideMeters.clamp(0.40, 1.20);
    }
    await _saveAndNotify();
  }

  Future<void> setHealthConnectAutoSync(bool enabled) async {
    healthConnectAutoSync = enabled;
    await _saveAndNotify();
  }

  Future<void> setFastingTargetHours(int hours) async {
    fasting.targetHours = hours.clamp(12, 24);
    await _saveAndNotify();
  }

  Future<void> startFasting({DateTime? startTime}) async {
    fasting.activeStartIso = (startTime ?? DateTime.now()).toIso8601String();
    await _saveAndNotify();
  }

  Future<FastingSession?> endFasting({DateTime? endTime}) async {
    final startIso = fasting.activeStartIso;
    if (startIso == null) return null;
    final end = endTime ?? DateTime.now();
    final session = FastingSession(
      startIso: startIso,
      endIso: end.toIso8601String(),
      targetHours: fasting.targetHours,
    );
    fasting.activeStartIso = null;
    if (session.durationMinutes >= 30) {
      fasting.history.add(session);
      if (fasting.history.length > 30) {
        fasting.history.removeRange(0, fasting.history.length - 30);
      }
    }
    await _saveAndNotify();
    return session;
  }

  // ---------- onboarding & preferences ----------

  Future<void> completeOnboarding() async {
    onboardingCompleted = true;
    await _saveAndNotify();
  }

  Future<void> reopenOnboarding() async {
    onboardingCompleted = false;
    await _saveAndNotify();
  }

  Future<void> markBackupNow() async {
    lastBackupIso = DateTime.now().toIso8601String();
    await _saveAndNotify();
  }

  Future<void> setHealthModule({
    bool? sleepEnabled,
    bool? bloodPressureEnabled,
    bool? bloodSugarEnabled,
    bool? fastingEnabled,
  }) async {
    if (sleepEnabled != null) healthModules.sleepEnabled = sleepEnabled;
    if (bloodPressureEnabled != null) {
      healthModules.bloodPressureEnabled = bloodPressureEnabled;
    }
    if (bloodSugarEnabled != null) {
      healthModules.bloodSugarEnabled = bloodSugarEnabled;
    }
    if (fastingEnabled != null) {
      healthModules.fastingEnabled = fastingEnabled;
    }
    await _saveAndNotify();
  }

  Future<void> setSleepPrefs({
    int? goalMinutes,
    int? bedtimeHour,
    int? bedtimeMinute,
  }) async {
    if (goalMinutes != null) sleepGoalMinutes = goalMinutes.clamp(240, 720);
    if (bedtimeHour != null) this.bedtimeHour = bedtimeHour.clamp(0, 23);
    if (bedtimeMinute != null) this.bedtimeMinute = bedtimeMinute.clamp(0, 59);
    await _saveAndNotify();
  }

  Future<void> setBpReminder({
    required bool enabled,
    int? hour,
    int? minute,
  }) async {
    bpReminderEnabled = enabled;
    if (hour != null) bpReminderHour = hour.clamp(0, 23);
    if (minute != null) bpReminderMinute = minute.clamp(0, 59);
    await _saveAndNotify();
  }

  // ---------- language ----------

  Future<void> setLanguage(String lang) async {
    if (lang != 'ar' && lang != 'en') return;
    language = lang;
    await _saveAndNotify();
  }

  Future<void> toggleLanguage() => setLanguage(language == 'ar' ? 'en' : 'ar');

  // ---------- shopping list ----------

  Future<void> toggleShoppingItem(String id) async {
    final idx = _shoppingList.indexWhere((e) => e.id == id);
    if (idx < 0) return;
    _shoppingList[idx].checked = !_shoppingList[idx].checked;
    await _saveAndNotify();
  }

  Future<void> addShoppingItem({
    required String name,
    String quantity = '',
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _shoppingList.add(
      ShoppingItem(
        id: 'shop-${DateTime.now().microsecondsSinceEpoch}',
        name: trimmed,
        quantity: quantity.trim(),
      ),
    );
    await _saveAndNotify();
  }

  Future<void> addShoppingItemsBatch(List<String> names) async {
    final existing =
        _shoppingList.map((e) => e.name.trim().toLowerCase()).toSet();
    var added = false;
    var counter = 0;
    for (final raw in names) {
      final cleaned = raw.trim();
      if (cleaned.isEmpty) continue;
      if (existing.contains(cleaned.toLowerCase())) continue;
      _shoppingList.add(
        ShoppingItem(
          id: 'shop-${DateTime.now().microsecondsSinceEpoch}-${counter++}',
          name: cleaned,
          quantity: language == 'ar' ? 'من وصفة' : 'From recipe',
        ),
      );
      existing.add(cleaned.toLowerCase());
      added = true;
    }
    if (added) {
      await _saveAndNotify();
    }
  }

  Future<void> deleteShoppingItem(String id) async {
    _shoppingList.removeWhere((e) => e.id == id);
    await _saveAndNotify();
  }

  Future<void> clearCheckedShoppingItems() async {
    _shoppingList.removeWhere((e) => e.checked);
    await _saveAndNotify();
  }

  // ---------- sleep, blood pressure, blood sugar ----------

  Future<void> upsertSleepEntry(String journeyId, SleepEntry entry) async {
    final index = _journeys.indexWhere((e) => e.id == journeyId);
    if (index < 0) return;
    final list = _journeys[index].sleepEntries;
    list.removeWhere((e) => e.date == entry.date);
    list.add(entry);
    list.sort((a, b) => a.date.compareTo(b.date));
    await _saveAndNotify();
  }

  Future<void> addBloodPressureEntry(
    String journeyId,
    BloodPressureEntry entry,
  ) async {
    final index = _journeys.indexWhere((e) => e.id == journeyId);
    if (index < 0) return;
    final list = _journeys[index].bloodPressureEntries;
    list.add(entry);
    list.sort((a, b) => a.dateTimeIso.compareTo(b.dateTimeIso));
    await _saveAndNotify();
  }

  Future<void> deleteBloodPressureEntry(String journeyId, String id) async {
    final index = _journeys.indexWhere((e) => e.id == journeyId);
    if (index < 0) return;
    _journeys[index].bloodPressureEntries.removeWhere((e) => e.id == id);
    await _saveAndNotify();
  }

  Future<void> addBloodSugarEntry(
    String journeyId,
    BloodSugarEntry entry,
  ) async {
    final index = _journeys.indexWhere((e) => e.id == journeyId);
    if (index < 0) return;
    final list = _journeys[index].bloodSugarEntries;
    list.add(entry);
    list.sort((a, b) => a.dateTimeIso.compareTo(b.dateTimeIso));
    await _saveAndNotify();
  }

  Future<void> deleteBloodSugarEntry(String journeyId, String id) async {
    final index = _journeys.indexWhere((e) => e.id == journeyId);
    if (index < 0) return;
    _journeys[index].bloodSugarEntries.removeWhere((e) => e.id == id);
    await _saveAndNotify();
  }

  // ---------- journeys ----------

  Future<void> selectJourney(String id) async {
    if (_journeys.any((j) => j.id == id)) {
      selectedJourneyId = id;
      await _saveAndNotify();
    }
  }

  Future<Journey> createJourney({
    required String name,
    required double startWeight,
    required String startDate,
    required double targetWeight,
    required String activity,
  }) async {
    final journey = Journey(
      id: 'journey-${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      startWeight: startWeight,
      startDate: startDate,
      targetWeight: targetWeight,
      activity: activity,
      weightEntries: [
        WeightEntry(
          date: startDate,
          weight: startWeight,
          energy: 'start',
          note: '',
        ),
      ],
    );
    _journeys.add(journey);
    selectedJourneyId = journey.id;
    await _saveAndNotify();
    return journey;
  }

  Future<void> updateJourneySettings({
    required String journeyId,
    String? name,
    double? startWeight,
    String? startDate,
    double? targetWeight,
    String? activity,
  }) async {
    final index = _journeys.indexWhere((e) => e.id == journeyId);
    if (index < 0) return;
    final j = _journeys[index];
    if (name != null) j.name = name;
    if (startWeight != null) j.startWeight = startWeight;
    if (startDate != null) j.startDate = startDate;
    if (targetWeight != null) j.targetWeight = targetWeight;
    if (activity != null) j.activity = activity;
    await _saveAndNotify();
  }

  Future<void> completeJourney(String id) async {
    final index = _journeys.indexWhere((j) => j.id == id);
    if (index < 0) return;
    _journeys[index].status = 'completed';
    await _saveAndNotify();
  }

  Future<void> reopenJourney(String id) async {
    final index = _journeys.indexWhere((j) => j.id == id);
    if (index < 0) return;
    _journeys[index].status = 'active';
    await _saveAndNotify();
  }

  /// Deletes a journey. Refused when it is the only remaining journey.
  /// Returns false when the delete was refused.
  Future<bool> deleteJourney(String id) async {
    if (_journeys.length <= 1) return false;
    _journeys.removeWhere((j) => j.id == id);
    if (selectedJourneyId == id) {
      selectedJourneyId = _journeys.first.id;
    }
    await _saveAndNotify();
    return true;
  }

  /// Resets one journey back to the original file defaults
  /// (Ahmed: 104 kg start, 83 kg current, 76 kg target, the four
  /// historical weigh-ins, no daily logs). Other journeys are untouched.
  Future<void> resetJourney(String id) async {
    final index = _journeys.indexWhere((j) => j.id == id);
    if (index < 0) return;
    final fresh = defaultAhmedJourney();
    _journeys[index] = Journey(
      id: id,
      name: _journeys[index].name,
      startWeight: fresh.startWeight,
      startDate: fresh.startDate,
      targetWeight: fresh.targetWeight,
      activity: fresh.activity,
      status: 'active',
      weightEntries: fresh.weightEntries,
      dailyLogs: {},
      sleepEntries: [],
      bloodPressureEntries: [],
      bloodSugarEntries: [],
    );
    await _saveAndNotify();
  }

  // ---------- weight entries ----------

  Future<void> addWeightEntry(String journeyId, WeightEntry entry) async {
    final index = _journeys.indexWhere((e) => e.id == journeyId);
    if (index < 0) return;
    final j = _journeys[index];
    j.weightEntries.removeWhere((e) => e.date == entry.date);
    j.weightEntries.add(entry);
    j.weightEntries.sort((a, b) => a.date.compareTo(b.date));
    await _saveAndNotify();
  }

  Future<void> deleteWeightEntry(String journeyId, String date) async {
    final index = _journeys.indexWhere((e) => e.id == journeyId);
    if (index < 0) return;
    final j = _journeys[index];
    j.weightEntries.removeWhere((e) => e.date == date);
    await _saveAndNotify();
  }

  // ---------- daily logs ----------

  DailyLog dailyLog(String journeyId, String dateKey) {
    final j = _journeys.firstWhere(
      (e) => e.id == journeyId,
      orElse: () => currentJourney,
    );
    return j.dailyLogs.putIfAbsent(dateKey, () => DailyLog());
  }

  Future<void> updateDailyLog(
    String journeyId,
    String dateKey,
    void Function(DailyLog log) update,
  ) async {
    final index = _journeys.indexWhere((e) => e.id == journeyId);
    if (index < 0) return;
    final log =
        _journeys[index].dailyLogs.putIfAbsent(dateKey, () => DailyLog());
    update(log);
    await _saveAndNotify();
  }

  /// Adjusts manual steps by [delta] while preserving the exact synced
  /// distance-per-step ratio when synced distance was previously present.
  Future<void> adjustDailySteps(
    String journeyId,
    String dateIso,
    int delta,
  ) async {
    await updateDailyLog(journeyId, dateIso, (log) {
      final prevSteps = log.steps;
      final nextSteps = (prevSteps + delta).clamp(0, 100000);
      final prevDist = log.syncedDistanceKm;
      final prevKcal = log.syncedActiveCalories;
      log.steps = nextSteps;

      if (nextSteps <= 0) {
        log.syncedDistanceKm = null;
        log.syncedActiveCalories = null;
        log.stepsSource = null;
      } else if (prevDist != null && prevDist > 0 && prevSteps > 0) {
        final ratioKmPerStep = prevDist / prevSteps;
        log.syncedDistanceKm = nextSteps * ratioKmPerStep;
        if (prevKcal != null && prevKcal > 0) {
          log.syncedActiveCalories =
              ((prevKcal / prevSteps) * nextSteps).round();
        }
      }
    });
  }

  /// Syncs steps, exact distance (km), and active calories for [dateIso]
  /// from Android Health Connect (Samsung Health / Google Fit).
  Future<HealthDailyActivity> syncHealthConnectForDate(
    String journeyId,
    String dateIso, {
    bool requestPermissionIfNeeded = false,
  }) async {
    final service = HealthConnectService.instance;
    final status = await service.getStatus();
    if (!status.isAvailable) {
      return HealthDailyActivity(
        synced: false,
        reason: status.needsInstall ? 'update_required' : 'unavailable',
      );
    }

    if (!status.hasPermissions) {
      if (!requestPermissionIfNeeded) {
        return const HealthDailyActivity(
          synced: false,
          reason: 'permission_required',
        );
      }
      final granted = await service.requestPermissions();
      if (!granted) {
        return const HealthDailyActivity(
          synced: false,
          reason: 'permission_required',
        );
      }
    }

    final day = DateTime.tryParse(dateIso) ?? DateTime.now();
    final activity = await service.readDailySummary(day);
    if (!activity.synced) {
      return activity;
    }

    final index = _journeys.indexWhere((j) => j.id == journeyId);
    if (index < 0) return activity;
    final log =
        _journeys[index].dailyLogs.putIfAbsent(dateIso, () => DailyLog());

    log.steps = activity.steps.clamp(0, 100000);
    log.syncedDistanceKm = activity.distanceKm;
    log.syncedActiveCalories = activity.activeCalories;
    log.stepsSource = activity.source ?? 'health_connect';

    // Calibrate the user's real stride length from synced steps & distance so
    // manual adjustments and Calculator match Samsung Health / Google Fit ratio.
    if (activity.steps >= 200 &&
        activity.distanceKm != null &&
        activity.distanceKm! > 0) {
      final learnedStride = (activity.distanceKm! * 1000.0) / activity.steps;
      if (learnedStride.isFinite &&
          learnedStride >= 0.40 &&
          learnedStride <= 1.20) {
        calculatorProfile.calibratedStrideMeters = learnedStride;
      }
    }

    healthConnectAutoSync = true;
    lastHealthSyncIso = DateTime.now().toIso8601String();
    await _saveAndNotify();
    return activity;
  }

  /// Syncs last night's sleep duration and latest body weight from Health Connect.
  Future<HealthSleepWeightSummary> syncSleepAndWeightFromHealthConnect(
    String journeyId, {
    bool requestPermissionIfNeeded = false,
  }) async {
    final service = HealthConnectService.instance;
    final status = await service.getStatus();
    if (!status.isAvailable) {
      return HealthSleepWeightSummary(
        synced: false,
        reason: status.needsInstall ? 'update_required' : 'unavailable',
      );
    }

    if (!status.hasSleep && !status.hasWeight) {
      if (!requestPermissionIfNeeded) {
        return const HealthSleepWeightSummary(
          synced: false,
          reason: 'permission_required',
        );
      }
      final granted = await service.requestPermissions();
      if (!granted) {
        return const HealthSleepWeightSummary(
          synced: false,
          reason: 'permission_required',
        );
      }
    }

    final summary = await service.readLatestSleepAndWeight();
    if (!summary.synced) return summary;

    final index = _journeys.indexWhere((j) => j.id == journeyId);
    if (index < 0) return summary;
    final journey = _journeys[index];
    var changed = false;

    if (summary.sleepMinutes != null && summary.sleepMinutes! > 0) {
      final todayIso = dateKey(DateTime.now());
      final mins = summary.sleepMinutes!.clamp(60, 1200);
      final quality = mins >= 420 ? 'good' : (mins >= 330 ? 'fair' : 'poor');
      journey.sleepEntries.removeWhere((e) => e.date == todayIso);
      journey.sleepEntries.add(
        SleepEntry(date: todayIso, durationMinutes: mins, quality: quality),
      );
      journey.sleepEntries.sort((a, b) => a.date.compareTo(b.date));
      changed = true;
    }

    if (summary.weightKg != null &&
        summary.weightKg! >= 30 &&
        summary.weightKg! <= 300) {
      final roundedWeight = double.parse(summary.weightKg!.toStringAsFixed(1));
      final wDate = dateKey(summary.weightDate ?? DateTime.now());
      final existingIdx =
          journey.weightEntries.indexWhere((e) => e.date == wDate);
      if (existingIdx >= 0) {
        if ((journey.weightEntries[existingIdx].weight - roundedWeight).abs() >=
            0.05) {
          final prev = journey.weightEntries[existingIdx];
          journey.weightEntries[existingIdx] = WeightEntry(
            date: prev.date,
            weight: roundedWeight,
            waist: prev.waist,
            energy: prev.energy,
            note: prev.note.isEmpty ? 'Health Connect' : prev.note,
          );
          changed = true;
        }
      } else {
        journey.weightEntries.add(
          WeightEntry(
            date: wDate,
            weight: roundedWeight,
            energy: 'excellent',
            note: 'Health Connect',
          ),
        );
        journey.weightEntries.sort((a, b) => a.date.compareTo(b.date));
        changed = true;
      }
    }

    if (changed) {
      lastHealthSyncIso = DateTime.now().toIso8601String();
      await _saveAndNotify();
    }
    return summary;
  }

  Future<void> addCustomMeal(
    String journeyId,
    String dateIso, {
    required String name,
    int proteinGrams = 0,
    int carbsGrams = 0,
    int fatGrams = 0,
    int calories = 0,
    double? grams,
    String mealSlot = 'snack',
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    const validSlots = {'breakfast', 'lunch', 'dinner', 'snack'};
    final safeSlot = validSlots.contains(mealSlot) ? mealSlot : 'snack';
    await updateDailyLog(journeyId, dateIso, (log) {
      log.customMeals.add(
        CustomMealEntry(
          id: 'cm-${DateTime.now().microsecondsSinceEpoch}',
          name: trimmed,
          proteinGrams: proteinGrams.clamp(0, 300),
          carbsGrams: carbsGrams.clamp(0, 600),
          fatGrams: fatGrams.clamp(0, 300),
          calories: calories.clamp(0, 5000),
          grams: (grams != null && grams.isFinite && grams > 0)
              ? grams.clamp(1.0, 5000.0)
              : null,
          mealSlot: safeSlot,
        ),
      );
    });
  }

  Future<void> deleteCustomMeal(
    String journeyId,
    String dateIso,
    String mealId,
  ) async {
    await updateDailyLog(journeyId, dateIso, (log) {
      log.customMeals.removeWhere((e) => e.id == mealId);
    });
  }

  Future<void> toggleFavoriteFood(String foodId) async {
    if (_favoriteFoodIds.contains(foodId)) {
      _favoriteFoodIds.remove(foodId);
    } else {
      _favoriteFoodIds.insert(0, foodId);
    }
    await _saveAndNotify();
  }

  String _previousDateIso(String dateIso) {
    final parsed = DateTime.tryParse(dateIso) ?? DateTime.now();
    return dateKey(DateTime(parsed.year, parsed.month, parsed.day - 1));
  }

  int yesterdayCustomMealsCount(String journeyId, String dateIso) {
    final index = _journeys.indexWhere((e) => e.id == journeyId);
    if (index < 0) return 0;
    final prevKey = _previousDateIso(dateIso);
    return _journeys[index].dailyLogs[prevKey]?.customMeals.length ?? 0;
  }

  /// Copies yesterday's logged custom foods into [dateIso], skipping items
  /// with the same name & grams already present today. Returns number copied.
  Future<int> copyYesterdayCustomMeals(
    String journeyId,
    String dateIso,
  ) async {
    final index = _journeys.indexWhere((e) => e.id == journeyId);
    if (index < 0) return 0;
    final journey = _journeys[index];
    final prevKey = _previousDateIso(dateIso);
    final prevMeals = journey.dailyLogs[prevKey]?.customMeals;
    if (prevMeals == null || prevMeals.isEmpty) return 0;

    final todayLog = journey.dailyLogs.putIfAbsent(dateIso, () => DailyLog());
    final existingSigs = todayLog.customMeals
        .map((m) => '${m.name}|${m.grams?.round() ?? 0}|${m.mealSlot}')
        .toSet();

    var copied = 0;
    final baseTs = DateTime.now().microsecondsSinceEpoch;
    for (final m in prevMeals) {
      final sig = '${m.name}|${m.grams?.round() ?? 0}|${m.mealSlot}';
      if (existingSigs.contains(sig)) continue;
      todayLog.customMeals.add(
        CustomMealEntry(
          id: 'cm-${baseTs + copied}',
          name: m.name,
          proteinGrams: m.proteinGrams,
          carbsGrams: m.carbsGrams,
          fatGrams: m.fatGrams,
          calories: m.calories,
          grams: m.grams,
          mealSlot: m.mealSlot,
        ),
      );
      existingSigs.add(sig);
      copied++;
    }
    if (copied > 0) {
      await _saveAndNotify();
    }
    return copied;
  }

  // ---------- export / import (current journey only) ----------

  String exportJourneyJson(String journeyId) {
    final j = _journeys.firstWhere(
      (e) => e.id == journeyId,
      orElse: () => currentJourney,
    );
    return const JsonEncoder.withIndent('  ').convert({
      'app': 'dalin',
      'version': 3,
      'exportedAt': DateTime.now().toIso8601String(),
      'journey': j.toJson(),
      'shoppingList': _shoppingList.map((e) => e.toJson()).toList(),
      'favoriteFoodIds': _favoriteFoodIds,
      'calculatorProfile': calculatorProfile.toJson(),
      'healthModules': healthModules.toJson(),
      'fasting': fasting.toJson(),
      'healthConnectAutoSync': healthConnectAutoSync,
      'sleepGoalMinutes': sleepGoalMinutes,
      'bedtimeHour': bedtimeHour,
      'bedtimeMinute': bedtimeMinute,
      'bpReminderEnabled': bpReminderEnabled,
      'bpReminderHour': bpReminderHour,
      'bpReminderMinute': bpReminderMinute,
    });
  }

  String exportJourneyCsv(String journeyId) {
    final j = _journeys.firstWhere(
      (e) => e.id == journeyId,
      orElse: () => currentJourney,
    );
    final buffer = StringBuffer();
    buffer.writeln('date,weight_kg,waist_cm,energy,note');
    final entries = List<WeightEntry>.from(j.weightEntries)
      ..sort((a, b) => a.date.compareTo(b.date));
    for (final e in entries) {
      final note = e.note.replaceAll('"', '""');
      buffer.writeln(
          '${e.date},${e.weight},${e.waist ?? ''},${e.energy},"$note"');
    }
    return buffer.toString();
  }

  /// Replaces one journey's data (and optional profile/settings) with an imported backup.
  /// Returns false when the JSON is not a valid Dalin backup.
  Future<bool> importJourneyJson(String journeyId, String rawJson) async {
    try {
      final decoded = jsonDecode(rawJson);
      if (decoded is! Map) return false;
      final data = Map<String, dynamic>.from(decoded);
      final rawJourney = data['journey'] ?? data;
      if (rawJourney is! Map) return false;
      final journeyMap = Map<String, dynamic>.from(rawJourney);
      final looksLikeJourney = journeyMap.containsKey('name') ||
          journeyMap.containsKey('dailyLogs') ||
          journeyMap.containsKey('weightEntries');
      if (!looksLikeJourney) return false;

      final imported = Journey.fromJson(journeyMap);
      final index = _journeys.indexWhere((j) => j.id == journeyId);
      if (index < 0) return false;
      // Keep the current journey id so the UI selection stays valid.
      _journeys[index] = Journey(
        id: journeyId,
        name: imported.name,
        startWeight: imported.startWeight,
        startDate: imported.startDate,
        targetWeight: imported.targetWeight,
        activity: imported.activity,
        status: imported.status,
        weightEntries: imported.weightEntries,
        dailyLogs: imported.dailyLogs,
        sleepEntries: imported.sleepEntries,
        bloodPressureEntries: imported.bloodPressureEntries,
        bloodSugarEntries: imported.bloodSugarEntries,
      );
      if (data['shoppingList'] is List) {
        _shoppingList
          ..clear()
          ..addAll(
            (data['shoppingList'] as List).map((e) => ShoppingItem.fromJson(
                e is Map<String, dynamic>
                    ? e
                    : Map<String, dynamic>.from(e as Map))),
          );
      }
      if (data['favoriteFoodIds'] is List) {
        _favoriteFoodIds
          ..clear()
          ..addAll(
            (data['favoriteFoodIds'] as List).map((e) => e.toString()),
          );
      }
      if (data['calculatorProfile'] is Map) {
        final p = CalculatorProfile.fromJson(
          Map<String, dynamic>.from(data['calculatorProfile'] as Map),
        );
        calculatorProfile
          ..sex = p.sex
          ..age = p.age
          ..heightCm = p.heightCm
          ..waistCm = p.waistCm
          ..neckCm = p.neckCm
          ..hipCm = p.hipCm
          ..goal = p.goal
          ..dailyStepsGoal = p.dailyStepsGoal
          ..calibratedStrideMeters = p.calibratedStrideMeters;
      }
      if (data['healthModules'] is Map) {
        final m = HealthModulesConfig.fromJson(
          Map<String, dynamic>.from(data['healthModules'] as Map),
        );
        healthModules
          ..sleepEnabled = m.sleepEnabled
          ..bloodPressureEnabled = m.bloodPressureEnabled
          ..bloodSugarEnabled = m.bloodSugarEnabled
          ..fastingEnabled = m.fastingEnabled;
      }
      if (data['fasting'] is Map) {
        final f = FastingConfig.fromJson(
          Map<String, dynamic>.from(data['fasting'] as Map),
        );
        fasting
          ..targetHours = f.targetHours
          ..activeStartIso = f.activeStartIso
          ..history.clear()
          ..history.addAll(f.history);
      }
      if (data['healthConnectAutoSync'] is bool) {
        healthConnectAutoSync = data['healthConnectAutoSync'] as bool;
      }
      if (data['sleepGoalMinutes'] is num) {
        sleepGoalMinutes =
            (data['sleepGoalMinutes'] as num).toInt().clamp(240, 720);
      }
      if (data['bedtimeHour'] is num) {
        bedtimeHour = (data['bedtimeHour'] as num).toInt().clamp(0, 23);
      }
      if (data['bedtimeMinute'] is num) {
        bedtimeMinute = (data['bedtimeMinute'] as num).toInt().clamp(0, 59);
      }
      if (data['bpReminderEnabled'] is bool) {
        bpReminderEnabled = data['bpReminderEnabled'] as bool;
      }
      if (data['bpReminderHour'] is num) {
        bpReminderHour = (data['bpReminderHour'] as num).toInt().clamp(0, 23);
      }
      if (data['bpReminderMinute'] is num) {
        bpReminderMinute =
            (data['bpReminderMinute'] as num).toInt().clamp(0, 59);
      }
      await _saveAndNotify();
      return true;
    } catch (_) {
      return false;
    }
  }
}

/// Provides [AppState] to the widget tree and rebuilds dependents
/// whenever the state notifies.
class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({
    super.key,
    required AppState state,
    required super.child,
  }) : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, 'AppStateScope not found in the widget tree');
    return scope!.notifier!;
  }
}
