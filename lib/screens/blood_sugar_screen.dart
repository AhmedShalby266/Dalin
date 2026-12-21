// DALIN-V12: optional Blood Sugar tracker screen ("متابعة بس، مش تشخيص") with fasting/post-meal averages and real logging.
import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../logic.dart';
import '../main.dart';
import '../models.dart';
import '../state/app_state.dart';

class BloodSugarScreen extends StatelessWidget {
  const BloodSugarScreen({super.key});

  static const _tabular = [FontFeature.tabularFigures()];

  String _timingLabel(String code, bool ar) {
    switch (code) {
      case 'fasting':
        return ar ? 'صايم' : 'Fasting';
      case 'post_meal':
        return ar ? 'بعد الأكل' : 'After meal';
      default:
        return ar ? 'عشوائي' : 'Random';
    }
  }

  String _formatShortTime(DateTime dt, bool ar) {
    final period = dt.hour >= 12 ? (ar ? 'م' : 'PM') : (ar ? 'ص' : 'AM');
    final h12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final mm = dt.minute.toString().padLeft(2, '0');
    return '$h12:$mm $period';
  }

  Future<void> _showLogSheet(BuildContext context) async {
    final state = AppStateScope.of(context);
    final ar = state.language == 'ar';
    final valCtrl = TextEditingController(text: '100');
    final noteCtrl = TextEditingController();
    var timing = 'fasting';

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: DalinColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(sheetCtx).viewInsets.bottom,
          ),
          child: SafeArea(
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
                    ar ? 'سجّل قياس سكر جديد' : 'Log blood sugar reading',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: DalinColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: valCtrl,
                    keyboardType: TextInputType.number,
                    autofocus: true,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      fontFeatures: _tabular,
                    ),
                    decoration: InputDecoration(
                      labelText: ar
                          ? 'القياس (مجم/ديسيلتر)'
                          : 'Reading (mg/dL)',
                      hintText: '104',
                    ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final code in ['fasting', 'post_meal', 'random'])
                        ChoiceChip(
                          label: Text(_timingLabel(code, ar)),
                          selected: timing == code,
                          onSelected: (_) => setSheetState(() => timing = code),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: noteCtrl,
                    decoration: InputDecoration(
                      labelText: ar
                          ? 'وقت آخر وجبة أو ملاحظة (اختياري)'
                          : 'Last meal time / note (optional)',
                    ),
                  ),
                  const SizedBox(height: 18),
                  FilledButton(
                    onPressed: () async {
                      final val = int.tryParse(valCtrl.text.trim());
                      if (val == null || val < 30 || val > 600) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              ar
                                  ? 'اكتب رقم قياس صحيح (30 إلى 600)'
                                  : 'Enter a valid reading (30–600 mg/dL)',
                            ),
                          ),
                        );
                        return;
                      }
                      await state.addBloodSugarEntry(
                        state.currentJourney.id,
                        BloodSugarEntry(
                          id: 'bs-${DateTime.now().microsecondsSinceEpoch}',
                          dateTimeIso: DateTime.now().toIso8601String(),
                          valueMgDl: val,
                          timing: timing,
                          note: noteCtrl.text.trim(),
                        ),
                      );
                      if (sheetCtx.mounted) Navigator.pop(sheetCtx);
                    },
                    child: Text(ar ? 'حفظ القياس' : 'Save reading'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    valCtrl.dispose();
    noteCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final ar = state.language == 'ar';
    final journey = state.currentJourney;
    final entries = List<BloodSugarEntry>.from(journey.bloodSugarEntries)
      ..sort((a, b) => a.dateTimeIso.compareTo(b.dateTimeIso));

    final latest = entries.isNotEmpty ? entries.last : null;
    final latestDt =
        latest == null ? null : DateTime.tryParse(latest.dateTimeIso);

    final weekCutoff = DateTime.now().subtract(const Duration(days: 7));
    final weekEntries = entries.where((e) {
      final dt = DateTime.tryParse(e.dateTimeIso);
      return dt != null && dt.isAfter(weekCutoff);
    }).toList();

    final fastingWeek =
        weekEntries.where((e) => e.timing == 'fasting').toList();
    final fastingAvg = fastingWeek.isEmpty
        ? null
        : (fastingWeek.map((e) => e.valueMgDl).reduce((a, b) => a + b) /
                fastingWeek.length)
            .round();

    final postMealEntries =
        entries.where((e) => e.timing == 'post_meal').toList();
    final latestPostMeal =
        postMealEntries.isNotEmpty ? postMealEntries.last : null;

    final weekDaysCount = weekEntries
        .map((e) {
          final dt = DateTime.tryParse(e.dateTimeIso);
          return dt == null ? e.dateTimeIso : dateKey(dt);
        })
        .toSet()
        .length;

    final barFraction =
        latest == null ? 0.0 : ((latest.valueMgDl - 50) / 150).clamp(0.1, 1.0);

    Widget metricRow({
      required IconData icon,
      required String title,
      required String subtitle,
      required String value,
    }) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 4),
        child: Row(
          children: [
            Icon(icon, color: DalinColors.lime, size: 22),
            const SizedBox(width: 14),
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
                  const SizedBox(height: 3),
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
            Text(
              value,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: DalinColors.textPrimary,
                fontFeatures: _tabular,
              ),
            ),
          ],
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
                ar ? 'سكر الدم' : 'Blood sugar',
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: DalinColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                ar
                    ? 'متابعة بس، مش تشخيص'
                    : 'Personal tracking only, not medical diagnosis',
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
                    Text(
                      ar ? 'آخر قياس' : 'Latest reading',
                      style: const TextStyle(
                        fontSize: 14,
                        color: DalinColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          latest == null ? '—' : '${latest.valueMgDl}',
                          style: const TextStyle(
                            fontSize: 54,
                            height: 1.05,
                            fontWeight: FontWeight.w800,
                            color: DalinColors.textPrimary,
                            fontFeatures: _tabular,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          ar ? 'مجم/ديسيلتر' : 'mg/dL',
                          style: const TextStyle(
                            fontSize: 15,
                            color: DalinColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: barFraction,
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
                          latest == null || latestDt == null
                              ? (ar ? 'لسه مفيش قياسات' : 'No readings yet')
                              : '${_timingLabel(latest.timing, ar)} · ${_formatShortTime(latestDt, ar)}',
                          style: const TextStyle(
                            fontSize: 13,
                            color: DalinColors.textSecondary,
                            fontFeatures: _tabular,
                          ),
                        ),
                        Text(
                          latestDt == null
                              ? ''
                              : (dateKey(latestDt) == dateKey(DateTime.now())
                                  ? (ar ? 'النهارده' : 'Today')
                                  : dateKey(latestDt)),
                          style: const TextStyle(
                            fontSize: 13,
                            color: DalinColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    metricRow(
                      icon: LucideIcons.droplet,
                      title: ar ? 'متوسط الأسبوع' : 'Weekly average',
                      subtitle: ar ? 'صايم' : 'Fasting',
                      value: fastingAvg == null ? '—' : '$fastingAvg',
                    ),
                    const Divider(color: DalinColors.border, height: 1),
                    metricRow(
                      icon: LucideIcons.utensils,
                      title: ar ? 'بعد الأكل' : 'After meal',
                      subtitle: ar ? 'آخر قياس' : 'Latest reading',
                      value: latestPostMeal == null
                          ? '—'
                          : '${latestPostMeal.valueMgDl}',
                    ),
                    const Divider(color: DalinColors.border, height: 1),
                    metricRow(
                      icon: LucideIcons.calendarCheck,
                      title: ar ? 'قياسات الأسبوع' : 'Days this week',
                      subtitle: ar ? 'من 7 أيام' : 'of 7 days',
                      value: ar ? '$weekDaysCount أيام' : '$weekDaysCount days',
                    ),
                    const Divider(color: DalinColors.border, height: 1),
                    if (entries.isNotEmpty) ...[
                      const SizedBox(height: 20),
                      Text(
                        ar ? 'آخر القياسات المسجلة' : 'Recent readings',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: DalinColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...entries.reversed.take(8).map((e) {
                        final dt = DateTime.tryParse(e.dateTimeIso);
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            '${e.valueMgDl} ${ar ? 'مجم/ديسيلتر' : 'mg/dL'} · ${_timingLabel(e.timing, ar)}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: DalinColors.textPrimary,
                              fontFeatures: _tabular,
                            ),
                          ),
                          subtitle: Text(
                            '${dt != null ? '${dateKey(dt)} ${_formatShortTime(dt, ar)}' : e.dateTimeIso}${e.note.isNotEmpty ? ' · ${e.note}' : ''}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: DalinColors.textSecondary,
                            ),
                          ),
                          trailing: IconButton(
                            onPressed: () =>
                                state.deleteBloodSugarEntry(journey.id, e.id),
                            icon: const Icon(
                              LucideIcons.trash2,
                              size: 17,
                              color: DalinColors.textMuted,
                            ),
                          ),
                        );
                      }),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => _showLogSheet(context),
                style: FilledButton.styleFrom(
                  backgroundColor: DalinColors.lime,
                  foregroundColor: DalinColors.onLime,
                  minimumSize: const Size.fromHeight(54),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                child: Text(
                  ar ? 'سجّل قياس جديد' : 'Log new reading',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                ar ? 'اكتب وقت آخر وجبة' : 'Include your last meal time',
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
