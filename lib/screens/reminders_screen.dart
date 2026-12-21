// DALIN-HOME-V9: custom digital scroll-wheel time picker bottom sheet (replaces analog clock dial) (2026-12-19).
// DALIN-HOME-V8: customizable breakfast, lunch & dinner reminder times + impeccable mobile layout (2026-12-19).
// DALIN-REMINDERS-V1: reminders screen with real local notifications and today's real log.
import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../logic.dart';
import '../main.dart';
import '../state/app_state.dart';
import '../streak/reminders.dart';

class RemindersScreen extends StatefulWidget {
  const RemindersScreen({super.key, this.onOpenSettings});

  final VoidCallback? onOpenSettings;

  @override
  State<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends State<RemindersScreen> {
  static const _tabular = [FontFeature.tabularFigures()];
  static const _totalCount = 5;

  bool _water = false;
  bool _meals = false;
  bool _weight = false;
  bool _loaded = false;
  String? _status;
  List<String> _custom = const [];

  // User-configurable meal times (saved in SharedPreferences).
  TimeOfDay _breakfastTime = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _lunchTime = const TimeOfDay(hour: 14, minute: 0);
  TimeOfDay _dinnerTime = const TimeOfDay(hour: 20, minute: 0);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    final legacy = p.getBool('streak_reminders') ?? false;
    if (!mounted) return;
    setState(() {
      _water = p.getBool('dalin_rem_water') ?? legacy;
      _meals = p.getBool('dalin_rem_meals') ?? legacy;
      _weight = p.getBool('dalin_rem_weight') ?? legacy;
      _custom = p.getStringList('dalin_rem_custom') ?? const [];
      _breakfastTime = TimeOfDay(
        hour: p.getInt('dalin_rem_breakfast_h') ?? 9,
        minute: p.getInt('dalin_rem_breakfast_m') ?? 0,
      );
      _lunchTime = TimeOfDay(
        hour: p.getInt('dalin_rem_lunch_h') ?? 14,
        minute: p.getInt('dalin_rem_lunch_m') ?? 0,
      );
      _dinnerTime = TimeOfDay(
        hour: p.getInt('dalin_rem_dinner_h') ?? 20,
        minute: p.getInt('dalin_rem_dinner_m') ?? 0,
      );
      _loaded = true;
    });
  }

  int get _enabledCount =>
      (_meals ? 3 : 0) + (_water ? 1 : 0) + (_weight ? 1 : 0);

  Future<void> _reschedule(bool ar) async {
    await Reminders.cancelAll();
    if (_meals) {
      await Reminders.scheduleDaily(
        id: 1,
        hour: _breakfastTime.hour,
        minute: _breakfastTime.minute,
        title: 'Dalin',
        body: ar ? 'وقت الفطور' : 'Breakfast time',
      );
      await Reminders.scheduleDaily(
        id: 2,
        hour: _lunchTime.hour,
        minute: _lunchTime.minute,
        title: 'Dalin',
        body: ar ? 'وقت الغداء' : 'Lunch time',
      );
      await Reminders.scheduleDaily(
        id: 3,
        hour: _dinnerTime.hour,
        minute: _dinnerTime.minute,
        title: 'Dalin',
        body: ar ? 'وقت العشاء' : 'Dinner time',
      );
    }
    if (_water) {
      await Reminders.scheduleDaily(
        id: 4,
        hour: 14,
        minute: 0,
        title: 'Dalin',
        body: ar ? 'تذكير شرب الماء' : 'Water reminder',
      );
    }
    if (_weight) {
      await Reminders.scheduleDaily(
        id: 5,
        hour: 20,
        minute: 0,
        title: 'Dalin',
        body: ar ? 'وقت تسجيل الوزن' : 'Weight log reminder',
      );
    }
    for (final entry in _custom) {
      final parts = entry.split('|');
      if (parts.length < 3) continue;
      final body = parts.sublist(2).join('|');
      await Reminders.scheduleDaily(
        id: int.tryParse(parts[0]) ?? 900,
        hour: int.tryParse(parts[1].split(':').first) ?? 9,
        minute: int.tryParse(parts[1].split(':').last) ?? 0,
        title: 'Dalin',
        body: body,
      );
    }
  }

