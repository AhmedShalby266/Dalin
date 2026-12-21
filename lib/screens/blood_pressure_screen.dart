// DALIN-V12: optional Blood Pressure tracker screen ("متابعة بس، مش تشخيص") with real logging, weekly average, and reminder.
import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../logic.dart';
import '../main.dart';
import '../models.dart';
import '../state/app_state.dart';
import '../streak/reminders.dart';

class BloodPressureScreen extends StatelessWidget {
  const BloodPressureScreen({super.key});

  static const _tabular = [FontFeature.tabularFigures()];

  String _contextLabel(String code, bool ar) {
    switch (code) {
      case 'before_breakfast':
        return ar ? 'قبل الفطار' : 'Before breakfast';
      case 'after_meal':
        return ar ? 'بعد الأكل' : 'After meal';
      case 'evening':
        return ar ? 'مساءً' : 'Evening';
      default:
        return ar ? 'وقت الراحة' : 'At rest';
    }
  }

  String _formatTime(DateTime dt, bool ar) {
    final period = dt.hour >= 12 ? (ar ? 'م' : 'PM') : (ar ? 'ص' : 'AM');
    final h12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final mm = dt.minute.toString().padLeft(2, '0');
    final isToday = dateKey(dt) == dateKey(DateTime.now());
    return isToday
        ? (ar ? 'النهارده $h12:$mm $period' : 'Today $h12:$mm $period')
        : '${dateKey(dt)} · $h12:$mm $period';
  }

  String _formatHm(int hour, int minute, bool ar) {
    final period = hour >= 12 ? (ar ? 'م' : 'PM') : (ar ? 'ص' : 'AM');
    final h12 = hour % 12 == 0 ? 12 : hour % 12;
    final mm = minute.toString().padLeft(2, '0');
    return '$h12:$mm $period';
  }

