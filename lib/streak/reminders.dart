// DALIN-HOME-V8: supports custom meal reminder times & single-ID cancel (2026-12-19).
// DALIN-HOME-V7: impeccable mobile reminders section — calm card surface & clean copy (2026-12-19).
/// Phase 5: local reminders (meals/water/weight).
/// Default scheduling is INEXACT (no exact-alarm permission needed).
/// Exact alarms are a Play-restricted permission and are NOT requested.
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../main.dart';

class Reminders {
  static final _plugin = FlutterLocalNotificationsPlugin();
  static bool _ready = false;

  static Future<void> init() async {
    if (_ready) return;
    tzdata.initializeTimeZones();
    try {
      final name = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(name.identifier));
    } catch (_) {
      // Fall back to UTC offsets from device time below.
    }
    await _plugin.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
    _ready = true;
  }

  static Future<bool> requestPermission() async {
    if (!kIsWeb && Platform.isIOS) {
      await init();
      final granted = await _plugin
          .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          );
      return granted ?? false;
    }
    final status = await Permission.notification.request();
    return status.isGranted;
  }

  static Future<void> scheduleDaily({
    required int id,
    required int hour,
    required int minute,
    required String title,
    required String body,
  }) async {
    await init();
    final now = tz.TZDateTime.now(tz.local);
    var when =
        tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (!when.isAfter(now)) {
      when = tz.TZDateTime(
        tz.local,
        now.year,
        now.month,
        now.day + 1,
        hour,
        minute,
      );
    }
    await _plugin.zonedSchedule(
      id,
      title,
      body,
      when,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'dalin_reminders',
          'Dalin reminders',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  static Future<void> cancel(int id) async {
    await init();
    await _plugin.cancel(id);
  }

  static Future<void> cancelAll() => _plugin.cancelAll();
}

class RemindersSection extends StatefulWidget {
  const RemindersSection({super.key});
  @override
  State<RemindersSection> createState() => _RemindersSectionState();
}

class _RemindersSectionState extends State<RemindersSection> {
  bool _enabled = false;
  String? _status;

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      if (mounted) {
        setState(() => _enabled = p.getBool('streak_reminders') ?? false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    DalinColors.sync(context);
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    return Container(
      margin: const EdgeInsets.only(top: 16),
      decoration: BoxDecoration(
        color: DalinColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: DalinColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SwitchListTile(
            contentPadding: const EdgeInsetsDirectional.fromSTEB(16, 4, 12, 4),
            title: Text(
              ar ? 'تذكيرات يومية' : 'Daily reminders',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: DalinColors.textPrimary,
              ),
            ),
            subtitle: Text(
              ar
                  ? 'الوجبات (بمواعيدك المخصصة) • الماء • تسجيل الوزن'
                  : 'Meals (your custom times) • Water • Weight log',
              style: TextStyle(
                fontSize: 13,
                height: 1.45,
                color: DalinColors.textSecondary,
              ),
            ),
            value: _enabled,
            onChanged: (v) async {
              final prefs = await SharedPreferences.getInstance();
              if (v) {
                final granted = await Reminders.requestPermission();
                if (!granted) {
                  if (mounted) {
                    setState(
                      () => _status = ar
                          ? 'إذن الإشعارات مرفوض'
                          : 'Notification permission denied',
                    );
                  }
                  return;
                }
                final bh = prefs.getInt('dalin_rem_breakfast_h') ?? 9;
                final bm = prefs.getInt('dalin_rem_breakfast_m') ?? 0;
                final lh = prefs.getInt('dalin_rem_lunch_h') ?? 14;
                final lm = prefs.getInt('dalin_rem_lunch_m') ?? 0;
                final dh = prefs.getInt('dalin_rem_dinner_h') ?? 20;
                final dm = prefs.getInt('dalin_rem_dinner_m') ?? 0;

                await Reminders.scheduleDaily(
                  id: 1,
                  hour: bh,
                  minute: bm,
                  title: 'Dalin',
                  body: ar ? 'وقت الفطور' : 'Breakfast time',
                );
                await Reminders.scheduleDaily(
                  id: 2,
                  hour: lh,
                  minute: lm,
                  title: 'Dalin',
                  body: ar ? 'وقت الغداء' : 'Lunch time',
                );
                await Reminders.scheduleDaily(
                  id: 3,
                  hour: dh,
                  minute: dm,
                  title: 'Dalin',
                  body: ar ? 'وقت العشاء' : 'Dinner time',
                );
                await Reminders.scheduleDaily(
                  id: 4,
                  hour: 14,
                  minute: 0,
                  title: 'Dalin',
                  body: ar ? 'تذكير شرب الماء' : 'Water reminder',
                );
                await Reminders.scheduleDaily(
                  id: 5,
                  hour: 20,
                  minute: 0,
                  title: 'Dalin',
                  body: ar ? 'وقت تسجيل الوزن' : 'Weight log reminder',
                );
              } else {
                await Reminders.cancelAll();
              }
              await prefs.setBool('streak_reminders', v);
              await prefs.setBool('dalin_rem_meals', v);
              await prefs.setBool('dalin_rem_water', v);
              await prefs.setBool('dalin_rem_weight', v);
              if (mounted) {
                setState(() {
                  _enabled = v;
                  _status = null;
                });
              }
            },
          ),
          if (_status != null)
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 12),
              child: Text(
                _status!,
                style: TextStyle(
                  fontSize: 13,
                  color: DalinColors.danger,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
