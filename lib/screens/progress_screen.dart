// DALIN-HOME-V10: added isExpanded to energy dropdown to prevent overflow on narrow screens (2026-12-19).
// DALIN-HOME-V7: impeccable mobile progress screen — zero emojis, LTR fl_chart, tabular history & delete confirmation sheet (2026-12-19).
// DALIN-HOME-V6: shipped with calm home design pack (2026-12-19).
import 'dart:ui' show FontFeature;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../logic.dart';
import '../logic/calculator_logic.dart';
import '../main.dart';
import '../models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';
import 'achievements_screen.dart';
import 'blood_pressure_screen.dart';
import 'blood_sugar_screen.dart';

const _energyCodes = [
  'start',
  'excellent',
  'very_good',
  'average',
  'tired',
];

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  static const _tabular = [FontFeature.tabularFigures()];

  final _weightController = TextEditingController();
  final _waistController = TextEditingController();
  final _noteController = TextEditingController();
  String _date = dateKey(DateTime.now());
  String _energy = 'excellent';

  @override
  void dispose() {
    _weightController.dispose();
    _waistController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<bool?> _confirmDeleteEntry(
    BuildContext context,
    String title,
    String subtitle,
    String cancelLabel,
    String deleteLabel,
  ) {
    return showModalBottomSheet<bool>(
      context: context,
      backgroundColor: DalinColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => SafeArea(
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
              const SizedBox(height: 20),
              Text(
                title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: DalinColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 14,
                  color: DalinColors.textSecondary,
                  fontFeatures: _tabular,
                ),
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () => Navigator.pop(sheetContext, true),
                style: FilledButton.styleFrom(
                  backgroundColor: DalinColors.danger,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(deleteLabel),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () => Navigator.pop(sheetContext, false),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                child: Text(cancelLabel),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    DalinColors.sync(context);
    final state = AppStateScope.of(context);
    final s = state.strings;
    final ar = state.language == 'ar';
    final journey = state.currentJourney;
    final entries = List<WeightEntry>.from(journey.weightEntries)
      ..sort((a, b) => a.date.compareTo(b.date));

    final achievements = computeAchievements(journey, ar: ar);
    final unlockedCount = achievements.where((e) => e.unlocked).length;
    final bpList = journey.bloodPressureEntries;
    final latestBp = bpList.isNotEmpty ? bpList.last : null;
    final bsList = journey.bloodSugarEntries;
    final latestBs = bsList.isNotEmpty ? bsList.last : null;
    final modules = state.healthModules;
    final chevron = ar ? LucideIcons.chevronLeft : LucideIcons.chevronRight;

    Widget hubRow({
      required IconData icon,
      required String title,
      required String subtitle,
      required String value,
      required VoidCallback onTap,
    }) {
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: DalinColors.limeSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Icon(icon, color: DalinColors.lime, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: DalinColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: DalinColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                value,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: DalinColors.lime,
                  fontFeatures: _tabular,
                ),
              ),
              const SizedBox(width: 4),
              Icon(chevron, size: 18, color: DalinColors.textMuted),
            ],
          ),
        ),
      );
    }

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 24),
      children: [
        // ---- Screen Title ----
        Text(
          ar ? 'التقدم' : s.t('progress'),
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w800,
            color: DalinColors.textPrimary,
          ),
        ),
        const SizedBox(height: 12),

        // ---- 0. Achievements + Optional Health Trackers Hub ----
        Container(
          decoration: BoxDecoration(
            color: DalinColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: DalinColors.border),
          ),
          child: Column(
            children: [
              hubRow(
                icon: Icons.emoji_events_outlined,
                title: ar ? 'إنجازاتك' : 'Achievements',
                subtitle: ar
                    ? 'السلاسل ونزول الوزن والالتزام'
                    : 'Streaks, milestones & adherence',
                value: ar
                    ? '$unlockedCount / ${achievements.length}'
                    : '$unlockedCount/${achievements.length}',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const AchievementsScreen()),
                ),
              ),
              if (modules.bloodPressureEnabled) ...[
                Divider(height: 1, color: DalinColors.border),
                hubRow(
                  icon: LucideIcons.heartPulse,
                  title: ar ? 'ضغط الدم' : 'Blood pressure',
                  subtitle: ar ? 'متابعة بس، مش تشخيص' : 'Tracking only',
                  value: latestBp == null
                      ? (ar ? 'سجّل' : 'Log')
                      : '${latestBp.systolic}/${latestBp.diastolic}',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const BloodPressureScreen(),
                    ),
                  ),
                ),
              ],
              if (modules.bloodSugarEnabled) ...[
                Divider(height: 1, color: DalinColors.border),
                hubRow(
                  icon: LucideIcons.droplet,
                  title: ar ? 'سكر الدم' : 'Blood sugar',
                  subtitle: ar ? 'متابعة بس، مش تشخيص' : 'Tracking only',
                  value: latestBs == null
                      ? (ar ? 'سجّل' : 'Log')
                      : '${latestBs.valueMgDl}',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const BloodSugarScreen()),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),

        // ---- 0b. Weekly Steps Chart & Insights ----
        Builder(
          builder: (context) {
            final weekly = computeWeeklyStepsSummary(journey);
            final goalSteps = state.calculatorProfile.dailyStepsGoal;
            final maxSteps = weekly.days.fold<int>(
              goalSteps,
              (m, d) => d.steps > m ? d.steps : m,
            );
            const arShort = ['اتن', 'تلا', 'أرب', 'خمي', 'جمع', 'سبت', 'أحد'];
            const enShort = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
            final delta = weekly.deltaPercent;

            return Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: DalinColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: DalinColors.border),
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
                            LucideIcons.footprints,
                            color: DalinColors.lime,
                            size: 17,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            ar ? 'ملخص آخر 7 أيام' : 'Last 7 days',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: DalinColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      if (delta != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: delta >= 0
                                ? DalinColors.limeSoft
                                : DalinColors.surfaceElevated,
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            delta >= 0
                                ? (ar
                                    ? '+$delta% عن الأسبوع اللي فات'
                                    : '+$delta% vs last wk')
                                : (ar
                                    ? '$delta% عن الأسبوع اللي فات'
                                    : '$delta% vs last wk'),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: delta >= 0
                                  ? DalinColors.lime
                                  : DalinColors.textSecondary,
                              fontFeatures: _tabular,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${weekly.avgSteps}',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: DalinColors.lime,
                                fontFeatures: _tabular,
                              ),
                            ),
                            Text(
                              ar ? 'متوسط خطوة/يوم' : 'Avg steps/day',
                              style: TextStyle(
                                fontSize: 11,
                                color: DalinColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${weekly.avgCompliance}%',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: DalinColors.textPrimary,
                                fontFeatures: _tabular,
                              ),
                            ),
                            Text(
                              ar ? 'متوسط الالتزام' : 'Avg adherence',
                              style: TextStyle(
                                fontSize: 11,
                                color: DalinColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${weekly.avgWaterCups.toStringAsFixed(1)}/8',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: DalinColors.textPrimary,
                                fontFeatures: _tabular,
                              ),
                            ),
                            Text(
                              ar ? 'متوسط الماء' : 'Avg water',
                              style: TextStyle(
                                fontSize: 11,
                                color: DalinColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 92,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: weekly.days.map((d) {
                        final frac =
                            maxSteps > 0 ? (d.steps / maxSteps).clamp(0.0, 1.0) : 0.0;
                        final barHeight = d.steps > 0 ? (10 + frac * 54) : 6.0;
                        final reached = d.steps >= goalSteps;
                        final label = ar
                            ? arShort[(d.weekday - 1).clamp(0, 6)]
                            : enShort[(d.weekday - 1).clamp(0, 6)];
                        return Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Container(
                                width: 22,
                                height: barHeight,
                                decoration: BoxDecoration(
                                  color: d.isToday
                                      ? DalinColors.lime
                                      : (reached
                                          ? DalinColors.lime.withValues(alpha: 0.55)
                                          : DalinColors.surfaceElevated),
                                  borderRadius: BorderRadius.circular(7),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                label,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: d.isToday
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: d.isToday
                                      ? DalinColors.textPrimary
                                      : DalinColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 12),

        // ---- 0c. Weekly Calories & Protein (Last 7 Days) ----
        Builder(
          builder: (context) {
            final t = AppTheme.tokens(context);
            final profile = state.calculatorProfile;
            final sex = profile.sex == 'female' ? Sex.female : Sex.male;
            final calcActivity = switch (journey.activity) {
              'light' => Activity.light,
              'high' => Activity.active,
              _ => Activity.moderate,
            };
            final calcGoal = switch (profile.goal) {
              'loseFast' => Goal.loseFast,
              'maintain' => Goal.maintain,
              'gain' => Goal.gain,
              _ => journey.currentWeight > journey.targetWeight
                  ? Goal.lose
                  : (journey.currentWeight < journey.targetWeight
                      ? Goal.gain
                      : Goal.maintain),
            };
            final targetKcal = dailyCalories(
              sex: sex,
              weightKg: journey.currentWeight,
              heightCm: profile.heightCm,
              age: profile.age,
              activity: calcActivity,
              goal: calcGoal,
            );
            final nutrition = computeWeeklyNutritionSummary(
              journey,
              targetCalories: targetKcal,
            );
            final maxKcal = nutrition.days.fold<int>(
              targetKcal,
              (prev, d) => d.calories > prev ? d.calories : prev,
            );
            const arShort = ['اتن', 'تلا', 'أرب', 'خمي', 'جمع', 'سبت', 'أحد'];
            const enShort = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

            return Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: t.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: t.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(DalinIcons.calories, size: 17, color: t.primary),
                          const SizedBox(width: 6),
                          Text(
                            ar
                                ? 'السعرات والبروتين (آخر 7 أيام)'
                                : 'Calories & protein (7 days)',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: t.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: t.emeraldSoft,
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          ar
                              ? 'الهدف $targetKcal س'
                              : 'Goal $targetKcal kcal',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: t.emerald,
                            fontFeatures: _tabular,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${nutrition.avgCalories}',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: t.primary,
                                fontFeatures: _tabular,
                              ),
                            ),
                            Text(
                              ar ? 'متوسط سعرة/يوم' : 'Avg kcal/day',
                              style: TextStyle(
                                fontSize: 11,
                                color: t.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${nutrition.avgProtein} ${ar ? 'جم' : 'g'}',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: t.emerald,
                                fontFeatures: _tabular,
                              ),
                            ),
                            Text(
                              ar ? 'متوسط البروتين' : 'Avg protein',
                              style: TextStyle(
                                fontSize: 11,
                                color: t.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${nutrition.daysOnTarget}/${nutrition.loggedDays > 0 ? nutrition.loggedDays : 7}',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: t.textPrimary,
                                fontFeatures: _tabular,
                              ),
                            ),
                            Text(
                              ar ? 'أيام ضمن الهدف' : 'Days on target',
                              style: TextStyle(
                                fontSize: 11,
                                color: t.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 92,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: nutrition.days.map((d) {
                        final frac = maxKcal > 0
                            ? (d.calories / maxKcal).clamp(0.0, 1.0)
                            : 0.0;
                        final barHeight =
                            d.calories > 0 ? (10 + frac * 54) : 6.0;
                        final barColor = d.calories == 0
                            ? t.surfaceElevated
                            : (d.onTarget ? t.emerald : t.primary);
                        final label = ar
                            ? arShort[(d.weekday - 1).clamp(0, 6)]
                            : enShort[(d.weekday - 1).clamp(0, 6)];
                        return Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Container(
                                width: 22,
                                height: barHeight,
                                decoration: BoxDecoration(
                                  color: d.isToday
                                      ? barColor
                                      : barColor.withValues(
                                          alpha: d.calories > 0 ? 0.65 : 1.0,
                                        ),
                                  borderRadius: BorderRadius.circular(7),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                label,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: d.isToday
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: d.isToday
                                      ? t.textPrimary
                                      : t.textMuted,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 16),

        // ---- 1. Add a weigh-in ----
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
                s.t('addWeight'),
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                  color: DalinColors.textPrimary,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () async {
                        final firstDate = DateTime(2026, 1, 1);
                        final lastDate = DateTime(2030, 12, 31);
                        final rawDate =
                            DateTime.tryParse(_date) ?? DateTime.now();
                        final initialDate = rawDate.isBefore(firstDate)
                            ? firstDate
                            : (rawDate.isAfter(lastDate) ? lastDate : rawDate);
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: initialDate,
                          firstDate: firstDate,
                          lastDate: lastDate,
                        );
                        if (picked != null && mounted) {
                          setState(() => _date = dateKey(picked));
                        }
                      },
                      child: InputDecorator(
                        decoration: InputDecoration(
                          labelText: s.t('date'),
                          suffixIcon: Icon(
                            LucideIcons.calendar,
                            size: 18,
                            color: DalinColors.textSecondary,
                          ),
                        ),
                        child: Text(
                          _date,
                          style: TextStyle(
                            fontSize: 14,
                            color: DalinColors.textPrimary,
                            fontFeatures: _tabular,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _weightController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      style: const TextStyle(
                        fontSize: 15,
                        fontFeatures: _tabular,
                      ),
                      decoration: InputDecoration(
                        labelText: s.t('weight'),
                        hintText: '82.5',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _waistController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      style: const TextStyle(
                        fontSize: 15,
                        fontFeatures: _tabular,
                      ),
                      decoration: InputDecoration(
                        labelText: s.t('waistOptional'),
                        hintText: '92',
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _energy,
                      isExpanded: true,
                      dropdownColor: DalinColors.surfaceElevated,
                      decoration: InputDecoration(
                        labelText: s.t('energy'),
                      ),
                      items: _energyCodes
                          .map(
                            (code) => DropdownMenuItem(
                              value: code,
                              child: Text(
                                s.energyLabel(code),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (v) =>
                          setState(() => _energy = v ?? 'excellent'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _noteController,
                decoration: InputDecoration(
                  labelText: s.t('noteOptional'),
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () async {
                    final weight =
                        double.tryParse(_weightController.text.trim());
                    if (weight == null ||
                        !weight.isFinite ||
                        weight < 40 ||
                        weight > 250) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(s.t('invalidNumber'))),
                      );
                      return;
                    }
                    final rawWaist =
                        double.tryParse(_waistController.text.trim());
                    final waist = (rawWaist != null && rawWaist.isFinite)
                        ? rawWaist
                        : null;
                    await state.addWeightEntry(
                      journey.id,
                      WeightEntry(
                        date: _date,
                        weight: weight,
                        waist: waist,
                        energy: _energy,
                        note: _noteController.text.trim(),
                      ),
                    );
                    if (!mounted) return;
                    _weightController.clear();
                    _waistController.clear();
                    _noteController.clear();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(s.t('saved'))),
                      );
                    }
                  },
                  child: Text(s.t('saveReading')),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // ---- 2. Weight chart ----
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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    s.t('weightChart'),
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                      color: DalinColors.textPrimary,
                    ),
                  ),
                  Text(
                    '${s.t('targetWeight')}: ${formatWeight(journey.targetWeight)} ${s.t('kg')}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: DalinColors.textSecondary,
                      fontFeatures: _tabular,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                s.t('chartHint'),
                style: TextStyle(
                  fontSize: 12,
                  color: DalinColors.textMuted,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 210,
                child: entries.isEmpty
                    ? Center(
                        child: Text(
                          s.t('noEntriesYet'),
                          style: TextStyle(
                            fontSize: 14,
                            color: DalinColors.textSecondary,
                          ),
                        ),
                      )
                    : Directionality(
                        textDirection: TextDirection.ltr,
                        child: LineChart(_chartData(entries, journey)),
                      ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // ---- 3. Weight History ----
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              s.t('weightHistory'),
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 18,
                color: DalinColors.textPrimary,
              ),
            ),
            if (entries.isNotEmpty)
              Text(
                ar ? '${entries.length} قياسات' : '${entries.length} entries',
                style: TextStyle(
                  fontSize: 13,
                  color: DalinColors.textSecondary,
                  fontFeatures: _tabular,
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        if (entries.isEmpty)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: DalinColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: DalinColors.border),
            ),
            child: Text(
              s.t('noEntriesYet'),
              style: TextStyle(
                fontSize: 14,
                color: DalinColors.textSecondary,
              ),
            ),
          ),
        ...entries.reversed.map((entry) {
          final index = entries.indexOf(entry);
          final previous = index > 0 ? entries[index - 1] : null;
          final diff = previous == null ? null : entry.weight - previous.weight;
          final isLoss = diff != null && diff < 0;

          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsetsDirectional.fromSTEB(14, 14, 8, 14),
            decoration: BoxDecoration(
              color: DalinColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: DalinColors.border),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  constraints: const BoxConstraints(minWidth: 64),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: DalinColors.surfaceElevated,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: DalinColors.border),
                  ),
                  child: Column(
                    children: [
                      Text(
                        formatWeight(entry.weight),
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: DalinColors.textPrimary,
                          fontFeatures: _tabular,
                        ),
                      ),
                      Text(
                        s.t('kg'),
                        style: TextStyle(
                          fontSize: 11,
                          color: DalinColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            entry.date,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: DalinColors.textPrimary,
                              fontFeatures: _tabular,
                            ),
                          ),
                          if (diff != null) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: isLoss
                                    ? DalinColors.limeSoft
                                    : DalinColors.surfaceElevated,
                                borderRadius: BorderRadius.circular(99),
                              ),
                              child: Text(
                                '${diff > 0 ? '+' : ''}${formatWeight(diff)} ${s.t('kg')}',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: isLoss
                                      ? DalinColors.lime
                                      : DalinColors.textSecondary,
                                  fontFeatures: _tabular,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${s.energyLabel(entry.energy)}'
                        '${entry.waist != null ? ' • ${s.t('waist')}: ${formatWeight(entry.waist!)} ${s.t('cm')}' : ''}',
                        style: TextStyle(
                          fontSize: 13,
                          color: DalinColors.textSecondary,
                          fontFeatures: _tabular,
                        ),
                      ),
                      if (entry.note.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          entry.note,
                          style: TextStyle(
                            fontSize: 13,
                            height: 1.45,
                            color: DalinColors.textMuted,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                IconButton(
                  tooltip: s.t('delete'),
                  style: IconButton.styleFrom(
                    minimumSize: const Size(48, 48),
                  ),
                  icon: Icon(
                    Icons.delete_outline,
                    color: DalinColors.textMuted,
                    size: 20,
                  ),
                  onPressed: () async {
                    final confirmed = await _confirmDeleteEntry(
                      context,
                      s.t('confirmDelete'),
                      '${entry.date} • ${formatWeight(entry.weight)} ${s.t('kg')}',
                      s.t('cancel'),
                      s.t('delete'),
                    );
                    if (confirmed == true) {
                      await state.deleteWeightEntry(journey.id, entry.date);
                    }
                  },
                ),
              ],
            ),
          );
        }),
        const SizedBox(height: 16),

        // ---- 12-Week Activity Grid ----
        Builder(
          builder: (context) {
            final today = DateTime.now();
            final gridScores = <int?>[
              for (var i = 83; i >= 0; i--)
                () {
                  final d = DateTime(today.year, today.month, today.day - i);
                  final l = journey.dailyLogs[dateKey(d)];
                  return l == null ? null : logScore(l);
                }(),
            ];
            return Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: DalinColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: DalinColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        LucideIcons.layoutGrid,
                        color: DalinColors.lime,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        ar ? 'نشاط آخر 12 أسبوع' : 'Last 12 weeks',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: DalinColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ActivityGrid(scores: gridScores),
                  const SizedBox(height: 10),
                  Text(
                    ar
                        ? 'كل مربع يوم، وكل ما اللون أفتح يعني التزام أعلى.'
                        : 'Each square is a day; brighter fill means higher adherence.',
                    style: TextStyle(
                      fontSize: 12,
                      color: DalinColors.textMuted,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 16),

        // ---- Shareable Progress Card ----
        Builder(
          builder: (context) {
            final progress = journeyProgress(
              startWeight: journey.startWeight,
              currentWeight: journey.currentWeight,
              targetWeight: journey.targetWeight,
            );
            final streakDays = currentStreakDays(journey);
            return Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: DalinColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: DalinColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        LucideIcons.footprints,
                        color: DalinColors.lime,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          ar ? 'ملخص تقدمك للمشاركة' : 'Shareable summary',
                          style: TextStyle(
                            color: DalinColors.textPrimary,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: ar ? 'نسخ الملخص' : 'Copy summary',
                        style: IconButton.styleFrom(
                          backgroundColor: DalinColors.surfaceElevated,
                          minimumSize: const Size(48, 48),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: BorderSide(color: DalinColors.border),
                          ),
                        ),
                        onPressed: () async {
                          await Clipboard.setData(
                            ClipboardData(
                              text: ar
                                  ? 'رحلتي مع Dalin: من ${formatWeight(journey.startWeight)} إلى ${formatWeight(journey.currentWeight)} كجم، نزلت ${formatWeight(progress.lost)} كجم، وباقي للهدف ${formatWeight(progress.remaining)} كجم، وسلسلة التزامي $streakDays يوم.'
                                  : 'My Dalin journey: ${formatWeight(journey.startWeight)} to ${formatWeight(journey.currentWeight)} kg, lost ${formatWeight(progress.lost)} kg, ${formatWeight(progress.remaining)} kg to go, $streakDays-day streak.',
                            ),
                          );
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  ar
                                      ? 'تم نسخ ملخص تقدمك'
                                      : 'Progress summary copied',
                                ),
                              ),
                            );
                          }
                        },
                        icon: Icon(
                          LucideIcons.copy,
                          color: DalinColors.lime,
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    ar
                        ? 'نزلت ${formatWeight(progress.lost)} كجم • باقي ${formatWeight(progress.remaining)} كجم • سلسلة $streakDays يوم'
                        : 'Lost ${formatWeight(progress.lost)} kg • ${formatWeight(progress.remaining)} kg to go • $streakDays-day streak',
                    style: TextStyle(
                      color: DalinColors.textSecondary,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      height: 1.6,
                      fontFeatures: _tabular,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  LineChartData _chartData(List<WeightEntry> entries, Journey journey) {
    final spots = <FlSpot>[];
    for (var i = 0; i < entries.length; i++) {
      spots.add(FlSpot(i.toDouble(), entries[i].weight));
    }
    final weights = entries.map((e) => e.weight).toList()
      ..add(journey.targetWeight)
      ..add(journey.startWeight);
    final minY = (weights.reduce((a, b) => a < b ? a : b) - 2).floorToDouble();
    final maxY = (weights.reduce((a, b) => a > b ? a : b) + 2).ceilToDouble();
    final xInterval =
        entries.length <= 5 ? 1.0 : (entries.length / 4).ceilToDouble();

    return LineChartData(
      minY: minY,
      maxY: maxY,
      gridData: FlGridData(
        show: true,
        drawVerticalLine: false,
        getDrawingHorizontalLine: (_) => FlLine(
          color: DalinColors.border,
          strokeWidth: 1,
        ),
      ),
      borderData: FlBorderData(show: false),
      titlesData: FlTitlesData(
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 28,
            interval: xInterval,
            getTitlesWidget: (value, _) {
              final i = value.toInt();
              if (i < 0 || i >= entries.length || value != i.toDouble()) {
                return const SizedBox.shrink();
              }
              final parts = entries[i].date.split('-');
              final label = parts.length >= 3
                  ? '${parts[1]}-${parts[2]}'
                  : entries[i].date;
              return Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    color: DalinColors.textMuted,
                    fontFeatures: _tabular,
                  ),
                ),
              );
            },
          ),
        ),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 40,
            getTitlesWidget: (value, _) => Text(
              value.toStringAsFixed(0),
              style: TextStyle(
                fontSize: 11,
                color: DalinColors.textMuted,
                fontFeatures: _tabular,
              ),
            ),
          ),
        ),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles:
            const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      ),
      lineBarsData: [
        LineChartBarData(
          spots: spots,
          isCurved: true,
          color: DalinColors.lime,
          barWidth: 2.5,
          dotData: FlDotData(
            show: true,
            getDotPainter: (_, __, ___, ____) => FlDotCirclePainter(
              radius: 3.5,
              color: DalinColors.lime,
              strokeWidth: 2,
              strokeColor: DalinColors.surface,
            ),
          ),
          belowBarData: BarAreaData(
            show: true,
            color: DalinColors.limeSoft,
          ),
        ),
      ],
      extraLinesData: ExtraLinesData(
        horizontalLines: [
          HorizontalLine(
            y: journey.targetWeight,
            color: DalinColors.textSecondary,
            strokeWidth: 1.2,
            dashArray: [6, 4],
            label: HorizontalLineLabel(
              show: true,
              alignment: Alignment.topRight,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: DalinColors.textSecondary,
                fontFeatures: _tabular,
              ),
              labelResolver: (_) => journey.targetWeight.toStringAsFixed(0),
            ),
          ),
        ],
      ),
    );
  }
}
