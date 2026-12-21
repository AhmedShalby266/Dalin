// DALIN-V12: calmer, less crowded DailyScreen — full Meals/Portions moved to Meals tab, added Sleep quick card, fixed weight delta badge, unified Egyptian Arabic tone.
// DALIN-HOME-V11: shows signed-in Google avatar in header and links tap to Account/Settings tab (2026-12-19).
import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../data/seed_data.dart';
import '../logic.dart';
import '../logic/calculator_logic.dart';
import '../main.dart';
import '../models.dart';
import '../services/auth_service.dart';
import '../state/app_state.dart';
import '../widgets/glass_painters.dart';
import '../widgets/widgets.dart';
import 'calculator_screen.dart';
import 'sleep_screen.dart';

class DailyScreen extends StatefulWidget {
  const DailyScreen({
    super.key,
    this.onOpenSettings,
    this.onOpenProgress,
    this.onOpenMeals,
    this.onOpenReminders,
  });

  final VoidCallback? onOpenSettings;
  final VoidCallback? onOpenProgress;
  final VoidCallback? onOpenMeals;
  final VoidCallback? onOpenReminders;

  @override
  State<DailyScreen> createState() => _DailyScreenState();
}

class _DailyScreenState extends State<DailyScreen> {
  static const _tabular = [FontFeature.tabularFigures()];

  String _selectedDate = dateKey(DateTime.now());

