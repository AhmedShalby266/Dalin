import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';

enum HealthConnectAvailability {
  available,
  updateRequired,
  unavailable,
  unsupportedPlatform,
}

class HealthConnectStatus {
  const HealthConnectStatus({
    required this.availability,
    this.hasPermissions = false,
    this.allGranted = false,
    this.hasDistance = false,
    this.hasCalories = false,
    this.hasSleep = false,
    this.hasWeight = false,
    this.installedApps = const [],
  });

  final HealthConnectAvailability availability;
  final bool hasPermissions;
  final bool allGranted;
  final bool hasDistance;
  final bool hasCalories;
  final bool hasSleep;
  final bool hasWeight;

  /// Detected fitness apps on device: 'samsung_health', 'google_fit'.
  final List<String> installedApps;

  bool get isAvailable => availability == HealthConnectAvailability.available;
  bool get needsInstall =>
      availability == HealthConnectAvailability.updateRequired;
}

class HealthDailyActivity {
  const HealthDailyActivity({
    required this.synced,
    this.steps = 0,
    this.distanceKm,
    this.activeCalories,
    this.source,
    this.reason,
  });

  final bool synced;
  final int steps;
  final double? distanceKm;
  final int? activeCalories;

  /// Friendly origin: 'samsung_health' | 'google_fit' | 'samsung_and_fit' | 'health_connect'
  final String? source;

  /// Failure reason when [synced] is false:
  /// 'permission_required' | 'update_required' | 'unavailable' | 'unsupported_platform' | 'error'
  final String? reason;
}

class HealthSleepWeightSummary {
  const HealthSleepWeightSummary({
    required this.synced,
    this.sleepMinutes,
    this.weightKg,
    this.weightDate,
    this.source,
    this.reason,
  });

  final bool synced;
  final int? sleepMinutes;
  final double? weightKg;
  final DateTime? weightDate;
  final String? source;
  final String? reason;
}

/// Native Android Health Connect bridge over MethodChannel.
/// Reads aggregated daily steps, distance (km), active calories burned,
/// last night's sleep duration, and latest body weight from Samsung Health / Google Fit.
class HealthConnectService {
  HealthConnectService._();

  static final HealthConnectService instance = HealthConnectService._();

  static const MethodChannel _channel =
      MethodChannel('com.dalin.nutrition/health_connect');

  bool get isIOS => !kIsWeb && Platform.isIOS;

  bool get isSupportedPlatform =>
      !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  Future<HealthConnectStatus> getStatus() async {
    if (!isSupportedPlatform) {
      return const HealthConnectStatus(
        availability: HealthConnectAvailability.unsupportedPlatform,
      );
    }
    try {
      final raw = await _channel.invokeMapMethod<String, dynamic>('getStatus');
      if (raw == null) {
        return const HealthConnectStatus(
          availability: HealthConnectAvailability.unavailable,
        );
      }
      final availability = switch (raw['status'] as String?) {
        'available' => HealthConnectAvailability.available,
        'update_required' => HealthConnectAvailability.updateRequired,
        _ => HealthConnectAvailability.unavailable,
      };
      final apps = (raw['installedApps'] as List? ?? const [])
          .map((e) => e.toString())
          .toList();
      return HealthConnectStatus(
        availability: availability,
        hasPermissions: raw['hasPermissions'] as bool? ?? false,
        allGranted: raw['allGranted'] as bool? ?? false,
        hasDistance: raw['hasDistance'] as bool? ?? false,
        hasCalories: raw['hasCalories'] as bool? ?? false,
        hasSleep: raw['hasSleep'] as bool? ?? false,
        hasWeight: raw['hasWeight'] as bool? ?? false,
        installedApps: apps,
      );
    } on MissingPluginException {
      return const HealthConnectStatus(
        availability: HealthConnectAvailability.unavailable,
      );
    } catch (_) {
      return const HealthConnectStatus(
        availability: HealthConnectAvailability.unavailable,
      );
    }
  }

