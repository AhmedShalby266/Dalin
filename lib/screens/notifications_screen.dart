// DALIN-V12: focused Notifications sub-screen matching the calm dark/lime design, backed by real local notifications.
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../main.dart';
import '../state/app_state.dart';
import '../streak/reminders.dart';
import '../widgets/dalin_ui.dart';
import 'reminders_screen.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  bool _water = true;
  bool _meals = true;
  bool _sleep = true;
  bool _achievements = false;
  bool _loaded = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final p = await SharedPreferences.getInstance();
    final legacy = p.getBool('streak_reminders') ?? false;
    if (!mounted) return;
    setState(() {
      _water = p.getBool('dalin_rem_water') ?? legacy;
      _meals = p.getBool('dalin_rem_meals') ?? legacy;
      _sleep = p.getBool('dalin_rem_sleep') ?? false;
      _achievements = p.getBool('dalin_rem_achievements') ?? false;
      _loaded = true;
    });
  }

  String _formatBedtime(int hour, int minute, bool ar) {
    final period = hour >= 12 ? (ar ? 'م' : 'PM') : (ar ? 'ص' : 'AM');
    final h12 = hour % 12 == 0 ? 12 : hour % 12;
    final mm = minute.toString().padLeft(2, '0');
    return '$h12:$mm $period';
  }

  Future<void> _saveNotifications(BuildContext context) async {
    if (_saving) return;
    setState(() => _saving = true);
    final state = AppStateScope.of(context);
    final ar = state.language == 'ar';
    try {
      final p = await SharedPreferences.getInstance();
      final anyEnabled = _water || _meals || _sleep || _achievements;
      if (anyEnabled) {
        final granted = await Reminders.requestPermission();
        if (!granted && context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                ar
                    ? 'فعّل إذن الإشعارات من إعدادات الموبايل عشان التذكيرات توصلك'
                    : 'Enable notification permission in phone settings to receive reminders',
              ),
            ),
          );
          return;
        }
      }

      // Meals (IDs 1..3)
      if (_meals) {
        final bh = p.getInt('dalin_rem_breakfast_h') ?? 9;
        final bm = p.getInt('dalin_rem_breakfast_m') ?? 0;
        final lh = p.getInt('dalin_rem_lunch_h') ?? 14;
        final lm = p.getInt('dalin_rem_lunch_m') ?? 0;
        final dh = p.getInt('dalin_rem_dinner_h') ?? 20;
        final dm = p.getInt('dalin_rem_dinner_m') ?? 0;
        await Reminders.scheduleDaily(
          id: 1,
          hour: bh,
          minute: bm,
          title: 'Dalin',
          body: ar ? 'وقت الفطار — سجّل وجبتك' : 'Breakfast time — log your meal',
        );
        await Reminders.scheduleDaily(
          id: 2,
          hour: lh,
          minute: lm,
          title: 'Dalin',
          body: ar ? 'وقت الغدا — سجّل وجبتك' : 'Lunch time — log your meal',
        );
        await Reminders.scheduleDaily(
          id: 3,
          hour: dh,
          minute: dm,
          title: 'Dalin',
          body: ar ? 'وقت العشا — سجّل وجبتك' : 'Dinner time — log your meal',
        );
      } else {
        await Reminders.cancel(1);
        await Reminders.cancel(2);
        await Reminders.cancel(3);
      }

      // Water reminders every 2 hours during daytime (IDs 4, 41..44)
      const waterHours = [10, 12, 14, 16, 18, 20];
      const waterIds = [4, 41, 42, 43, 44, 45];
      if (_water) {
        for (var i = 0; i < waterHours.length; i++) {
          await Reminders.scheduleDaily(
            id: waterIds[i],
            hour: waterHours[i],
            minute: 0,
            title: 'Dalin',
            body: ar ? 'وقت كوب ماء جديد' : 'Time for a cup of water',
          );
        }
      } else {
        for (final id in waterIds) {
          await Reminders.cancel(id);
        }
      }

      // Sleep bedtime reminder (ID 60)
      if (_sleep) {
        await Reminders.scheduleDaily(
          id: 60,
          hour: state.bedtimeHour,
          minute: state.bedtimeMinute,
          title: 'Dalin',
          body: ar
              ? 'قرّب وقت النوم — جهّز نفسك لنوم مريح'
              : 'Bedtime is near — wind down for good rest',
        );
      } else {
        await Reminders.cancel(60);
      }

      await p.setBool('dalin_rem_water', _water);
      await p.setBool('dalin_rem_meals', _meals);
      await p.setBool('dalin_rem_sleep', _sleep);
      await p.setBool('dalin_rem_achievements', _achievements);
      await p.setBool('streak_reminders', _water || _meals);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              ar ? 'تم حفظ إعدادات الإشعارات' : 'Notification settings saved',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    DalinColors.sync(context);
    final state = AppStateScope.of(context);
    final ar = state.language == 'ar';
    final bedtimeLabel =
        _formatBedtime(state.bedtimeHour, state.bedtimeMinute, ar);

    Widget toggleRow({
      required IconData icon,
      required String title,
      required String subtitle,
      required bool value,
      required ValueChanged<bool> onChanged,
    }) {
      return InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: _loaded ? () => onChanged(!value) : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 2),
          child: Row(
            children: [
              DalinCircleIcon(icon: icon, size: 46, iconSize: 21),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: DalinColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 13,
                        color: DalinColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Opacity(
                opacity: _loaded ? 1.0 : 0.45,
                child: IgnorePointer(
                  ignoring: !_loaded,
                  child: DalinPillSwitch(
                    value: value,
                    onChanged: onChanged,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: DalinColors.bg,
      appBar: AppBar(
        backgroundColor: DalinColors.bg,
        elevation: 0,
      ),
      body: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 4, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                ar ? 'الإشعارات' : 'Notifications',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: DalinColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                ar ? 'اللي يوصلك بس' : 'Only what helps you stay on track',
                style: TextStyle(
                  fontSize: 14,
                  color: DalinColors.textSecondary,
                ),
              ),
              const SizedBox(height: 18),
              Expanded(
                child: ListView(
                  physics: const BouncingScrollPhysics(),
                  children: [
                    toggleRow(
                      icon: LucideIcons.glassWater,
                      title: ar ? 'تذكير الماء' : 'Water reminder',
                      subtitle: ar ? 'كل ساعتين' : 'Every 2 hours',
                      value: _water,
                      onChanged: (v) => setState(() => _water = v),
                    ),
                    Divider(color: DalinColors.border, height: 1),
                    toggleRow(
                      icon: LucideIcons.utensils,
                      title: ar ? 'تسجيل الوجبات' : 'Meal logging',
                      subtitle: ar ? 'بعد كل وجبة' : 'Around each meal',
                      value: _meals,
                      onChanged: (v) => setState(() => _meals = v),
                    ),
                    Divider(color: DalinColors.border, height: 1),
                    toggleRow(
                      icon: LucideIcons.moon,
                      title: ar ? 'وقت النوم' : 'Bedtime',
                      subtitle: bedtimeLabel,
                      value: _sleep,
                      onChanged: (v) => setState(() => _sleep = v),
                    ),
                    Divider(color: DalinColors.border, height: 1),
                    toggleRow(
                      icon: Icons.emoji_events_outlined,
                      title: ar ? 'الإنجازات' : 'Achievements',
                      subtitle: ar ? 'عند كل إنجاز' : 'On every milestone',
                      value: _achievements,
                      onChanged: (v) => setState(() => _achievements = v),
                    ),
                    Divider(color: DalinColors.border, height: 1),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => Scaffold(
                              backgroundColor: DalinColors.bg,
                              appBar: AppBar(
                                title: Text(
                                  ar
                                      ? 'تخصيص مواعيد التذكيرات'
                                      : 'Custom reminder times',
                                ),
                              ),
                              body: const RemindersScreen(),
                            ),
                          ),
                        );
                      },
                      icon: const Icon(LucideIcons.clock, size: 18),
                      label: Text(
                        ar
                            ? 'تخصيص مواعيد الوجبات والتذكيرات المخصصة'
                            : 'Customize meal & custom reminder times',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _saving ? null : () => _saveNotifications(context),
                style: FilledButton.styleFrom(
                  backgroundColor: DalinColors.lime,
                  foregroundColor: DalinColors.onLime,
                  minimumSize: const Size.fromHeight(54),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                child: _saving
                    ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: DalinColors.onLime,
                        ),
                      )
                    : Text(
                        ar ? 'احفظ الإشعارات' : 'Save notifications',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
              ),
              const SizedBox(height: 8),
              Text(
                ar
                    ? 'تقدر توقف أي نوع في أي وقت'
                    : 'You can turn off any type at any time',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: DalinColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