  Future<void> _toggle(String key, bool value, bool ar) async {
    if (value) {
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
    }
    if (!mounted) return;
    setState(() {
      if (key == 'water') _water = value;
      if (key == 'meals') _meals = value;
      if (key == 'weight') _weight = value;
      _status = null;
    });
    final p = await SharedPreferences.getInstance();
    await p.setBool('dalin_rem_water', _water);
    await p.setBool('dalin_rem_meals', _meals);
    await p.setBool('dalin_rem_weight', _weight);
    await p.setBool('streak_reminders', _water || _meals || _weight);
    await _reschedule(ar);
  }

  Future<void> _pickMealTime({
    required String mealId,
    required String mealLabel,
    required TimeOfDay current,
    required bool ar,
  }) async {
    final picked = await _showDigitalTimePicker(
      context: context,
      initialTime: current,
      title: ar ? 'تعديل ميعاد $mealLabel' : 'Set $mealLabel time',
      ar: ar,
    );
    if (picked == null || !mounted) return;

    final p = await SharedPreferences.getInstance();
    await p.setInt('dalin_rem_${mealId}_h', picked.hour);
    await p.setInt('dalin_rem_${mealId}_m', picked.minute);

    setState(() {
      if (mealId == 'breakfast') _breakfastTime = picked;
      if (mealId == 'lunch') _lunchTime = picked;
      if (mealId == 'dinner') _dinnerTime = picked;
    });

    if (_meals) {
      await _reschedule(ar);
    }

    if (mounted) {
      final formatted = _fmtTime(picked.hour, picked.minute, ar);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            ar
                ? 'تم ضبط ميعاد $mealLabel على $formatted'
                : '$mealLabel reminder set to $formatted',
          ),
        ),
      );
    }
  }

  Future<void> _addCustom(bool ar, {String? preset}) async {
    final result = await showModalBottomSheet<(String, TimeOfDay)>(
      context: context,
      isScrollControlled: true,
      backgroundColor: DalinColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _AddReminderSheet(ar: ar, preset: preset),
    );
    if (result == null) return;
    final (text, picked) = result;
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
    final id = 1000 + DateTime.now().millisecondsSinceEpoch % 90000;
    final entry = '$id|${picked.hour}:${picked.minute}|$text';
    final p = await SharedPreferences.getInstance();
    final updated = [..._custom, entry];
    _custom = updated;
    await p.setStringList('dalin_rem_custom', updated);
    await _reschedule(ar);
    if (mounted) setState(() {});
  }

  String _fmtTime(int h, int m, bool ar) {
    final suffix = ar ? (h < 12 ? 'ص' : 'م') : (h < 12 ? 'AM' : 'PM');
    final hour12 = h % 12 == 0 ? 12 : h % 12;
    return '$hour12:${m.toString().padLeft(2, '0')} $suffix';
  }

  String? _nextLabel(bool ar) {
    final now = DateTime.now();
    final candidates = <(DateTime, String)>[];
    void add(int h, int m, String label) {
      var t = DateTime(now.year, now.month, now.day, h, m);
      if (!t.isAfter(now)) {
        t = DateTime(now.year, now.month, now.day + 1, h, m);
      }
      candidates.add((t, label));
    }

    if (_meals) {
      add(_breakfastTime.hour, _breakfastTime.minute,
          ar ? 'الفطور' : 'Breakfast');
      add(_lunchTime.hour, _lunchTime.minute, ar ? 'الغداء' : 'Lunch');
      add(_dinnerTime.hour, _dinnerTime.minute, ar ? 'العشاء' : 'Dinner');
    }
    if (_water) add(14, 0, ar ? 'شرب الماء' : 'Water');
    if (_weight) add(20, 0, ar ? 'تسجيل الوزن' : 'Weight log');

    for (final entry in _custom) {
      final parts = entry.split('|');
      if (parts.length < 3) continue;
      add(
        int.tryParse(parts[1].split(':').first) ?? 9,
        int.tryParse(parts[1].split(':').last) ?? 0,
        parts.sublist(2).join('|'),
      );
    }
    if (candidates.isEmpty) return null;
    candidates.sort((a, b) => a.$1.compareTo(b.$1));
    final diff = candidates.first.$1.difference(now);
    final when = diff.inMinutes < 60
        ? (ar ? 'بعد ${diff.inMinutes} دقيقة' : 'in ${diff.inMinutes} min')
        : (ar
            ? 'بعد ${diff.inHours} ساعة و${diff.inMinutes % 60} دقيقة'
            : 'in ${diff.inHours}h ${diff.inMinutes % 60}m');
    return ar
        ? 'التذكير القادم: ${candidates.first.$2} $when'
        : 'Next: ${candidates.first.$2} $when';
  }

  Widget _iconBox(IconData icon, {Color color = DalinColors.lime}) => Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: DalinColors.surfaceElevated,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: DalinColors.border),
        ),
        child: Icon(icon, color: color, size: 20),
      );

  Widget _switch(bool value, ValueChanged<bool> onChanged, String label) =>
      Semantics(
        label: label,
        child: Switch(
          value: value,
          onChanged: onChanged,
        ),
      );

  Widget _card({required Widget child}) => Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: DalinColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: DalinColors.border),
        ),
        child: child,
      );

  Widget _cardHeader({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) =>
      Row(
        children: [
          _iconBox(icon, color: iconColor),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: DalinColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 13,
                    color: DalinColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _switch(value, onChanged, title),
        ],
      );

  Widget _timeChip(String label, {bool highlighted = false}) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: highlighted
              ? DalinColors.limeSoft
              : DalinColors.surfaceElevated,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: highlighted
                ? DalinColors.lime.withOpacity(0.45)
                : DalinColors.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              LucideIcons.clock,
              size: 15,
              color: highlighted ? DalinColors.lime : DalinColors.textSecondary,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color:
                    highlighted ? DalinColors.lime : DalinColors.textPrimary,
                fontFeatures: _tabular,
              ),
            ),
          ],
        ),
      );

  Widget _mealTimeRow({
    required String mealId,
    required String label,
    required IconData icon,
    required TimeOfDay time,
    required bool isDone,
    required bool ar,
  }) {
    final formatted = _fmtTime(time.hour, time.minute, ar);
    return Semantics(
      button: true,
      label: ar
          ? 'تعديل ميعاد $label، الميعاد الحالي $formatted'
          : 'Edit $label time, currently $formatted',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _pickMealTime(
            mealId: mealId,
            mealLabel: label,
            current: time,
            ar: ar,
          ),
          borderRadius: BorderRadius.circular(14),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
              child: Row(
                children: [
                  Icon(
                    icon,
                    color: _meals ? DalinColors.lime : DalinColors.textMuted,
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              label,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: _meals
                                    ? DalinColors.textPrimary
                                    : DalinColors.textSecondary,
                              ),
                            ),
                            if (isDone) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: DalinColors.limeSoft,
                                  borderRadius: BorderRadius.circular(99),
                                ),
                                child: Text(
                                  ar ? 'مكتملة' : 'Done',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: DalinColors.lime,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          ar ? 'اضغط لتغيير الميعاد' : 'Tap to change time',
                          style: const TextStyle(
                            fontSize: 12,
                            color: DalinColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  _timeChip(formatted, highlighted: _meals),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final ar = state.language == 'ar';
    final journey = state.currentJourney;
    final log = state.dailyLog(journey.id, dateKey(DateTime.now()));
    final percent =
        _totalCount == 0 ? 0 : (_enabledCount * 100 / _totalCount).round();
    final next = _nextLabel(ar);
    final lastEntry = journey.weightEntries.isEmpty
        ? null
        : (List.of(journey.weightEntries)
              ..sort((a, b) => a.date.compareTo(b.date)))
            .last;

    return Container(
      color: DalinColors.bg,
      child: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 24),
        children: [
          // ---- Header ----
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ar ? 'التذكيرات' : 'Reminders',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: DalinColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      ar
                          ? 'اضبط مواعيدك اليومية على جدولك'
                          : 'Set daily reminders to fit your schedule',
                      style: const TextStyle(
                        fontSize: 13,
                        color: DalinColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (widget.onOpenSettings != null)
                IconButton(
                  tooltip: ar ? 'فتح الإعدادات' : 'Open settings',
                  onPressed: widget.onOpenSettings,
                  style: IconButton.styleFrom(
                    backgroundColor: DalinColors.surface,
                    minimumSize: const Size(48, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: const BorderSide(color: DalinColors.border),
                    ),
                  ),
                  icon: const Icon(
                    LucideIcons.settings,
                    color: DalinColors.textPrimary,
                    size: 20,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),

          // ---- Summary card ----
          _card(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ar ? 'التذكيرات المفعّلة' : 'Enabled reminders',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: DalinColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        ar
                            ? '$_enabledCount من $_totalCount'
                            : '$_enabledCount of $_totalCount',
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: DalinColors.textPrimary,
                          fontFeatures: _tabular,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        ar ? 'تذكيرات نشطة اليوم' : 'Active today',
                        style: const TextStyle(
                          fontSize: 12,
                          color: DalinColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  width: 78,
                  height: 78,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox.expand(
                        child: CircularProgressIndicator(
                          value: _enabledCount / _totalCount,
                          strokeWidth: 7,
                          backgroundColor: DalinColors.surfaceElevated,
                          valueColor:
                              const AlwaysStoppedAnimation(DalinColors.lime),
                        ),
                      ),
                      Text(
                        '$percent%',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: DalinColors.textPrimary,
                          fontFeatures: _tabular,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ---- Next reminder banner ----
          Container(
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: DalinColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: DalinColors.border),
            ),
            child: Row(
              children: [
                const Icon(
                  LucideIcons.bellRing,
                  color: DalinColors.lime,
                  size: 18,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    next ??
                        (ar
                            ? 'لا توجد تذكيرات مفعّلة حالياً'
                            : 'No reminders enabled yet'),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: next != null
                          ? DalinColors.textPrimary
                          : DalinColors.textSecondary,
                      fontFeatures: _tabular,
                    ),
                  ),
                ),
              ],
            ),
          ),

          if (_status != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                _status!,
                style: const TextStyle(
                  fontSize: 13,
                  color: DalinColors.danger,
                ),
              ),
            ),
          if (!_loaded)
            const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: LinearProgressIndicator(color: DalinColors.lime),
            ),

          // ---- Water card ----
          _card(
            child: Column(
              children: [
                _cardHeader(
                  icon: LucideIcons.droplet,
                  iconColor: DalinColors.sky,
                  title: ar ? 'تذكير الماء' : 'Water reminder',
                  subtitle:
                      ar ? 'اشرب 8 أكواب يومياً' : 'Drink 8 cups a day',
                  value: _water,
                  onChanged: (v) => _toggle('water', v, ar),
                ),
                const SizedBox(height: 14),
                Row(
                  children: List.generate(8, (i) {
                    final filled = i < log.water;
                    return Expanded(
                      child: Container(
                        height: 6,
                        margin: EdgeInsetsDirectional.only(
                          end: i == 7 ? 0 : 4,
                        ),
                        decoration: BoxDecoration(
                          color: filled
                              ? DalinColors.lime
                              : DalinColors.surfaceElevated,
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    ar ? '${log.water} / 8 أكواب اليوم' : '${log.water} / 8 cups today',
                    style: const TextStyle(
                      fontSize: 13,
                      color: DalinColors.textSecondary,
                      fontFeatures: _tabular,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _timeChip(_fmtTime(14, 0, ar)),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: () => _addCustom(
                        ar,
                        preset: ar ? 'كوب ماء' : 'A cup of water',
                      ),
                      icon: const Icon(
                        LucideIcons.plus,
                        color: DalinColors.lime,
                        size: 16,
                      ),
                      label: Text(ar ? 'تذكير إضافي' : 'Add extra'),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // ---- Meals card (user-configurable times for Breakfast, Lunch, Dinner) ----
          _card(
            child: Column(
              children: [
                _cardHeader(
                  icon: LucideIcons.utensils,
                  iconColor: DalinColors.lime,
                  title: ar ? 'تذكيرات الوجبات' : 'Meal reminders',
                  subtitle: ar
                      ? 'اضغط على أي وجبة لضبط ميعادها'
                      : 'Tap any meal to set its time',
                  value: _meals,
                  onChanged: (v) => _toggle('meals', v, ar),
                ),
                const SizedBox(height: 12),
                const Divider(height: 1, color: DalinColors.border),
                const SizedBox(height: 4),
                _mealTimeRow(
                  mealId: 'breakfast',
                  label: ar ? 'الفطور' : 'Breakfast',
                  icon: LucideIcons.sunrise,
                  time: _breakfastTime,
                  isDone: log.completedMeals['breakfast'] ?? false,
                  ar: ar,
                ),
                const Divider(height: 1, color: DalinColors.border),
                _mealTimeRow(
                  mealId: 'lunch',
                  label: ar ? 'الغداء' : 'Lunch',
                  icon: LucideIcons.sun,
                  time: _lunchTime,
                  isDone: log.completedMeals['lunch'] ?? false,
                  ar: ar,
                ),
                const Divider(height: 1, color: DalinColors.border),
                _mealTimeRow(
                  mealId: 'dinner',
                  label: ar ? 'العشاء' : 'Dinner',
                  icon: LucideIcons.moon,
                  time: _dinnerTime,
                  isDone: log.completedMeals['dinner'] ?? false,
                  ar: ar,
                ),
              ],
            ),
          ),

          // ---- Weight card ----
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _cardHeader(
                  icon: LucideIcons.scale,
                  iconColor: DalinColors.lime,
                  title: ar ? 'تذكير الوزن' : 'Weight reminder',
                  subtitle: ar
                      ? 'تسجيل الوزن لمتابعة تقدمك'
                      : 'Log your weight to track progress',
                  value: _weight,
                  onChanged: (v) => _toggle('weight', v, ar),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _timeChip(
                      ar
                          ? 'يومياً ${_fmtTime(20, 0, ar)}'
                          : 'Daily ${_fmtTime(20, 0, ar)}',
                      highlighted: _weight,
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          ar ? 'آخر قياس مسجل' : 'Last recorded',
                          style: const TextStyle(
                            fontSize: 12,
                            color: DalinColors.textMuted,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          lastEntry == null
                              ? (ar ? 'لا قياس بعد' : 'No entry yet')
                              : '${formatWeight(lastEntry.weight)} ${ar ? 'كجم' : 'kg'} • ${lastEntry.date}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: DalinColors.textPrimary,
                            fontFeatures: _tabular,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),

          // ---- Custom reminders ----
          if (_custom.isNotEmpty)
            _card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ar ? 'تذكيراتي الخاصة' : 'My reminders',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: DalinColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  for (final entry in _custom)
                    if (entry.split('|').length >= 3)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(
                          LucideIcons.bell,
                          color: DalinColors.lime,
                          size: 20,
                        ),
                        title: Text(
                          entry.split('|').sublist(2).join('|'),
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: DalinColors.textPrimary,
                          ),
                        ),
                        subtitle: Text(
                          _fmtTime(
                            int.tryParse(
                                    entry.split('|')[1].split(':').first) ??
                                9,
                            int.tryParse(
                                    entry.split('|')[1].split(':').last) ??
                                0,
                            ar,
                          ),
                          style: const TextStyle(
                            fontSize: 13,
                            color: DalinColors.textSecondary,
                            fontFeatures: _tabular,
                          ),
                        ),
                        trailing: IconButton(
                          tooltip: ar ? 'حذف التذكير' : 'Delete reminder',
                          style: IconButton.styleFrom(
                            minimumSize: const Size(48, 48),
                          ),
                          icon: const Icon(
                            LucideIcons.trash2,
                            color: DalinColors.textMuted,
                            size: 19,
                          ),
                          onPressed: () async {
                            final p = await SharedPreferences.getInstance();
                            final updated =
                                _custom.where((e) => e != entry).toList();
                            _custom = updated;
                            if (mounted) setState(() {});
                            await p.setStringList('dalin_rem_custom', updated);
                            await _reschedule(ar);
                          },
                        ),
                      ),
                ],
              ),
            ),

          // ---- Primary CTA: Add new reminder ----
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => _addCustom(ar),
              icon: const Icon(LucideIcons.plus, size: 20),
              label: Text(ar ? 'إضافة تذكير جديد' : 'Add a new reminder'),
            ),
          ),
        ],
      ),
    );
  }
}

class _AddReminderSheet extends StatefulWidget {
  const _AddReminderSheet({required this.ar, this.preset});

  final bool ar;
  final String? preset;

  @override
  State<_AddReminderSheet> createState() => _AddReminderSheetState();
}

class _AddReminderSheetState extends State<_AddReminderSheet> {
  late final TextEditingController _controller;
  TimeOfDay _picked = const TimeOfDay(hour: 9, minute: 0);

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.preset ?? '');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ar = widget.ar;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          20,
          12,
          20,
          20 + bottomInset,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: DalinColors.border,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              ar ? 'إضافة تذكير جديد' : 'Add a reminder',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: DalinColors.textPrimary,
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _controller,
              autofocus: widget.preset == null,
              style: const TextStyle(color: DalinColors.textPrimary),
              decoration: InputDecoration(
                labelText: ar ? 'نص التذكير' : 'Reminder text',
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () async {
                final t = await _showDigitalTimePicker(
                  context: context,
                  initialTime: _picked,
                  title: ar ? 'اختر وقت التذكير' : 'Choose reminder time',
                  ar: ar,
                );
                if (t != null && mounted) setState(() => _picked = t);
              },
              icon: const Icon(
                LucideIcons.clock,
                color: DalinColors.lime,
                size: 18,
              ),
              label: Text(
                _formatTime12(_picked.hour, _picked.minute, ar),
                style: const TextStyle(
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () {
                final text = _controller.text.trim();
                if (text.isEmpty) {
                  Navigator.pop(context);
                  return;
                }
                Navigator.pop(context, (text, _picked));
              },
              child: Text(ar ? 'حفظ التذكير' : 'Save reminder'),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.pop(context),
              style: TextButton.styleFrom(
                foregroundColor: DalinColors.textSecondary,
              ),
              child: Text(ar ? 'إلغاء' : 'Cancel'),
            ),
          ],
        ),
      ),
    );
  }
}
String _formatTime12(int h, int m, bool ar) {
  final suffix = ar ? (h < 12 ? 'ص' : 'م') : (h < 12 ? 'AM' : 'PM');
  final hour12 = h % 12 == 0 ? 12 : h % 12;
  return '$hour12:${m.toString().padLeft(2, '0')} $suffix';
}