  Future<void> _showLogSheet(BuildContext context) async {
    final state = AppStateScope.of(context);
    final ar = state.language == 'ar';
    final sysCtrl = TextEditingController(text: '120');
    final diaCtrl = TextEditingController(text: '80');
    var selectedContext = 'before_breakfast';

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
                    ar ? 'سجّل قياس ضغط جديد' : 'Log blood pressure reading',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: DalinColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: sysCtrl,
                          keyboardType: TextInputType.number,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            fontFeatures: _tabular,
                          ),
                          decoration: InputDecoration(
                            labelText: ar ? 'العلوي (Systolic)' : 'Systolic',
                            hintText: '120',
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: diaCtrl,
                          keyboardType: TextInputType.number,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            fontFeatures: _tabular,
                          ),
                          decoration: InputDecoration(
                            labelText: ar ? 'السفلي (Diastolic)' : 'Diastolic',
                            hintText: '80',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final code in [
                        'before_breakfast',
                        'after_meal',
                        'evening',
                        'rest',
                      ])
                        ChoiceChip(
                          label: Text(_contextLabel(code, ar)),
                          selected: selectedContext == code,
                          onSelected: (_) =>
                              setSheetState(() => selectedContext = code),
                        ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  FilledButton(
                    onPressed: () async {
                      final sys = int.tryParse(sysCtrl.text.trim());
                      final dia = int.tryParse(diaCtrl.text.trim());
                      if (sys == null ||
                          dia == null ||
                          sys < 60 ||
                          sys > 260 ||
                          dia < 40 ||
                          dia > 160) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              ar
                                  ? 'اكتب أرقام قياس صحيحة'
                                  : 'Enter valid blood pressure values',
                            ),
                          ),
                        );
                        return;
                      }
                      await state.addBloodPressureEntry(
                        state.currentJourney.id,
                        BloodPressureEntry(
                          id: 'bp-${DateTime.now().microsecondsSinceEpoch}',
                          dateTimeIso: DateTime.now().toIso8601String(),
                          systolic: sys,
                          diastolic: dia,
                          context: selectedContext,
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
    sysCtrl.dispose();
    diaCtrl.dispose();
  }

  Future<void> _configureReminder(BuildContext context) async {
    final state = AppStateScope.of(context);
    final ar = state.language == 'ar';
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: state.bpReminderHour,
        minute: state.bpReminderMinute,
      ),
    );
    if (picked == null) return;
    final granted = await Reminders.requestPermission();
    if (granted) {
      await Reminders.scheduleDaily(
        id: 61,
        hour: picked.hour,
        minute: picked.minute,
        title: 'Dalin',
        body: ar ? 'وقت قياس ضغط الدم وإنت مرتاح' : 'Time to check blood pressure',
      );
      await state.setBpReminder(
        enabled: true,
        hour: picked.hour,
        minute: picked.minute,
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              ar ? 'تم ضبط تذكير قياس الضغط' : 'BP reminder updated',
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final ar = state.language == 'ar';
    final journey = state.currentJourney;
    final entries = List<BloodPressureEntry>.from(journey.bloodPressureEntries)
      ..sort((a, b) => a.dateTimeIso.compareTo(b.dateTimeIso));

    final latest = entries.isNotEmpty ? entries.last : null;
    final latestDt =
        latest == null ? null : DateTime.tryParse(latest.dateTimeIso);

    final weekCutoff = DateTime.now().subtract(const Duration(days: 7));
    final weekEntries = entries.where((e) {
      final dt = DateTime.tryParse(e.dateTimeIso);
      return dt != null && dt.isAfter(weekCutoff);
    }).toList();

    final avgSys = weekEntries.isEmpty
        ? null
        : (weekEntries.map((e) => e.systolic).reduce((a, b) => a + b) /
                weekEntries.length)
            .round();
    final avgDia = weekEntries.isEmpty
        ? null
        : (weekEntries.map((e) => e.diastolic).reduce((a, b) => a + b) /
                weekEntries.length)
            .round();
    final weekDaysCount = weekEntries
        .map((e) {
          final dt = DateTime.tryParse(e.dateTimeIso);
          return dt == null ? e.dateTimeIso : dateKey(dt);
        })
        .toSet()
        .length;

    final barFraction =
        latest == null ? 0.0 : ((latest.systolic - 80) / 100).clamp(0.1, 1.0);

    Widget metricRow({
      required IconData icon,
      required String title,
      required String subtitle,
      required String value,
      VoidCallback? onTap,
    }) {
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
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
                ar ? 'ضغط الدم' : 'Blood pressure',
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
                          latest == null
                              ? '—/—'
                              : '${latest.systolic}/${latest.diastolic}',
                          style: const TextStyle(
                            fontSize: 50,
                            height: 1.05,
                            fontWeight: FontWeight.w800,
                            color: DalinColors.textPrimary,
                            fontFeatures: _tabular,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          ar ? 'مم زئبق' : 'mmHg',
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
                          latestDt == null
                              ? (ar ? 'لسه مفيش قياسات' : 'No readings yet')
                              : _formatTime(latestDt, ar),
                          style: const TextStyle(
                            fontSize: 13,
                            color: DalinColors.textSecondary,
                            fontFeatures: _tabular,
                          ),
                        ),
                        Text(
                          latest == null
                              ? ''
                              : _contextLabel(latest.context, ar),
                          style: const TextStyle(
                            fontSize: 13,
                            color: DalinColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    metricRow(
                      icon: LucideIcons.heartPulse,
                      title: ar ? 'متوسط الأسبوع' : 'Weekly average',
                      subtitle: ar
                          ? '${weekEntries.length} قياسات'
                          : '${weekEntries.length} readings',
                      value: avgSys == null ? '—' : '$avgSys/$avgDia',
                    ),
                    const Divider(color: DalinColors.border, height: 1),
                    metricRow(
                      icon: LucideIcons.calendarCheck,
                      title: ar ? 'قياسات الأسبوع' : 'Days this week',
                      subtitle: ar ? 'من 7 أيام' : 'of 7 days',
                      value: ar ? '$weekDaysCount أيام' : '$weekDaysCount days',
                    ),
                    const Divider(color: DalinColors.border, height: 1),
                    metricRow(
                      icon: Icons.alarm_outlined,
                      title: ar ? 'تذكير القياس' : 'Measurement reminder',
                      subtitle: state.bpReminderEnabled
                          ? (ar ? 'كل يوم (اضغط للتعديل)' : 'Daily (tap to edit)')
                          : (ar ? 'اضغط لتفعيل تذكير يومي' : 'Tap to set daily reminder'),
                      value: _formatHm(
                        state.bpReminderHour,
                        state.bpReminderMinute,
                        ar,
                      ),
                      onTap: () => _configureReminder(context),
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
                            '${e.systolic}/${e.diastolic} ${ar ? 'مم زئبق' : 'mmHg'}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: DalinColors.textPrimary,
                              fontFeatures: _tabular,
                            ),
                          ),
                          subtitle: Text(
                            '${dt != null ? _formatTime(dt, ar) : e.dateTimeIso} · ${_contextLabel(e.context, ar)}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: DalinColors.textSecondary,
                            ),
                          ),
                          trailing: IconButton(
                            onPressed: () => state.deleteBloodPressureEntry(
                              journey.id,
                              e.id,
                            ),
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
                ar ? 'وإنت قاعد ومرتاح' : 'While seated and rested',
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
