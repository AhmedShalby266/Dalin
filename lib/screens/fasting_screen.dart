import 'dart:async';
import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../logic.dart';
import '../main.dart';
import '../state/app_state.dart';
import '../widgets/dalin_ui.dart';

class FastingScreen extends StatefulWidget {
  const FastingScreen({super.key});

  @override
  State<FastingScreen> createState() => _FastingScreenState();
}

class _FastingScreenState extends State<FastingScreen> {
  static const _tabular = [FontFeature.tabularFigures()];
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  String _formatClockTime(DateTime dt, bool ar) {
    final period = dt.hour >= 12 ? (ar ? 'م' : 'PM') : (ar ? 'ص' : 'AM');
    final h12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final mm = dt.minute.toString().padLeft(2, '0');
    return '$h12:$mm $period';
  }

  String _stageText(Duration elapsed, bool ar) {
    final hours = elapsed.inMinutes / 60.0;
    if (hours < 4) {
      return ar
          ? 'مرحلة الهضم — الجسم بيهضم آخر وجبة'
          : 'Digestive phase — processing your last meal';
    }
    if (hours < 12) {
      return ar
          ? 'تنظيم الأنسولين وبداية السحب من الجليكوجين'
          : 'Insulin dropping & using stored glycogen';
    }
    if (hours < 16) {
      return ar
          ? 'بداية حرق الدهون (Fat Burning)'
          : 'Fat burning zone activated';
    }
    return ar
        ? 'حرق دهون عميق — عاش!'
        : 'Deep fat burning zone — great work!';
  }

  Future<void> _editStartTime(BuildContext context) async {
    final state = AppStateScope.of(context);
    final ar = state.language == 'ar';
    final currentStart = state.fasting.activeStartIso != null
        ? (DateTime.tryParse(state.fasting.activeStartIso!) ?? DateTime.now())
        : DateTime.now();

    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(currentStart),
    );
    if (picked == null || !context.mounted) return;

    final now = DateTime.now();
    var candidate = DateTime(
      now.year,
      now.month,
      now.day,
      picked.hour,
      picked.minute,
    );
    // If chosen time is in the future today, assume it was yesterday evening.
    if (candidate.isAfter(now)) {
      candidate = candidate.subtract(const Duration(days: 1));
    }
    await state.startFasting(startTime: candidate);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            ar
                ? 'تم تعديل بداية الصيام لـ ${_formatClockTime(candidate, true)}'
                : 'Fast start updated to ${_formatClockTime(candidate, false)}',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    DalinColors.sync(context);
    final state = AppStateScope.of(context);
    final ar = state.language == 'ar';
    final fasting = state.fasting;
    final prog = computeFastingProgress(fasting);
    const plans = [
      (14, '14:10'),
      (16, '16:8'),
      (18, '18:6'),
      (20, '20:4'),
    ];
    final history = fasting.history.reversed.take(7).toList();