  /// Launches the Android Health Connect permissions dialog and returns true
  /// if at least one useful read permission was granted.
  Future<bool> requestPermissions() async {
    if (!isSupportedPlatform) return false;
    try {
      final raw = await _channel
          .invokeMapMethod<String, dynamic>('requestPermissions');
      return raw?['granted'] as bool? ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Reads aggregated steps, exact distance (km), and active calories for the
  /// local calendar day [day].
  Future<HealthDailyActivity> readDailySummary(DateTime day) async {
    if (!isSupportedPlatform) {
      return const HealthDailyActivity(
        synced: false,
        reason: 'unsupported_platform',
      );
    }
    final start = DateTime(day.year, day.month, day.day);
    final nextDay = start.add(const Duration(days: 1));
    final now = DateTime.now();
    // Clamp end time to now when reading today so future timestamps aren't queried.
    final isToday = start.year == now.year &&
        start.month == now.month &&
        start.day == now.day;
    final end = isToday && now.isAfter(start) ? now : nextDay;

    try {
      final raw = await _channel.invokeMapMethod<String, dynamic>(
        'readDailySummary',
        <String, dynamic>{
          'startEpochMillis': start.millisecondsSinceEpoch,
          'endEpochMillis': end.millisecondsSinceEpoch,
        },
      );
      if (raw == null) {
        return const HealthDailyActivity(synced: false, reason: 'error');
      }
      final synced = raw['synced'] as bool? ?? false;
      if (!synced) {
        return HealthDailyActivity(
          synced: false,
          reason: raw['reason'] as String? ?? 'error',
        );
      }
      return HealthDailyActivity(
        synced: true,
        steps: (raw['steps'] as num?)?.toInt() ?? 0,
        distanceKm: (raw['distanceKm'] as num?)?.toDouble(),
        activeCalories: (raw['activeCalories'] as num?)?.toInt(),
        source: raw['source'] as String?,
      );
    } on PlatformException {
      return const HealthDailyActivity(synced: false, reason: 'error');
    } on MissingPluginException {
      return const HealthDailyActivity(synced: false, reason: 'unavailable');
    } catch (_) {
      return const HealthDailyActivity(synced: false, reason: 'error');
    }
  }

  /// Reads last night's aggregated sleep duration (yesterday 18:00 -> now)
  /// and the latest recorded body weight from the last 30 days.
  Future<HealthSleepWeightSummary> readLatestSleepAndWeight() async {
    if (!isSupportedPlatform) {
      return const HealthSleepWeightSummary(
        synced: false,
        reason: 'unsupported_platform',
      );
    }
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    final sleepStart = todayStart.subtract(const Duration(hours: 6)); // Yesterday 18:00
    final weightStart = now.subtract(const Duration(days: 30));

    try {
      final raw = await _channel.invokeMapMethod<String, dynamic>(
        'readSleepAndWeight',
        <String, dynamic>{
          'sleepStartMillis': sleepStart.millisecondsSinceEpoch,
          'sleepEndMillis': now.millisecondsSinceEpoch,
          'weightStartMillis': weightStart.millisecondsSinceEpoch,
          'weightEndMillis': now.millisecondsSinceEpoch,
        },
      );
      if (raw == null) {
        return const HealthSleepWeightSummary(synced: false, reason: 'error');
      }
      final synced = raw['synced'] as bool? ?? false;
      if (!synced) {
        return HealthSleepWeightSummary(
          synced: false,
          reason: raw['reason'] as String? ?? 'error',
        );
      }
      final weightMs = (raw['weightEpochMillis'] as num?)?.toInt();
      return HealthSleepWeightSummary(
        synced: true,
        sleepMinutes: (raw['sleepMinutes'] as num?)?.toInt(),
        weightKg: (raw['weightKg'] as num?)?.toDouble(),
        weightDate: weightMs != null
            ? DateTime.fromMillisecondsSinceEpoch(weightMs)
            : null,
        source: raw['source'] as String?,
      );
    } on PlatformException {
      return const HealthSleepWeightSummary(synced: false, reason: 'error');
    } on MissingPluginException {
      return const HealthSleepWeightSummary(
        synced: false,
        reason: 'unavailable',
      );
    } catch (_) {
      return const HealthSleepWeightSummary(synced: false, reason: 'error');
    }
  }

  Future<bool> openSettings() async {
    if (!isSupportedPlatform) return false;
    try {
      return await _channel.invokeMethod<bool>('openSettings') ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> installHealthConnect() async {
    if (!isSupportedPlatform) return false;
    try {
      return await _channel.invokeMethod<bool>('installHealthConnect') ?? false;
    } catch (_) {
      return false;
    }
  }

  static String friendlySourceLabel(String? source, {required bool ar}) {
    return switch (source) {
      'apple_health' => ar ? 'صحة آبل (Apple Health)' : 'Apple Health',
      'samsung_health' => 'Samsung Health',
      'google_fit' => 'Google Fit',
      'samsung_and_fit' => 'Samsung Health · Google Fit',
      'health_connect' => 'Health Connect',
      _ => ar ? 'يدوي' : 'Manual',
    };
  }
}