Future<TimeOfDay?> _showDigitalTimePicker({
  required BuildContext context,
  required TimeOfDay initialTime,
  required String title,
  required bool ar,
}) {
  return showModalBottomSheet<TimeOfDay>(
    context: context,
    isScrollControlled: true,
    backgroundColor: DalinColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _DigitalTimePickerSheet(
      initialTime: initialTime,
      title: title,
      ar: ar,
    ),
  );
}

/// Calm digital scroll-wheel time picker in a thumb-friendly bottom sheet.
/// Zero analog clock clutter; crisp tabular numerals + haptic ticks.
class _DigitalTimePickerSheet extends StatefulWidget {
  const _DigitalTimePickerSheet({
    required this.initialTime,
    required this.title,
    required this.ar,
  });

  final TimeOfDay initialTime;
  final String title;
  final bool ar;

  @override
  State<_DigitalTimePickerSheet> createState() =>
      _DigitalTimePickerSheetState();
}

class _DigitalTimePickerSheetState extends State<_DigitalTimePickerSheet> {
  static const _tabular = [FontFeature.tabularFigures()];
  static const double _itemExtent = 52;

  late int _hour12; // 1..12
  late int _minute; // 0..59
  late bool _isPm;

  late final FixedExtentScrollController _hourController;
  late final FixedExtentScrollController _minuteController;