    return Scaffold(
      backgroundColor: DalinColors.bg,
      appBar: AppBar(
        backgroundColor: DalinColors.bg,
        elevation: 0,
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 16, 28),
          children: [
            DalinPageHeader(
              title: ar ? 'الصيام المتقطع' : 'Intermittent fasting',
              subtitle: ar
                  ? 'خطة ${fasting.targetHours}:${24 - fasting.targetHours} · متابعة هادية بدون ضغط'
                  : '${fasting.targetHours}:${24 - fasting.targetHours} plan · calm fasting timer',
            ),
            const SizedBox(height: 16),

            // ---- Plan Selector ----
            Row(
              children: plans.map((p) {
                final selected = fasting.targetHours == p.$1;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsetsDirectional.only(
                      end: p.$1 == 20 ? 0 : 8,
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => state.setFastingTargetHours(p.$1),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 11),
                        decoration: BoxDecoration(
                          color: selected
                              ? DalinColors.lime
                              : DalinColors.surface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: selected
                                ? DalinColors.lime
                                : DalinColors.border,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          p.$2,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: selected
                                ? DalinColors.onLime
                                : DalinColors.textPrimary,
                            fontFeatures: _tabular,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),

            // ---- Live Timer Card ----
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: DalinColors.surface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: prog.isFasting
                      ? DalinColors.lime.withValues(alpha: 0.45)
                      : DalinColors.border,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(
                            LucideIcons.clock,
                            color: DalinColors.lime,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            prog.isFasting
                                ? (prog.goalReached
                                    ? (ar ? 'تم هدف الصيام!' : 'Fast goal reached!')
                                    : (ar ? 'صايم حالياً' : 'Fasting now'))
                                : (ar ? 'وقت الأكل' : 'Eating window'),
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: prog.isFasting
                                  ? DalinColors.lime
                                  : DalinColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      if (prog.isFasting)
                        Text(
                          '${(prog.percent * 100).round()}%',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: DalinColors.lime,
                            fontFeatures: _tabular,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Center(
                    child: Text(
                      prog.isFasting
                          ? formatDurationHms(prog.elapsed)
                          : '${fasting.targetHours}:00:00',
                      style: TextStyle(
                        fontSize: 44,
                        fontWeight: FontWeight.w800,
                        color: DalinColors.textPrimary,
                        letterSpacing: 1.0,
                        fontFeatures: _tabular,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Center(
                    child: Text(
                      prog.isFasting
                          ? (prog.goalReached
                              ? (ar
                                  ? 'وصلت لـ ${fasting.targetHours} ساعة — تقدر تفطر وقت ما تحب'
                                  : 'You reached ${fasting.targetHours}h — break fast whenever ready')
                              : (ar
                                  ? 'باقي ${formatDurationHm(prog.remaining.inMinutes)} ساعة · الإفطار الساعة ${_formatClockTime(prog.targetEndTime!, true)}'
                                  : '${formatDurationHm(prog.remaining.inMinutes)} left · Break fast at ${_formatClockTime(prog.targetEndTime!, false)}'))
                          : (ar
                              ? 'اضغط ابدأ بعد آخر وجبة عشان العدّاد يحسب لك بالثانية'
                              : 'Tap start after your last meal to begin tracking'),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: DalinColors.textSecondary,
                        fontFeatures: _tabular,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: prog.percent,
                      minHeight: 8,
                      backgroundColor: DalinColors.surfaceElevated,
                      valueColor: AlwaysStoppedAnimation(DalinColors.lime),
                    ),
                  ),
                  if (prog.isFasting) ...[
                    const SizedBox(height: 14),
                    Text(
                      _stageText(prog.elapsed, ar),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: DalinColors.textPrimary,
                      ),
                    ),
                    if (prog.startTime != null) ...[
                      const SizedBox(height: 6),
                      Center(
                        child: TextButton(
                          onPressed: () => _editStartTime(context),
                          child: Text(
                            ar
                                ? 'بداية الصيام: ${_formatClockTime(prog.startTime!, true)} (تعديل)'
                                : 'Started: ${_formatClockTime(prog.startTime!, false)} (edit)',
                            style: TextStyle(
                              fontSize: 12,
                              color: DalinColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                  const SizedBox(height: 14),
                  if (!prog.isFasting)
                    FilledButton(
                      onPressed: () => state.startFasting(),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(50),
                      ),
                      child: Text(
                        ar
                            ? 'ابدأ صيام ${fasting.targetHours} ساعة الآن'
                            : 'Start ${fasting.targetHours}h fast now',
                      ),
                    )
                  else
                    FilledButton(
                      onPressed: () async {
                        final session = await state.endFasting();
                        if (!context.mounted) return;
                        final mins = session?.durationMinutes ?? 0;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              ar
                                  ? 'ألف هنا! صمت ${formatDurationHm(mins)} ساعة'
                                  : 'Fast finished! Duration: ${formatDurationHm(mins)} hrs',
                            ),
                          ),
                        );
                      },
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(50),
                      ),
                      child: Text(
                        ar ? 'إنهاء الصيام (وقت الإفطار)' : 'End fast (break fast)',
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ---- Recent Fasting Sessions ----
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: DalinColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: DalinColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ar ? 'آخر جلسات الصيام' : 'Recent fasts',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: DalinColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (history.isEmpty)
                    Text(
                      ar
                          ? 'لسه مفيش جلسات مكتملة — ابدأ أول صيام ليك النهارده.'
                          : 'No completed fasts yet — start your first fast today.',
                      style: TextStyle(
                        fontSize: 13,
                        color: DalinColors.textSecondary,
                      ),
                    )
                  else
                    ...history.map((s) {
                      final endDt = DateTime.tryParse(s.endIso);
                      final dateText = endDt != null ? dateKey(endDt) : '';
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          children: [
                            Icon(
                              s.completed
                                  ? LucideIcons.checkCircle2
                                  : LucideIcons.clock,
                              size: 18,
                              color: s.completed
                                  ? DalinColors.lime
                                  : DalinColors.textMuted,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                ar
                                    ? 'صيام ${formatDurationHm(s.durationMinutes)} ساعة (خطة ${s.targetHours}:${24 - s.targetHours})'
                                    : '${formatDurationHm(s.durationMinutes)} hrs (${s.targetHours}:${24 - s.targetHours})',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: DalinColors.textPrimary,
                                  fontFeatures: _tabular,
                                ),
                              ),
                            ),
                            Text(
                              dateText,
                              style: TextStyle(
                                fontSize: 12,
                                color: DalinColors.textSecondary,
                                fontFeatures: _tabular,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
