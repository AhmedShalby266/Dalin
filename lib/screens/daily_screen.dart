import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../data/seed_data.dart';
import '../features/food_db/presentation/food_search_screen.dart';
import '../logic.dart';
import '../logic/calculator_logic.dart';
import '../main.dart';
import '../models.dart';
import '../services/auth_service.dart';
import '../services/health_connect_service.dart';
import '../state/app_state.dart';
import '../streak/theme_prefs.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_calorie_ring.dart';
import '../widgets/dalin_ui.dart';
import '../widgets/widgets.dart';
import 'calculator_screen.dart';
import 'fasting_screen.dart';
import 'health_connect_screen.dart';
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
  bool _syncingHealth = false;
  bool _didAutoSync = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_didAutoSync) {
      _didAutoSync = true;
      final state = AppStateScope.of(context);
      if (state.healthConnectAutoSync &&
          HealthConnectService.instance.isSupportedPlatform) {
        // Silent background refresh of today's steps, km, sleep, and weight.
        state.syncHealthConnectForDate(
          state.currentJourney.id,
          _selectedDate,
          requestPermissionIfNeeded: false,
        );
        state.syncSleepAndWeightFromHealthConnect(
          state.currentJourney.id,
          requestPermissionIfNeeded: false,
        );
      }
    }
  }

  Future<void> _showQuickWeightSheet(BuildContext context) async {
    final state = AppStateScope.of(context);
    final ar = state.language == 'ar';
    final journey = state.currentJourney;
    final ctrl = TextEditingController(
      text: formatWeight(journey.currentWeight),
    );
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: DalinColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) => Padding(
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
                const DalinSheetHandle(),
                const SizedBox(height: 16),
                Text(
                  ar ? 'سجّل وزنك النهارده' : 'Log today’s weight',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: DalinColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  ar
                      ? 'الوزن بيتحدّث فوراً في رحلتك وحاسبة السعرات'
                      : 'Updates your journey and daily calorie target immediately',
                  style: const TextStyle(
                    fontSize: 13,
                    color: DalinColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: ctrl,
                  autofocus: true,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    fontFeatures: _tabular,
                  ),
                  decoration: InputDecoration(
                    labelText: ar ? 'الوزن (كجم)' : 'Weight (kg)',
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () async {
                    final parsed = double.tryParse(
                      ctrl.text.trim().replaceAll(',', '.'),
                    );
                    if (parsed == null || parsed < 30 || parsed > 300) return;
                    final rounded = double.parse(parsed.toStringAsFixed(1));
                    await state.addWeightEntry(
                      journey.id,
                      WeightEntry(
                        date: _selectedDate,
                        weight: rounded,
                        energy: 'excellent',
                      ),
                    );
                    if (sheetCtx.mounted) Navigator.pop(sheetCtx);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            ar
                                ? 'تم حفظ وزنك: ${formatWeight(rounded)} كجم'
                                : 'Weight saved: ${formatWeight(rounded)} kg',
                          ),
                        ),
                      );
                    }
                  },
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                  child: Text(ar ? 'حفظ الوزن' : 'Save weight'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    ctrl.dispose();
  }

  Future<void> _syncStepsFromHealthConnect(BuildContext context) async {
    if (_syncingHealth) return;
    final state = AppStateScope.of(context);
    final ar = state.language == 'ar';
    setState(() => _syncingHealth = true);
    final result = await state.syncHealthConnectForDate(
      state.currentJourney.id,
      _selectedDate,
      requestPermissionIfNeeded: true,
    );
    if (!mounted) return;
    setState(() => _syncingHealth = false);

    if (result.synced) {
      final src = HealthConnectService.friendlySourceLabel(
        result.source,
        ar: ar,
      );
      final distText = result.distanceKm != null
          ? ' · ${result.distanceKm!.toStringAsFixed(2)} ${ar ? 'كم' : 'km'}'
          : '';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            ar
                ? 'تم سحب خطواتك من $src: ${result.steps} خطوة$distText'
                : 'Synced from $src: ${result.steps} steps$distText',
          ),
        ),
      );
      return;
    }

    // Open Health Connect setup screen so the user can install or grant permissions clearly.
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const HealthConnectScreen()),
    );
  }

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

  Future<void> _showWalkMinutesSheet(
    BuildContext context, {
    required bool ar,
    required Future<void> Function(int addedSteps) onAddSteps,
  }) async {
    final customCtrl = TextEditingController();
    const presets = [15, 30, 45, 60];

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: DalinColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) => Padding(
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
                const DalinSheetHandle(),
                const SizedBox(height: 18),
                Text(
                  ar ? 'أضف مشي بالدقائق' : 'Log walking by minutes',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: DalinColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  ar
                      ? 'كل دقيقة مشي نشيط ≈ 100 خطوة تقريباً'
                      : '1 minute of brisk walking ≈ 100 steps',
                  style: const TextStyle(
                    fontSize: 13,
                    color: DalinColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final mins in presets)
                      OutlinedButton(
                        onPressed: () async {
                          final added = stepsFromWalkingMinutes(mins);
                          await onAddSteps(added);
                          if (sheetCtx.mounted) Navigator.pop(sheetCtx);
                        },
                        child: Text(
                          ar
                              ? '$mins د (+${stepsFromWalkingMinutes(mins)})'
                              : '${mins}m (+${stepsFromWalkingMinutes(mins)})',
                          style: const TextStyle(fontFeatures: _tabular),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: customCtrl,
                        keyboardType: TextInputType.number,
                        style: const TextStyle(fontFeatures: _tabular),
                        decoration: InputDecoration(
                          labelText: ar ? 'دقائق مخصصة' : 'Custom minutes',
                          hintText: '20',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    FilledButton(
                      onPressed: () async {
                        final mins = int.tryParse(customCtrl.text.trim()) ?? 0;
                        if (mins <= 0) return;
                        await onAddSteps(stepsFromWalkingMinutes(mins));
                        if (sheetCtx.mounted) Navigator.pop(sheetCtx);
                      },
                      child: Text(ar ? 'أضف' : 'Add'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
    customCtrl.dispose();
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
    final logged = dailyLoggedNutrition(log);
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

    final ar = state.language == 'ar';
    final doneToday = log.mealsDone + log.habitsDone;
    final proteinFraction = macros.proteinMax <= 0
        ? 0.0
        : (logged.proteinGrams / macros.proteinMax).clamp(0.0, 1.0);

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
    const enShortDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    final dateLabel = ar
        ? '${arWeekdays[selectedDay.weekday - 1]}، ${selectedDay.day} ${DalinFormat.arMonths[selectedDay.month - 1]}'
        : '${enShortDays[selectedDay.weekday - 1]}, ${DalinFormat.enMonths[selectedDay.month - 1]} ${selectedDay.day}';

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

    final entries = List.of(journey.weightEntries)
      ..sort((a, b) => a.date.compareTo(b.date));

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
            Builder(
              builder: (context) {
                final themePrefs = context.watch<ThemePrefs>();
                final t = AppTheme.tokens(context);
                final isDark = themePrefs.themeMode != ThemeMode.light;
                return IconButton(
                  onPressed: () => themePrefs.toggleThemeMode(),
                  tooltip: ar
                      ? (isDark ? 'الوضع الفاتح الدافئ' : 'الوضع الداكن AMOLED')
                      : (isDark ? 'Warm Light mode' : 'AMOLED Dark mode'),
                  style: IconButton.styleFrom(
                    backgroundColor: t.surface,
                    minimumSize: const Size(44, 44),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(color: t.border),
                    ),
                  ),
                  icon: Icon(
                    isDark ? DalinIcons.lightMode : DalinIcons.darkMode,
                    color: t.primary,
                    size: 19,
                  ),
                );
              },
            ),
            const SizedBox(width: 6),
            TextButton(
              onPressed: () => state.toggleLanguage(),
              style: TextButton.styleFrom(
                minimumSize: const Size(44, 44),
                padding: const EdgeInsets.symmetric(horizontal: 8),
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
                  minimumSize: const Size(44, 44),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: const BorderSide(color: DalinColors.border),
                  ),
                ),
                icon: const Icon(
                  LucideIcons.calculator,
                  color: DalinColors.textPrimary,
                  size: 20,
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
            gradient: LinearGradient(
              begin: AlignmentDirectional.topStart,
              end: AlignmentDirectional.bottomEnd,
              colors: [
                DalinColors.lime.withValues(alpha: 0.08),
                DalinColors.surface,
              ],
            ),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: DalinColors.lime.withValues(alpha: 0.24),
            ),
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
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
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
                  const Spacer(),
                  OutlinedButton.icon(
                    onPressed: () => _showQuickWeightSheet(context),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 38),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(
                      LucideIcons.plus,
                      size: 15,
                      color: DalinColors.lime,
                    ),
                    label: Text(
                      ar ? 'سجّل وزنك' : 'Log weight',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: DalinColors.lime,
                      ),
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
              value: '${logged.proteinGrams} / ${macros.proteinMax} ${ar ? 'جم' : 'g'}',
              sub: ar
                  ? 'النطاق ${macros.proteinLabel} جم'
                  : 'Range ${macros.proteinLabel} g',
              fraction: proteinFraction,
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
              syncedDistanceKm: log.syncedDistanceKm,
              syncedActiveCalories: log.syncedActiveCalories,
              strideMetersOverride: profile.calibratedStrideMeters,
            );
            final stepsDistLabel = stepsMetrics.isExactSyncedDistance
                ? stepsMetrics.distanceKm.toStringAsFixed(2)
                : stepsMetrics.distanceKm.toStringAsFixed(1);
            final stepsSourceLabel = log.stepsSource != null
                ? HealthConnectService.friendlySourceLabel(
                    log.stepsSource,
                    ar: ar,
                  )
                : null;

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

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AnimatedCalorieRingCard(
                  consumedCalories: logged.calories,
                  targetCalories: targetKcal,
                  proteinGrams: logged.proteinGrams,
                  proteinTarget: macros.proteinMax,
                  carbsGrams: logged.carbsGrams,
                  carbsTarget: macros.carbMax,
                  fatGrams: logged.fatGrams,
                  fatTarget: macros.fatMax,
                  ar: ar,
                  onAddFood: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => EgyptianFoodSearchScreen(
                        dateIso: _selectedDate,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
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
                              sub: ar
                                  ? 'أكلت ${logged.calories} سعرة'
                                  : 'Logged ${logged.calories} kcal',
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
                              label: stepsSourceLabel != null
                                  ? (ar
                                      ? 'الخطوات · $stepsSourceLabel'
                                      : 'Steps · $stepsSourceLabel')
                                  : (ar ? 'الخطوات' : 'Steps'),
                              value: '${log.steps}',
                              sub: ar
                                  ? '${stepsMetrics.caloriesBurned} سعرة · $stepsDistLabel كم'
                                  : '${stepsMetrics.caloriesBurned} kcal · $stepsDistLabel km',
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
                                  : () => state.adjustDailySteps(
                                        journey.id,
                                        _selectedDate,
                                        -500,
                                      ),
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(0, 42),
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 6),
                              ),
                              child: const Text('−500'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => state.adjustDailySteps(
                                journey.id,
                                _selectedDate,
                                500,
                              ),
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(0, 42),
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 6),
                              ),
                              child: const Text('+500'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => state.adjustDailySteps(
                                journey.id,
                                _selectedDate,
                                1000,
                              ),
                              style: OutlinedButton.styleFrom(
                                backgroundColor: DalinColors.limeSoft,
                                foregroundColor: DalinColors.lime,
                                side: BorderSide(
                                  color:
                                      DalinColors.lime.withValues(alpha: 0.35),
                                ),
                                minimumSize: const Size(0, 42),
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 6),
                              ),
                              child: const Text(
                                '+1000',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _showWalkMinutesSheet(
                                context,
                                ar: ar,
                                onAddSteps: (added) => state.adjustDailySteps(
                                  journey.id,
                                  _selectedDate,
                                  added,
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(0, 42),
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 8),
                              ),
                              icon: const Icon(
                                LucideIcons.clock,
                                size: 15,
                                color: DalinColors.lime,
                              ),
                              label: Text(
                                ar ? 'مشي بالدقائق' : 'Walk mins',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _syncingHealth
                                  ? null
                                  : () => _syncStepsFromHealthConnect(context),
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(0, 42),
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 8),
                              ),
                              icon: _syncingHealth
                                  ? const SizedBox(
                                      width: 14,
                                      height: 14,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: DalinColors.lime,
                                      ),
                                    )
                                  : const Icon(
                                      DalinIcons.sync,
                                      size: 15,
                                      color: DalinColors.lime,
                                    ),
                              label: Text(
                                ar
                                    ? (stepsSourceLabel != null
                                        ? 'تحديث الخطوات'
                                        : 'مزامنة Fit / Samsung')
                                    : (stepsSourceLabel != null
                                        ? 'Sync steps'
                                        : 'Sync Fit / Samsung'),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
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
              const SizedBox(height: 12),
              Row(
                children: [
                  if (nextMeal != null) ...[
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final meal = nextMeal!;
                          await updateLog(
                              (l) => l.completedMeals[meal.id] = true);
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
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                        ),
                        icon: const Icon(
                          LucideIcons.check,
                          color: DalinColors.lime,
                          size: 16,
                        ),
                        label: Text(
                          ar
                              ? 'سجّل ${nextMeal.titleText('ar')}'
                              : 'Log ${nextMeal.titleText('en')}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => EgyptianFoodSearchScreen(
                            dateIso: _selectedDate,
                          ),
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: DalinColors.limeSoft,
                        foregroundColor: DalinColors.lime,
                        side: BorderSide(
                          color: DalinColors.lime.withValues(alpha: 0.35),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                      ),
                      icon: const Icon(DalinIcons.foodDb, size: 16),
                      label: Text(
                        ar ? 'طعام بالجرام' : 'Food by gram',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // ---- 5b & 6. Compact Optional Trackers Row (Fasting + Sleep) ----
        if (state.healthModules.fastingEnabled ||
            state.healthModules.sleepEnabled) ...[
          const SizedBox(height: 12),
          Builder(
            builder: (context) {
              final fasting = state.fasting;
              final prog = computeFastingProgress(fasting);
              String fmtClock(DateTime dt) {
                final p = dt.hour >= 12 ? (ar ? 'م' : 'PM') : (ar ? 'ص' : 'AM');
                final h12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
                final mm = dt.minute.toString().padLeft(2, '0');
                return '$h12:$mm $p';
              }

              final sleepFraction = latestSleep == null
                  ? 0.0
                  : (latestSleep.durationMinutes /
                          (state.sleepGoalMinutes > 0
                              ? state.sleepGoalMinutes
                              : 480))
                      .clamp(0.0, 1.0);

              Widget compactFastingCard() {
                return InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const FastingScreen()),
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: DalinColors.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: prog.isFasting
                            ? DalinColors.lime.withValues(alpha: 0.4)
                            : DalinColors.border,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              LucideIcons.clock,
                              color: DalinColors.lime,
                              size: 16,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                ar
                                    ? 'الصيام (${fasting.targetHours}:${24 - fasting.targetHours})'
                                    : 'Fasting (${fasting.targetHours}:${24 - fasting.targetHours})',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: DalinColors.textSecondary,
                                ),
                              ),
                            ),
                            Icon(
                              chevron,
                              size: 15,
                              color: DalinColors.textMuted,
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          prog.isFasting
                              ? formatDurationHm(prog.elapsed.inMinutes)
                              : (ar ? 'جاهز' : 'Ready'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: prog.isFasting
                                ? DalinColors.lime
                                : DalinColors.textPrimary,
                            fontFeatures: _tabular,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          prog.isFasting
                              ? (prog.goalReached
                                  ? (ar ? 'تم هدف الصيام' : 'Goal reached')
                                  : (ar
                                      ? 'الإفطار ${fmtClock(prog.targetEndTime!)}'
                                      : 'Break ${fmtClock(prog.targetEndTime!)}'))
                              : (ar ? 'اضغط لبدء الصيام' : 'Tap to start'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            color: DalinColors.textMuted,
                            fontFeatures: _tabular,
                          ),
                        ),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(99),
                          child: LinearProgressIndicator(
                            value: prog.percent,
                            minHeight: 5,
                            backgroundColor: DalinColors.surfaceElevated,
                            valueColor:
                                const AlwaysStoppedAnimation(DalinColors.lime),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }

              Widget compactSleepCard() {
                return InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const SleepScreen()),
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(14),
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
                            const Icon(
                              LucideIcons.moon,
                              color: DalinColors.lime,
                              size: 16,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                ar ? 'النوم' : 'Sleep',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: DalinColors.textSecondary,
                                ),
                              ),
                            ),
                            Icon(
                              chevron,
                              size: 15,
                              color: DalinColors.textMuted,
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          latestSleep == null
                              ? '—'
                              : formatDurationHm(latestSleep.durationMinutes),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: DalinColors.textPrimary,
                            fontFeatures: _tabular,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          latestSleep == null
                              ? (ar ? 'سجّل نوم امبارح' : 'Log last night')
                              : (ar ? 'ساعة · آخر 7 ليالي' : 'hrs · 7-day trend'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            color: DalinColors.textMuted,
                            fontFeatures: _tabular,
                          ),
                        ),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(99),
                          child: LinearProgressIndicator(
                            value: sleepFraction,
                            minHeight: 5,
                            backgroundColor: DalinColors.surfaceElevated,
                            valueColor:
                                const AlwaysStoppedAnimation(DalinColors.lime),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }

              final showFast = state.healthModules.fastingEnabled;
              final showSleep = state.healthModules.sleepEnabled;
              if (showFast && showSleep) {
                return Row(
                  children: [
                    Expanded(child: compactFastingCard()),
                    const SizedBox(width: 12),
                    Expanded(child: compactSleepCard()),
                  ],
                );
              }
              return showFast ? compactFastingCard() : compactSleepCard();
            },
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
      ],
    );
  }
}
