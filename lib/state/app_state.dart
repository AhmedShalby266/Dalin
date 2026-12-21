// DALIN-CALC-V3: calculator + ported code fixes on Ahmed current lib (2026-12-18).
// App state: journeys, selected journey, language, persistence.
//
// One [AppState] holds every journey. Journeys are fully independent and
// starting a new one never deletes or touches another journey.
// State is saved as JSON in SharedPreferences under 'dalin_state_v1'.

import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/seed_data.dart';
import '../l10n/app_strings.dart';
import '../models.dart';

class AppState extends ChangeNotifier {
  AppState({
    required List<Journey> journeys,
    required this.selectedJourneyId,
    required this.language,
  }) : _journeys = journeys;

  static const String storageKey = 'dalin_state_v1';

  final List<Journey> _journeys;
  String selectedJourneyId;
  String language; // 'ar' or 'en'

  List<Journey> get journeys => List<Journey>.unmodifiable(_journeys);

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
          return AppState(
            journeys: journeys,
            selectedJourneyId:
                data['selectedJourneyId'] as String? ?? journeys.first.id,
            language: data['language'] as String? ?? 'ar',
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
    );
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    final data = {
      'version': 1,
      'language': language,
      'selectedJourneyId': selectedJourneyId,
      'journeys': _journeys.map((j) => j.toJson()).toList(),
    };
    await prefs.setString(storageKey, jsonEncode(data));
  }

  Future<void> _saveAndNotify() async {
    await _persist();
    notifyListeners();
  }

  // ---------- language ----------

  Future<void> setLanguage(String lang) async {
    if (lang != 'ar' && lang != 'en') return;
    language = lang;
    await _saveAndNotify();
  }

  Future<void> toggleLanguage() => setLanguage(language == 'ar' ? 'en' : 'ar');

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

  // ---------- export / import (current journey only) ----------

  String exportJourneyJson(String journeyId) {
    final j = _journeys.firstWhere((e) => e.id == journeyId);
    return const JsonEncoder.withIndent('  ').convert({
      'app': 'dalin',
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'journey': j.toJson(),
    });
  }

  String exportJourneyCsv(String journeyId) {
    final j = _journeys.firstWhere((e) => e.id == journeyId);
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

  /// Replaces one journey's data with an imported backup.
  /// Returns false when the JSON is not a valid Dalin backup.
  Future<bool> importJourneyJson(String journeyId, String rawJson) async {
    try {
      final data = jsonDecode(rawJson) as Map<String, dynamic>;
      final rawJourney = data['journey'] ?? data;
      final imported = Journey.fromJson(rawJourney is Map<String, dynamic>
          ? rawJourney
          : Map<String, dynamic>.from(rawJourney as Map));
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
      );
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
