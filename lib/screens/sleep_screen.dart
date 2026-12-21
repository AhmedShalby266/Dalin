// DALIN-V12: Sleep tracking screen (last 7 nights, duration hero, bar chart, bedtime reminder, and quick logging sheet).
import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../logic.dart';
import '../main.dart';
import '../models.dart';
import '../state/app_state.dart';
import '../streak/reminders.dart';

class SleepScreen extends StatefulWidget {
  const SleepScreen({super.key});

  @override
  State<SleepScreen> createState() => _SleepScreenState();
}

class _SleepScreenState extends State<SleepScreen> {
  static const _tabular = [FontFeature.tabularFigures()];
  static const _arDays = [
    'الاتنين',
    'التلات',
    'الأربع',
    'الخميس',
    'الجمعة',
    'السبت',
    'الأحد',
  ];
  static const _enDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  bool _reminderOn = false;

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      if (mounted) {
        setState(() => _reminderOn = p.getBool('dalin_rem_sleep') ?? false);
      }
    });
  }

  String _formatTime(int hour, int minute, bool ar) {
    final period = hour >= 12 ? (ar ? 'م' : 'PM') : (ar ? 'ص' : 'AM');
    final h12 = hour % 12 == 0 ? 12 : hour % 12;
    final mm = minute.toString().padLeft(2, '0');
    return '$h12:$mm $period';
  }

  String _qualityLabel(String code, bool ar) {
    switch (code) {
      case 'good':
        return ar ? 'جودة كويسة' : 'Good quality';
      case 'fair':
        return ar ? 'جودة متوسطة' : 'Fair quality';
      case 'poor':
        return ar ? 'نوم متقطع' : 'Restless sleep';
      default:
        return ar ? 'جودة كويسة' : 'Good quality';
    }
  }

  Future<void> _toggleBedtimeReminder(BuildContext context) async {
    final state = AppStateScope.of(context);
    final ar = state.language == 'ar';
    final next = !_reminderOn;

    if (next) {
      final granted = await Reminders.requestPermission();
      if (!granted) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                ar
                    ? 'فعّل إذن الإشعارات عشان تذكير النوم يوصلك'
                    : 'Enable notification permission for bedtime reminders',
              ),
            ),
          );
        }
        return;
      }
      // Schedule 1 hour before bedtime.
      final totalMins = ((state.bedtimeHour * 60 + state.bedtimeMinute) - 60 + 1440) % 1440;
      await Reminders.scheduleDaily(
        id: 60,
        hour: totalMins ~/ 60,
        minute: totalMins % 60,
        title: 'Dalin',
        body: ar
            ? 'باقي ساعة على وقت نومك — ريّح نفسك وقلّل الشاشات'
            : '1 hour until bedtime — time to wind down',
      );
    } else {
      await Reminders.cancel(60);
    }

    final p = await SharedPreferences.getInstance();
    await p.setBool('dalin_rem_sleep', next);
    if (!mounted) return;
    setState(() => _reminderOn = next);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            next
                ? (ar
                    ? 'تم تفعيل تذكير النوم قبل الميعاد بساعة'
                    : 'Bedtime reminder enabled (1 hour before)')
                : (ar ? 'تم إيقاف تذكير النوم' : 'Bedtime reminder turned off'),
          ),
        ),
      );
    }
  }

  Future<void> _pickBedtime(BuildContext context) async {
    final state = AppStateScope.of(context);
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: state.bedtimeHour,
        minute: state.bedtimeMinute,
      ),
    );
    if (picked == null) return;
    await state.setSleepPrefs(
      bedtimeHour: picked.hour,
      bedtimeMinute: picked.minute,
    );
    if (_reminderOn) {
      final totalMins = ((picked.hour * 60 + picked.minute) - 60 + 1440) % 1440;
      await Reminders.scheduleDaily(
        id: 60,
        hour: totalMins ~/ 60,
        minute: totalMins % 60,
        title: 'Dalin',
        body: state.language == 'ar'
            ? 'باقي ساعة على وقت نومك'
            : '1 hour until bedtime',
      );
    }
  }

  Future<void> _showLogSleepSheet(BuildContext context) async {
    final state = AppStateScope.of(context);
    final ar = state.language == 'ar';
    final journey = state.currentJourney;
    final today = DateTime.now();
    final todayStr = dateKey(today);

    final existing = journey.sleepEntries.where((e) => e.date == todayStr).toList();
    var minutes = existing.isNotEmpty ? existing.first.durationMinutes : 420;
    var quality = existing.isNotEmpty ? existing.first.quality : 'good';

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: DalinColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) => StatefulBuilder(
        builder: (ctx, setSheetState) => SafeArea(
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
                Text(
                  ar ? 'سجّل نوم امبارح' : 'Log last night’s sleep',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: DalinColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 16),
                Center(
                  child: Text(
                    '${formatDurationHm(minutes)} ${ar ? 'ساعة' : 'hrs'}',
                    style: const TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.w800,
                      color: DalinColors.lime,
                      fontFeatures: _tabular,
                    ),
                  ),
                ),
                Slider(
                  value: minutes.toDouble(),
                  min: 180,
                  max: 720,
                  divisions: 36,
                  activeColor: DalinColors.lime,
                  inactiveColor: DalinColors.surfaceElevated,
                  onChanged: (v) => setSheetState(
                    () => minutes = (v / 15).round() * 15,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  ar ? 'جودة النوم' : 'Sleep quality',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: DalinColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final code in ['good', 'fair', 'poor'])
                      ChoiceChip(
                        label: Text(_qualityLabel(code, ar)),
                        selected: quality == code,
                        onSelected: (_) => setSheetState(() => quality = code),
                      ),
                  ],
                ),
                const SizedBox(height: 18),
                FilledButton(
                  onPressed: () async {
                    await state.upsertSleepEntry(
                      journey.id,
                      SleepEntry(
                        date: todayStr,
                        durationMinutes: minutes,
                        bedtimeHour: state.bedtimeHour,
                        bedtimeMinute: state.bedtimeMinute,
                        quality: quality,
                      ),
                    );
                    if (sheetCtx.mounted) Navigator.pop(sheetCtx);
                  },
                  child: Text(ar ? 'حفظ النوم' : 'Save sleep'),
                ),
              ],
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
    final goalMinutes = state.sleepGoalMinutes;
    final goalHours = (goalMinutes / 60).toStringAsFixed(
      goalMinutes % 60 == 0 ? 0 : 1,
    );

    final byDate = <String, SleepEntry>{
      for (final e in journey.sleepEntries) e.date: e,
    };

    final today = DateTime.now();
    final last7Dates = [
      for (var i = 6; i >= 0; i--)
        DateTime(today.year, today.month, today.day - i),
    ];

    final sortedEntries = List<SleepEntry>.from(journey.sleepEntries)
      ..sort((a, b) => a.date.compareTo(b.date));
    final latest = sortedEntries.isNotEmpty ? sortedEntries.last : null;
    final heroMinutes = latest?.durationMinutes ?? 0;
    final heroFraction =
        goalMinutes <= 0 ? 0.0 : (heroMinutes / goalMinutes).clamp(0.0, 1.0);
    final bedtimeLabel = _formatTime(state.bedtimeHour, state.bedtimeMinute, ar);

    return Scaffold(
      backgroundColor: DalinColors.bg,
      appBar: AppBar(
        backgroundColor: DalinColors.bg,
        elevation: 0,
        actions: [
          IconButton(
            tooltip: ar ? 'مزامنة من Health Connect' : 'Sync from Health Connect',
            icon: const Icon(Icons.sync, size: 20, color: DalinColors.lime),
            onPressed: () async {
              final res = await state.syncSleepAndWeightFromHealthConnect(
                journey.id,
                requestPermissionIfNeeded: true,
              );
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    res.synced && res.sleepMinutes != null
                        ? (ar
                            ? 'تم سحب نوم آخر ليلة: ${formatDurationHm(res.sleepMinutes!)} ساعة'
                            : 'Synced last night’s sleep: ${formatDurationHm(res.sleepMinutes!)} hrs')
                        : (ar
                            ? 'مفيش تسجيل نوم جديد في Health Connect حالياً'
                            : 'No new sleep record found in Health Connect'),
                  ),
                ),
              );
            },
          ),
          TextButton.icon(
            onPressed: () => _showLogSleepSheet(context),
            icon: const Icon(LucideIcons.plus, size: 17),
            label: Text(ar ? 'سجّل نوم' : 'Log sleep'),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 4, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                ar ? 'النوم' : 'Sleep',
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: DalinColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                ar ? 'آخر 7 ليالي' : 'Last 7 nights',
                style: const TextStyle(
                  fontSize: 14,
                  color: DalinColors.textSecondary,
                ),
              ),
              const SizedBox(height: 20),

              Expanded(
                child: ListView(
                  physics: const BouncingScrollPhysics(),
                  children: [
                    // Hero duration
                    Text(
                      ar ? 'نوم امبارح' : 'Last logged night',
                      style: const TextStyle(
                        fontSize: 14,
                        color: DalinColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    InkWell(
                      onTap: () => _showLogSleepSheet(context),
                      borderRadius: BorderRadius.circular(14),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            latest == null ? '—:—' : formatDurationHm(heroMinutes),
                            style: const TextStyle(
                              fontSize: 52,
                              height: 1.05,
                              fontWeight: FontWeight.w800,
                              color: DalinColors.textPrimary,
                              fontFeatures: _tabular,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            ar ? 'ساعة' : 'hrs',
                            style: const TextStyle(
                              fontSize: 16,
                              color: DalinColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: heroFraction,
                        minHeight: 7,
                        backgroundColor: DalinColors.surfaceElevated,
                        valueColor:
                            const AlwaysStoppedAnimation(DalinColors.lime),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          ar ? 'الهدف $goalHours ساعات' : 'Goal $goalHours hrs',
                          style: const TextStyle(
                            fontSize: 13,
                            color: DalinColors.textSecondary,
                            fontFeatures: _tabular,
                          ),
                        ),
                        Text(
                          latest == null
                              ? (ar ? 'اضغط لتسجيل أول ليلة' : 'Tap to log first night')
                              : _qualityLabel(latest.quality, ar),
                          style: const TextStyle(
                            fontSize: 13,
                            color: DalinColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 28),

                    // 7-day bar chart
                    SizedBox(
                      height: 150,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          for (var i = 0; i < last7Dates.length; i++)
                            Builder(
                              builder: (context) {
                                final d = last7Dates[i];
                                final entry = byDate[dateKey(d)];
                                final mins = entry?.durationMinutes ?? 0;
                                final isLatest = i == last7Dates.length - 1;
                                final barHeight = entry == null
                                    ? 18.0
                                    : (24 + ((mins / 600).clamp(0.0, 1.0) * 92));
                                final dayLabel = ar
                                    ? _arDays[d.weekday - 1]
                                    : _enDays[d.weekday - 1];
                                return Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                    ),
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        AnimatedContainer(
                                          duration:
                                              const Duration(milliseconds: 220),
                                          height: barHeight,
                                          decoration: BoxDecoration(
                                            color: isLatest && entry != null
                                                ? DalinColors.lime
                                                : (entry != null
                                                    ? DalinColors.surfaceElevated
                                                    : DalinColors.surface),
                                            borderRadius:
                                                BorderRadius.circular(8),
                                            border: entry == null
                                                ? Border.all(
                                                    color: DalinColors.border,
                                                  )
                                                : null,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          dayLabel,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: isLatest
                                                ? DalinColors.textPrimary
                                                : DalinColors.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 26),

                    // Suggested bedtime row
                    InkWell(
                      onTap: () => _pickBedtime(context),
                      borderRadius: BorderRadius.circular(14),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 16,
                          horizontal: 4,
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.bed_outlined,
                              color: DalinColors.lime,
                              size: 24,
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    ar ? 'وقت النوم' : 'Bedtime',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: DalinColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    ar
                                        ? 'المقترح الليلة (اضغط للتعديل)'
                                        : 'Suggested tonight (tap to edit)',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: DalinColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              bedtimeLabel,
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
                    ),
                    const Divider(color: DalinColors.border, height: 1),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => _toggleBedtimeReminder(context),
                style: FilledButton.styleFrom(
                  backgroundColor: DalinColors.lime,
                  foregroundColor: DalinColors.onLime,
                  minimumSize: const Size.fromHeight(54),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                child: Text(
                  _reminderOn
                      ? (ar ? 'تذكير النوم مفعّل' : 'Bedtime reminder active')
                      : (ar ? 'فعّل تذكير النوم' : 'Enable bedtime reminder'),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                ar ? 'قبل النوم بساعة' : '1 hour before bedtime',
                textAlign: TextAlign.center,
                style: const TextStyle(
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