  Future<void> _pickDate(BuildContext context) async {
    final firstDate = DateTime(2026, 1, 1);
    final lastDate = DateTime(2030, 12, 31);
    final rawDate = DateTime.tryParse(_selectedDate) ?? DateTime.now();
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
      setState(() => _selectedDate = dateKey(picked));
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final s = state.strings;
    final journey = state.currentJourney;
    final log = state.dailyLog(journey.id, _selectedDate);
    final progress = journeyProgress(
      startWeight: journey.startWeight,
      currentWeight: journey.currentWeight,
      targetWeight: journey.targetWeight,
    );
    final macros = calculateMacros(journey.currentWeight, journey.activity);
    final score = compliancePercent(
      mealsDone: log.mealsDone,
      habitsDone: log.habitsDone,
      waterCups: log.water,
    );

    int? scoreFor(DateTime d) {
      final l = journey.dailyLogs[dateKey(d)];
      if (l == null) return null;
      return logScore(l);
    }

    final today = DateTime.now();
    final todayKey = dateKey(today);
    final isToday = _selectedDate == todayKey;
    final streakDays = currentStreakDays(journey, now: today);

    final gridScores = <int?>[
      for (var i = 83; i >= 0; i--)
        scoreFor(DateTime(today.year, today.month, today.day - i)),
    ];

    final ar = state.language == 'ar';
    final doneToday = log.mealsDone + log.habitsDone;
    final mealProgress =
        mealTemplates.isEmpty ? 0.0 : log.mealsDone / mealTemplates.length;

    Future<void> updateLog(void Function(DailyLog log) fn) async {
      await state.updateDailyLog(journey.id, _selectedDate, fn);
    }

    final selectedDay = DateTime.tryParse(_selectedDate) ?? today;
    const arWeekdays = [
      'الاتنين',
      'التلات',
      'الأربع',
      'الخميس',
      'الجمعة',
      'السبت',
      'الأحد',
    ];
    const arShortDays = [
      'اتن',
      'تلا',
      'أرب',
      'خمي',
      'جمع',
      'سبت',
      'أحد',
    ];
    const arMonths = [
      'يناير',
      'فبراير',
      'مارس',
      'أبريل',
      'مايو',
      'يونيو',
      'يوليو',
      'أغسطس',
      'سبتمبر',
      'أكتوبر',
      'نوفمبر',
      'ديسمبر',
    ];
    const enShortDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const enShortMonths = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    final dateLabel = ar
        ? '${arWeekdays[selectedDay.weekday - 1]}، ${selectedDay.day} ${arMonths[selectedDay.month - 1]}'
        : '${enShortDays[selectedDay.weekday - 1]}, ${enShortMonths[selectedDay.month - 1]} ${selectedDay.day}';

    MealTemplate? nextMeal;
    for (final m in mealTemplates) {
      if (!(log.completedMeals[m.id] ?? false)) {
        nextMeal = m;
        break;
      }
    }

    final greeting = today.hour < 12
        ? (ar ? 'صباح الخير' : 'Good morning')
        : (ar ? 'مساء الخير' : 'Good evening');
    final greetingLine =
        ar ? '$greeting، ${journey.name}' : '$greeting, ${journey.name}';

    // Weight entries for chart
    final entries = List.of(journey.weightEntries)
      ..sort((a, b) => a.date.compareTo(b.date));
    final weights = entries.map((e) => e.weight).toList();
    final chartDelta =
        weights.length >= 2 ? weights.last - weights[weights.length - 2] : 0.0;
    final minWeight =
        weights.isEmpty ? 0.0 : weights.reduce((a, b) => a < b ? a : b);
    final maxWeight =
        weights.isEmpty ? 0.0 : weights.reduce((a, b) => a > b ? a : b);
    final labelEntries = entries.length <= 5
        ? entries
        : [
            entries.first,
            entries[entries.length ~/ 3],
            entries[(entries.length * 2) ~/ 3],
            entries.last,
          ];

    final weightDeltaLabel = formatWeightDeltaSinceStart(
      startWeight: journey.startWeight,
      currentWeight: journey.currentWeight,
      ar: ar,
    );
    final lostOrSame = journey.currentWeight <= journey.startWeight;

    // Latest sleep entry for optional Sleep quick card
    final sortedSleep = List<SleepEntry>.from(journey.sleepEntries)
      ..sort((a, b) => a.date.compareTo(b.date));
    final latestSleep = sortedSleep.isNotEmpty ? sortedSleep.last : null;
    final chevron = ar ? LucideIcons.chevronLeft : LucideIcons.chevronRight;

    Widget kpiCard({
      required IconData icon,
      required String label,
      required String value,
      required String sub,
      required double fraction,
    }) {
      return Expanded(
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: DalinColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: DalinColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, color: DalinColors.lime, size: 17),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: DalinColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: DalinColors.textPrimary,
                  fontFeatures: _tabular,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                sub,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  color: DalinColors.textMuted,
                ),
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  value: fraction.clamp(0.0, 1.0),
                  minHeight: 5,
                  backgroundColor: DalinColors.surfaceElevated,
                  valueColor: const AlwaysStoppedAnimation(DalinColors.lime),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 24),
      children: [
        // ---- 1. Header: avatar + greeting/date | lang + calculator ----
        Row(
          children: [
            ListenableBuilder(
              listenable: AuthService.instance,
              builder: (context, _) {
                final photoUrl = AuthService.instance.user?.photoURL;
                final fallbackInitial = journey.name.trim().isEmpty
                    ? 'D'
                    : journey.name.trim().characters.first;
                return InkWell(
                  onTap: widget.onOpenSettings,
                  customBorder: const CircleBorder(),
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: DalinColors.surfaceElevated,
                      shape: BoxShape.circle,
                      border: Border.all(color: DalinColors.border),
                    ),
                    clipBehavior: Clip.antiAlias,
                    alignment: Alignment.center,
                    child: photoUrl != null && photoUrl.isNotEmpty
                        ? Image.network(
                            photoUrl,
                            width: 44,
                            height: 44,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Text(
                              fallbackInitial,
                              style: const TextStyle(
                                color: DalinColors.lime,
                                fontWeight: FontWeight.w800,
                                fontSize: 18,
                              ),
                            ),
                          )
                        : Text(
                            fallbackInitial,
                            style: const TextStyle(
                              color: DalinColors.lime,
                              fontWeight: FontWeight.w800,
                              fontSize: 18,
                            ),
                          ),
                  ),
                );
              },
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    greetingLine,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      height: 1.25,
                      color: DalinColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  InkWell(
                    onTap: () => _pickDate(context),
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            LucideIcons.calendar,
                            size: 13,
                            color: DalinColors.textSecondary,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              dateLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                color: DalinColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: () => state.toggleLanguage(),
              style: TextButton.styleFrom(
                minimumSize: const Size(48, 48),
                foregroundColor: DalinColors.textSecondary,
              ),
              child: Text(
                ar ? 'EN' : 'عربي',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Semantics(
              button: true,
              label: ar
                  ? 'حاسبة السعرات والدهون'
                  : 'Calories & body-fat calculator',
              child: IconButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const CalculatorScreen()),
                ),
                tooltip: ar
                    ? 'حاسبة السعرات والدهون'
                    : 'Calories & body-fat calculator',
                style: IconButton.styleFrom(
                  backgroundColor: DalinColors.surface,
                  minimumSize: const Size(48, 48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: const BorderSide(color: DalinColors.border),
                  ),
                ),
                icon: const Icon(
                  LucideIcons.calculator,
                  color: DalinColors.textPrimary,
                  size: 21,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // ---- 2. Week Strip ----
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: DalinColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: DalinColors.border),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  for (var i = 6; i >= 0; i--)
                    Builder(
                      builder: (context) {
                        final d =
                            DateTime(today.year, today.month, today.day - i);
                        final key = dateKey(d);
                        final selected = key == _selectedDate;
                        final sc = scoreFor(d);
                        final hasProgress = sc != null && sc >= 50;

                        return Expanded(
                          child: InkWell(
                            onTap: () => setState(() => _selectedDate = key),
                            borderRadius: BorderRadius.circular(12),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              constraints: const BoxConstraints(minHeight: 54),
                              margin: const EdgeInsets.symmetric(horizontal: 2),
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              decoration: BoxDecoration(
                                color: selected
                                    ? DalinColors.lime
                                    : (hasProgress
                                        ? DalinColors.limeSoft
                                        : Colors.transparent),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    ar
                                        ? arShortDays[d.weekday - 1]
                                        : enShortDays[d.weekday - 1],
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: selected
                                          ? DalinColors.onLime
                                          : DalinColors.textMuted,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${d.day}',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: selected
                                          ? DalinColors.onLime
                                          : DalinColors.textPrimary,
                                      fontFeatures: _tabular,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                ],
              ),
              if (!isToday) ...[
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Padding(
                      padding: const EdgeInsetsDirectional.only(start: 8),
                      child: Text(
                        ar ? 'سجل $dateLabel' : 'Viewing $dateLabel',
                        style: const TextStyle(
                          fontSize: 12,
                          color: DalinColors.textSecondary,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () =>
                          setState(() => _selectedDate = todayKey),
                      style: TextButton.styleFrom(
                        foregroundColor: DalinColors.lime,
                        minimumSize: const Size(48, 40),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                      ),
                      child: Text(
                        ar ? 'ارجع للنهارده' : 'Back to today',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),

        // ---- 3. Weight Hero ----
        Container(
          padding: const EdgeInsets.all(20),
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
                    ar ? 'وزنك الحالي' : 'Current weight',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: DalinColors.textSecondary,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: lostOrSame
                          ? DalinColors.limeSoft
                          : DalinColors.surfaceElevated,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      weightDeltaLabel,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: lostOrSame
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
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    formatWeight(journey.currentWeight),
                    style: const TextStyle(
                      fontSize: 44,
                      height: 1.0,
                      fontWeight: FontWeight.w800,
                      color: DalinColors.textPrimary,
                      fontFeatures: _tabular,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    ar ? 'كجم' : 'kg',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: DalinColors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  value: (progress.percent / 100).clamp(0.0, 1.0),
                  minHeight: 8,
                  backgroundColor: DalinColors.surfaceElevated,
                  valueColor: const AlwaysStoppedAnimation(DalinColors.lime),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    ar
                        ? 'الهدف: ${formatWeight(journey.targetWeight)} كجم'
                        : 'Target: ${formatWeight(journey.targetWeight)} kg',
                    style: const TextStyle(
                      fontSize: 13,
                      color: DalinColors.textSecondary,
                      fontFeatures: _tabular,
                    ),
                  ),
                  TextButton(
                    onPressed: widget.onOpenProgress,
                    style: TextButton.styleFrom(
                      foregroundColor: DalinColors.textPrimary,
                      minimumSize: const Size(48, 44),
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                    ),
                    child: Text(
                      ar
                          ? 'باقي ${formatWeight(progress.remaining)} كجم'
                          : '${formatWeight(progress.remaining)} kg to go',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        fontFeatures: _tabular,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // ---- 4. KPI Cards + Water Strip ----
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            kpiCard(
              icon: LucideIcons.flame,
              label: ar ? 'الالتزام اليومي' : 'Daily adherence',
              value: '$score%',
              sub: ar
                  ? 'خلّصت $doneToday من 7 مهام'
                  : '$doneToday of 7 tasks done',
              fraction: score / 100,
            ),
            const SizedBox(width: 12),
            kpiCard(
              icon: LucideIcons.dumbbell,
              label: s.t('protein'),
              value: '${macros.proteinLabel} ${ar ? 'جم' : 'g'}',
              sub: ar ? 'احتياجك اليومي' : 'Daily target',
              fraction: mealProgress,
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 10, 12),
          decoration: BoxDecoration(
            color: DalinColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: DalinColors.border),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          ar ? 'الماء' : s.t('water'),
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: DalinColors.textSecondary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          ar
                              ? '${log.water} / 8 أكواب'
                              : '${log.water} / 8 cups',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: DalinColors.textPrimary,
                            fontFeatures: _tabular,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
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
                  ],
                ),
              ),
              const SizedBox(width: 10),
              IconButton(
                onPressed: log.water <= 0
                    ? null
                    : () =>
                        updateLog((l) => l.water = (l.water - 1).clamp(0, 8)),
                tooltip: ar ? 'إنقاص كوب ماء' : 'Remove a cup',
                style: IconButton.styleFrom(
                  backgroundColor: DalinColors.surfaceElevated,
                  minimumSize: const Size(44, 48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: const BorderSide(color: DalinColors.border),
                  ),
                ),
                icon: Icon(
                  LucideIcons.minus,
                  color: log.water <= 0
                      ? DalinColors.textMuted
                      : DalinColors.textSecondary,
                  size: 18,
                ),
              ),
              const SizedBox(width: 6),
              IconButton(
                onPressed: log.water >= 8
                    ? null
                    : () =>
                        updateLog((l) => l.water = (l.water + 1).clamp(0, 8)),
                tooltip: ar ? 'إضافة كوب ماء' : 'Add a cup of water',
                style: IconButton.styleFrom(
                  backgroundColor: DalinColors.surfaceElevated,
                  minimumSize: const Size(48, 48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: const BorderSide(color: DalinColors.border),
                  ),
                ),
                icon: Icon(
                  LucideIcons.plus,
                  color: log.water >= 8
                      ? DalinColors.textMuted
                      : DalinColors.lime,
                  size: 20,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        Builder(
          builder: (context) {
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

            double? latestWaist;
            for (final e in entries.reversed) {
              if (e.waist != null && e.waist! > 0) {
                latestWaist = e.waist;
                break;
              }
            }
            final waistCm = latestWaist ?? profile.waistCm;
            double? estBodyFat;
            try {
              estBodyFat = bodyFatPercent(
                sex: sex,
                heightCm: profile.heightCm,
                waistCm: waistCm,
                neckCm: profile.neckCm,
                hipCm: sex == Sex.female ? profile.hipCm : null,
              );
            } catch (_) {}

            final durationRes = journeyDuration(
              sex: sex,
              currentWeightKg: journey.currentWeight,
              targetWeightKg: journey.targetWeight,
              heightCm: profile.heightCm,
              age: profile.age,
              activity: calcActivity,
              goal: calcGoal,
            );
            final durationLabel =
                durationRes.status == JourneyStatus.alreadyAtTarget
                    ? (ar ? 'وصلت للهدف' : 'At goal')
                    : (durationRes.weeks != null
                        ? (ar
                            ? '${durationRes.weeks} أسبوع'
                            : '${durationRes.weeks} wks')
                        : '—');

            final stepsMetrics = calculateStepsMetrics(
              steps: log.steps,
              weightKg: journey.currentWeight,
              heightCm: profile.heightCm,
              sex: sex,
              dailyGoal: profile.dailyStepsGoal,
            );

            Widget metricCell({
              required IconData icon,
              required String label,
              required String value,
              required String sub,
              bool highlight = false,
            }) {
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 12,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(icon, color: DalinColors.lime, size: 15),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                color: DalinColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        value,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: highlight
                              ? DalinColors.lime
                              : DalinColors.textPrimary,
                          fontFeatures: _tabular,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        sub,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          color: DalinColors.textMuted,
                          fontFeatures: _tabular,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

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
                    children: [
                      const Icon(
                        LucideIcons.calculator,
                        color: DalinColors.lime,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          ar
                              ? 'حاسبة السعرات والدهون والخطوات'
                              : 'Calories, Fat, Duration & Steps',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: DalinColors.textPrimary,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const CalculatorScreen(),
                          ),
                        ),
                        child: Text(ar ? 'تعديل' : 'Edit'),
                      ),
                    ],
                  ),
                  const Divider(height: 1, color: DalinColors.border),
                  IntrinsicHeight(
                    child: Row(
                      children: [
                        metricCell(
                          icon: LucideIcons.flame,
                          label: ar ? 'السعرات اليومية' : 'Daily calories',
                          value: '$targetKcal ${ar ? 'سعرة' : 'kcal'}',
                          sub: ar ? 'حسب بياناتك' : 'Your target',
                        ),
                        const VerticalDivider(
                          width: 1,
                          color: DalinColors.border,
                        ),
                        metricCell(
                          icon: LucideIcons.target,
                          label: ar ? 'نسبة الدهون' : 'Body fat',
                          value: estBodyFat != null
                              ? '${estBodyFat.toStringAsFixed(1)}%'
                              : '—',
                          sub: ar
                              ? 'الخصر ${formatWeight(waistCm)} سم'
                              : 'Waist ${formatWeight(waistCm)} cm',
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1, color: DalinColors.border),
                  IntrinsicHeight(
                    child: Row(
                      children: [
                        metricCell(
                          icon: LucideIcons.calendarCheck,
                          label: ar ? 'مدة النزول' : 'Time to goal',
                          value: durationLabel,
                          sub: ar
                              ? 'للهدف ${formatWeight(journey.targetWeight)} كجم'
                              : 'Goal ${formatWeight(journey.targetWeight)} kg',
                        ),
                        const VerticalDivider(
                          width: 1,
                          color: DalinColors.border,
                        ),
                        metricCell(
                          icon: LucideIcons.footprints,
                          label: ar ? 'الخطوات' : 'Steps',
                          value: '${log.steps}',
                          sub: ar
                              ? '${stepsMetrics.caloriesBurned} سعرة · ${stepsMetrics.distanceKm.toStringAsFixed(1)} كم'
                              : '${stepsMetrics.caloriesBurned} kcal · ${stepsMetrics.distanceKm.toStringAsFixed(1)} km',
                          highlight: true,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: log.steps <= 0
                              ? null
                              : () => updateLog(
                                    (l) => l.steps =
                                        (l.steps - 500).clamp(0, 100000),
                                  ),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 42),
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                          ),
                          child: const Text('−500'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => updateLog(
                            (l) => l.steps = (l.steps + 500).clamp(0, 100000),
                          ),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 42),
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                          ),
                          child: const Text('+500'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: FilledButton(
                          onPressed: () => updateLog(
                            (l) => l.steps = (l.steps + 1000).clamp(0, 100000),
                          ),
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(0, 42),
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                          ),
                          child: const Text('+1000'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 12),

        // ---- 5. Compact Meals Card (full meals + recipes + shopping in Meals tab) ----
        Container(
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
                children: [
                  const Icon(
                    LucideIcons.utensils,
                    color: DalinColors.lime,
                    size: 19,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          ar ? 'وجبات النهارده' : 'Today’s meals',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: DalinColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          ar
                              ? '${log.mealsDone} من ${mealTemplates.length} وجبات مكتملة'
                              : '${log.mealsDone} of ${mealTemplates.length} meals completed',
                          style: const TextStyle(
                            fontSize: 12,
                            color: DalinColors.textSecondary,
                            fontFeatures: _tabular,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: widget.onOpenMeals,
                    child: Text(ar ? 'افتح الوجبات' : 'Open meals'),
                  ),
                ],
              ),
              if (nextMeal != null) ...[
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () async {
                    final meal = nextMeal!;
                    await updateLog((l) => l.completedMeals[meal.id] = true);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            ar
                                ? 'سجّلت ${meal.titleText('ar')} كمكتملة'
                                : 'Logged ${meal.titleText('en')} as done',
                          ),
                          action: SnackBarAction(
                            label: ar ? 'تراجع' : 'Undo',
                            onPressed: () => updateLog(
                              (l) => l.completedMeals[meal.id] = false,
                            ),
                          ),
                        ),
                      );
                    }
                  },
                  icon: const Icon(
                    LucideIcons.check,
                    color: DalinColors.lime,
                    size: 18,
                  ),
                  label: Text(
                    ar
                        ? 'سجّل ${nextMeal.titleText('ar')}'
                        : 'Log ${nextMeal.titleText('en')}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ],
          ),
        ),

        // ---- 6. Optional Sleep Card ----
        if (state.healthModules.sleepEnabled) ...[
          const SizedBox(height: 12),
          InkWell(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SleepScreen()),
            ),
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: DalinColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: DalinColors.border),
              ),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: DalinColors.limeSoft,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      LucideIcons.moon,
                      color: DalinColors.lime,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          ar ? 'النوم' : 'Sleep',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: DalinColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          latestSleep == null
                              ? (ar
                                  ? 'سجّل ساعات نوم امبارح وتابع آخر 7 ليالي'
                                  : 'Log last night’s sleep & track 7-day trend')
                              : (ar
                                  ? 'آخر ليلة: ${formatDurationHm(latestSleep.durationMinutes)} ساعة'
                                  : 'Last night: ${formatDurationHm(latestSleep.durationMinutes)} hrs'),
                          style: const TextStyle(
                            fontSize: 12,
                            color: DalinColors.textSecondary,
                            fontFeatures: _tabular,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(chevron, size: 18, color: DalinColors.textMuted),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 20),

        // ---- 7. Daily Habits ----
        Text(
          ar ? 'عادات النهارده' : s.t('dailyHabits'),
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 18,
            color: DalinColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        HabitTile(
          title: s.t('noSeedOils'),
          icon: LucideIcons.leaf,
          subtitle: s.t('noSeedOilsHint'),
          value: log.habits['noSeedOils'] ?? false,
          onChanged: (v) =>
              updateLog((l) => l.habits['noSeedOils'] = v ?? false),
        ),
        HabitTile(
          title: s.t('noAddedSugar'),
          icon: LucideIcons.ban,
          subtitle: s.t('noAddedSugarHint'),
          value: log.habits['noAddedSugar'] ?? false,
          onChanged: (v) =>
              updateLog((l) => l.habits['noAddedSugar'] = v ?? false),
        ),
        HabitTile(
          title: s.t('workout'),
          icon: LucideIcons.footprints,
          subtitle: s.t('workoutHint'),
          value: log.habits['workout'] ?? false,
          onChanged: (v) => updateLog((l) => l.habits['workout'] = v ?? false),
        ),
        const SizedBox(height: 16),

        // ---- 8. Weight Progress Chart ----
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
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          ar ? 'تقدم الوزن' : 'Weight progress',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: DalinColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          ar
                              ? 'آخر ${weights.length} قياسات'
                              : 'Last ${weights.length} weigh-ins',
                          style: const TextStyle(
                            fontSize: 12,
                            color: DalinColors.textSecondary,
                            fontFeatures: _tabular,
                          ),
                        ),
                      ],
                    ),
                  ),
                  OutlinedButton(
                    onPressed: widget.onOpenProgress,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(48, 42),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                    ),
                    child: Text(
                      ar ? 'سجّل وزنك' : 'Log weight',
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (weights.length >= 2) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: chartDelta < 0
                            ? DalinColors.limeSoft
                            : DalinColors.surfaceElevated,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        chartDelta == 0
                            ? (ar ? 'ثابت عن آخر قياس' : 'Unchanged')
                            : '${chartDelta < 0 ? '▼' : '▲'} ${formatWeight(chartDelta.abs())} ${ar ? 'كجم' : 'kg'}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: chartDelta < 0
                              ? DalinColors.lime
                              : DalinColors.textSecondary,
                          fontFeatures: _tabular,
                        ),
                      ),
                    ),
                    Text(
                      ar
                          ? '${formatWeight(maxWeight)} ← ${formatWeight(minWeight)} كجم'
                          : '${formatWeight(maxWeight)} → ${formatWeight(minWeight)} kg',
                      style: const TextStyle(
                        fontSize: 12,
                        color: DalinColors.textMuted,
                        fontFeatures: _tabular,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Column(
                    children: [
                      GlassWeightChart(weights: weights, height: 148),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          for (final e in labelEntries)
                            Text(
                              e.date.length >= 5 ? e.date.substring(5) : e.date,
                              style: const TextStyle(
                                fontSize: 12,
                                color: DalinColors.textMuted,
                                fontFeatures: _tabular,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ] else
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    ar
                        ? 'هيظهر منحنى وزنك هنا بعد ما تسجّل قياسين من تبويب التقدم.'
                        : 'Log at least two weigh-ins to see your weight trend.',
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.5,
                      color: DalinColors.textSecondary,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // ---- 9. Activity Grid (12 weeks) ----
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
                children: [
                  const Icon(
                    LucideIcons.layoutGrid,
                    color: DalinColors.lime,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    ar ? 'نشاط آخر 12 أسبوع' : 'Last 12 weeks',
                    style: const TextStyle(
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
                style: const TextStyle(
                  fontSize: 12,
                  color: DalinColors.textMuted,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // ---- 10. Shareable Progress Card ----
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
                children: [
                  const Icon(
                    LucideIcons.footprints,
                    color: DalinColors.lime,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      ar ? 'ملخص تقدمك للمشاركة' : 'Shareable progress summary',
                      style: const TextStyle(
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
                        side: const BorderSide(color: DalinColors.border),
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
                                  ? 'تم نسخ ملخص تقدمك للمشاركة'
                                  : 'Progress summary copied',
                            ),
                          ),
                        );
                      }
                    },
                    icon: const Icon(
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
                style: const TextStyle(
                  color: DalinColors.textSecondary,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  height: 1.6,
                  fontFeatures: _tabular,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