  @override
  void initState() {
    super.initState();
    final h = widget.initialTime.hour;
    _isPm = h >= 12;
    _hour12 = h % 12 == 0 ? 12 : h % 12;
    _minute = widget.initialTime.minute;

    _hourController = FixedExtentScrollController(initialItem: _hour12 - 1);
    _minuteController = FixedExtentScrollController(initialItem: _minute);
  }

  @override
  void dispose() {
    _hourController.dispose();
    _minuteController.dispose();
    super.dispose();
  }

  int get _hour24 {
    if (_isPm) return _hour12 == 12 ? 12 : _hour12 + 12;
    return _hour12 == 12 ? 0 : _hour12;
  }

  Widget _buildWheel({
    required FixedExtentScrollController controller,
    required int count,
    required int selectedIndex,
    required String Function(int index) labelBuilder,
    required ValueChanged<int> onChanged,
  }) {
    return SizedBox(
      width: 78,
      height: _itemExtent * 3.8,
      child: ShaderMask(
        shaderCallback: (bounds) => const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            Colors.white,
            Colors.white,
            Colors.transparent,
          ],
          stops: [0.0, 0.25, 0.75, 1.0],
        ).createShader(bounds),
        blendMode: BlendMode.dstIn,
        child: ListWheelScrollView.useDelegate(
          controller: controller,
          itemExtent: _itemExtent,
          perspective: 0.002,
          diameterRatio: 1.9,
          physics: const FixedExtentScrollPhysics(),
          onSelectedItemChanged: (rawIndex) {
            final idx = rawIndex % count;
            if (idx != selectedIndex) {
              HapticFeedback.selectionClick();
              onChanged(idx);
            }
          },
          childDelegate: ListWheelChildLoopingListDelegate(
            children: List.generate(count, (i) {
              final selected = i == selectedIndex;
              return Center(
                child: Text(
                  labelBuilder(i),
                  style: TextStyle(
                    fontSize: selected ? 30 : 20,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                    color: selected
                        ? DalinColors.textPrimary
                        : DalinColors.textMuted,
                    fontFeatures: _tabular,
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }

  Widget _periodButton({
    required String label,
    required bool active,
    required VoidCallback onTap,
  }) {
    return Material(
      color: active ? DalinColors.limeSoft : Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: () {
          if (!active) {
            HapticFeedback.selectionClick();
            onTap();
          }
        },
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: 64,
          height: 50,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: active ? DalinColors.lime : Colors.transparent,
              width: 1.2,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 16,
              fontWeight: active ? FontWeight.w800 : FontWeight.w600,
              color: active ? DalinColors.lime : DalinColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ar = widget.ar;
    final preview = _formatTime12(_hour24, _minute, ar);

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(20, 12, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: DalinColors.border,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: Text(
                    widget.title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: DalinColors.textPrimary,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: DalinColors.limeSoft,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    preview,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: DalinColors.lime,
                      fontFeatures: _tabular,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Digital HH : MM wheel + AM/PM toggle (forced LTR so hours stay on left)
            Directionality(
              textDirection: TextDirection.ltr,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: DalinColors.bg,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: DalinColors.border),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: 182,
                          height: _itemExtent,
                          decoration: BoxDecoration(
                            color: DalinColors.surfaceElevated,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: DalinColors.border),
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _buildWheel(
                              controller: _hourController,
                              count: 12,
                              selectedIndex: _hour12 - 1,
                              labelBuilder: (i) =>
                                  (i + 1).toString().padLeft(2, '0'),
                              onChanged: (idx) =>
                                  setState(() => _hour12 = idx + 1),
                            ),
                            const SizedBox(
                              width: 22,
                              child: Center(
                                child: Text(
                                  ':',
                                  style: TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.w800,
                                    color: DalinColors.lime,
                                  ),
                                ),
                              ),
                            ),
                            _buildWheel(
                              controller: _minuteController,
                              count: 60,
                              selectedIndex: _minute,
                              labelBuilder: (i) => i.toString().padLeft(2, '0'),
                              onChanged: (idx) => setState(() => _minute = idx),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(width: 14),
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: DalinColors.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: DalinColors.border),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _periodButton(
                            label: ar ? 'ص' : 'AM',
                            active: !_isPm,
                            onTap: () => setState(() => _isPm = false),
                          ),
                          const SizedBox(height: 6),
                          _periodButton(
                            label: ar ? 'م' : 'PM',
                            active: _isPm,
                            onTap: () => setState(() => _isPm = true),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: () => Navigator.pop(
                context,
                TimeOfDay(hour: _hour24, minute: _minute),
              ),
              child: Text(ar ? 'حفظ الميعاد' : 'Save time'),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.pop(context),
              style: TextButton.styleFrom(
                foregroundColor: DalinColors.textSecondary,
              ),
              child: Text(ar ? 'إلغاء' : 'Cancel'),
            ),
          ],
        ),
      ),
    );
  }
}
