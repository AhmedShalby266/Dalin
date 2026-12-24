// DALIN-CALC-V3: شاشة حاسبة السعرات الحرارية ونسبة الدهون ومدة الرحلة
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../logic.dart';
import '../logic/calculator_logic.dart';
import '../main.dart';
import '../models.dart';
import '../state/app_state.dart';
import '../widgets/widgets.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  Sex _sex = Sex.male;
  Activity _activity = Activity.moderate;
  Goal _goal = Goal.lose;
  bool _initialized = false;

  final TextEditingController _ageCtrl = TextEditingController(text: '35');
  final TextEditingController _heightCtrl = TextEditingController(text: '175');
  final TextEditingController _weightCtrl = TextEditingController(text: '80');
  final TextEditingController _targetWeightCtrl =
      TextEditingController(text: '70');
  final TextEditingController _waistCtrl = TextEditingController(text: '95');
  final TextEditingController _neckCtrl = TextEditingController(text: '40');
  final TextEditingController _hipCtrl = TextEditingController(text: '100');
  final TextEditingController _stepsCtrl = TextEditingController(text: '8000');

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;

    final state = AppStateScope.of(context);
    final journey = state.currentJourney;
    final profile = state.calculatorProfile;
    _sex = profile.sex == 'female' ? Sex.female : Sex.male;
    _goal = switch (profile.goal) {
      'loseFast' => Goal.loseFast,
      'maintain' => Goal.maintain,
      'gain' => Goal.gain,
      _ => Goal.lose,
    };
    _activity = switch (journey.activity) {
      'light' => Activity.light,
      'high' => Activity.active,
      _ => Activity.moderate,
    };
    _ageCtrl.text = '${profile.age}';
    _heightCtrl.text = _formatInput(profile.heightCm);
    _neckCtrl.text = _formatInput(profile.neckCm);
    _hipCtrl.text = _formatInput(profile.hipCm);
    _weightCtrl.text = _formatInput(journey.currentWeight);
    _targetWeightCtrl.text = _formatInput(journey.targetWeight);

    final todayLog = state.dailyLog(journey.id, dateKey(DateTime.now()));
    if (todayLog.steps > 0) {
      _stepsCtrl.text = '${todayLog.steps}';
    }

    final sortedEntries = List<WeightEntry>.from(journey.weightEntries)
      ..sort((a, b) => a.date.compareTo(b.date));
    double? latestWaist;
    for (final entry in sortedEntries.reversed) {
      final w = entry.waist;
      if (w != null && w > 0) {
        latestWaist = w;
        break;
      }
    }
    _waistCtrl.text = _formatInput(latestWaist ?? profile.waistCm);
  }

  @override
  void dispose() {
    _ageCtrl.dispose();
    _heightCtrl.dispose();
    _weightCtrl.dispose();
    _targetWeightCtrl.dispose();
    _waistCtrl.dispose();
    _neckCtrl.dispose();
    _hipCtrl.dispose();
    _stepsCtrl.dispose();
    super.dispose();
  }

  String _formatInput(double value) {
    if (value == value.roundToDouble()) {
      return value.toStringAsFixed(0);
    }
    return value.toStringAsFixed(1);
  }

  String _normalizeDigits(String input) {
    const arabicIndic = '٠١٢٣٤٥٦٧٨٩';
    const easternArabic = '۰۱۲۳۴۵۶۷۸۹';
    final buffer = StringBuffer();
    for (final rune in input.runes) {
      final ch = String.fromCharCode(rune);
      final idxAr = arabicIndic.indexOf(ch);
      if (idxAr != -1) {
        buffer.write(idxAr);
        continue;
      }
      final idxFa = easternArabic.indexOf(ch);
      if (idxFa != -1) {
        buffer.write(idxFa);
        continue;
      }
      if (ch == '٫' || ch == ',') {
        buffer.write('.');
        continue;
      }
      buffer.write(ch);
    }
    return buffer.toString();
  }

  double? _parsePositiveDouble(String raw) {
    final normalized = _normalizeDigits(raw.trim());
    if (normalized.isEmpty) return null;
    final parsed = double.tryParse(normalized);
    if (parsed == null || !parsed.isFinite || parsed <= 0) return null;
    return parsed;
  }

  int? _parsePositiveInt(String raw) {
    final normalized = _normalizeDigits(raw.trim());
    if (normalized.isEmpty) return null;
    final parsed = int.tryParse(normalized);
    if (parsed == null || parsed <= 0) return null;
    return parsed;
  }

  String _formatDate(DateTime date, bool ar) {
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
    const enMonths = [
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
    final month = ar ? arMonths[date.month - 1] : enMonths[date.month - 1];
    return ar
        ? '${date.day} $month ${date.year}'
        : '$month ${date.day}, ${date.year}';
  }

  String _activityLabel(Activity a, bool ar) => switch (a) {
        Activity.sedentary => ar ? 'قليل الحركة' : 'Sedentary',
        Activity.light => ar ? 'خفيف (1-3 أيام)' : 'Light (1-3d)',
        Activity.moderate => ar ? 'متوسط (3-5 أيام)' : 'Moderate (3-5d)',
        Activity.active => ar ? 'نشيط (6-7 أيام)' : 'Active (6-7d)',
        Activity.athlete => ar ? 'رياضي' : 'Athlete',
      };

  String _goalLabel(Goal g, bool ar) => switch (g) {
        Goal.loseFast => ar ? 'نزول سريع' : 'Fast loss',
        Goal.lose => ar ? 'نزول ثابت' : 'Steady loss',
        Goal.maintain => ar ? 'ثبات الوزن' : 'Maintain',
        Goal.gain => ar ? 'زيادة هادئة' : 'Lean gain',
      };

  String _goalDeltaLabel(Goal g, bool ar) {
    if (g.adjustment == 0) return ar ? 'بدون تعديل' : 'No adjustment';
    final sign = g.adjustment > 0 ? '+' : '';
    return ar ? '$sign${g.adjustment} سعرة' : '$sign${g.adjustment} kcal';
  }

  String _bodyFatErrorText({
    required bool ar,
    required double? waist,
    required double? neck,
    required double? hip,
  }) {
    if (waist == null || neck == null) {
      return ar
          ? 'أدخل قيمًا موجبة لمحيط الخصر والرقبة لحساب نسبة الدهون.'
          : 'Enter positive waist and neck measurements to estimate body fat.';
    }
    if (_sex == Sex.male && waist <= neck) {
      return ar
          ? 'يجب أن يكون محيط الخصر أكبر من محيط الرقبة لحساب نسبة الدهون.'
          : 'Waist circumference must be greater than neck circumference.';
    }
    if (_sex == Sex.female) {
      if (hip == null) {
        return ar
            ? 'أدخل قيمة موجبة لمحيط الأرداف لحساب نسبة الدهون للنساء.'
            : 'Enter a positive hip measurement to estimate female body fat.';
      }
      if (waist + hip <= neck) {
        return ar
            ? 'يجب أن يكون مجموع الخصر والأرداف أكبر من محيط الرقبة.'
            : 'Waist plus hip circumference must exceed neck circumference.';
      }
    }
    return ar
        ? 'المقاسات المدخلة تعطي نسبة دهون غير منطقية، يرجى مراجعة الأرقام.'
        : 'These measurements produce an unrealistic body fat value. Please check your numbers.';
  }

  String _journeyUnavailableMessage(
    JourneyResult result,
    double currentWeight,
    double targetWeight,
    bool ar,
  ) {
    final reason = result.reason;
    if (ar && reason != null && reason.isNotEmpty) {
      return reason;
    }
    if (result.status == JourneyStatus.maintenance) {
      return ar
          ? 'الهدف الحالي هو الثبات؛ اختر هدف نزول أو زيادة لتقدير مدة الرحلة.'
          : 'Current goal is maintenance. Choose a loss or gain goal to estimate duration.';
    }
    final wantLoss = targetWeight < currentWeight;
    if (wantLoss && _goal == Goal.gain) {
      return ar
          ? 'لا يمكن النزول مع هدف الزيادة؛ اختر هدف نزول للوصول للوزن المستهدف.'
          : 'Cannot lose weight with a gain goal. Pick a weight-loss goal instead.';
    }
    if (!wantLoss && (_goal == Goal.lose || _goal == Goal.loseFast)) {
      return ar
          ? 'لا يمكن زيادة الوزن مع هدف النزول؛ اختر هدف زيادة للوصول للوزن المستهدف.'
          : 'Cannot gain weight with a loss goal. Pick a weight-gain goal instead.';
    }
    return ar
        ? 'يتعذر الوصول للوزن المستهدف بالسعرات الحالية؛ يستقر الوزن قرب ${result.finalWeightKg.toStringAsFixed(1)} كجم.'
        : 'Cannot reach the target weight with current calories; weight stabilizes near ${result.finalWeightKg.toStringAsFixed(1)} kg.';
  }

  Widget _sectionHeader({
    required IconData icon,
    required String title,
    String? subtitle,
  }) {
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: DalinColors.emeraldSoft,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: DalinColors.emerald.withAlpha(64),
            ),
          ),
          child: Icon(icon, color: DalinColors.emerald, size: 19),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: DalinColors.textPrimary,
                ),
              ),
              if (subtitle != null)
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: DalinColors.textSecondary,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _capsuleButton({
    required String label,
    required bool selected,
    required VoidCallback onTap,
    bool expand = false,
  }) {
    final pill = InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        alignment: expand ? Alignment.center : null,
        decoration: BoxDecoration(
          color: selected ? DalinColors.emerald : DalinColors.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? DalinColors.emerald : DalinColors.inputBorder,
            width: selected ? 1.5 : 1.2,
          ),
        ),
        child: Row(
          mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (selected) ...[
              Icon(
                LucideIcons.check,
                size: 15,
                color: DalinColors.onEmerald,
              ),
              const SizedBox(width: 6),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: selected
                      ? DalinColors.onEmerald
                      : DalinColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
    return expand ? Expanded(child: pill) : pill;
  }

  Widget _numberField({
    required TextEditingController controller,
    required String label,
    required String unit,
    bool decimal = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: DalinColors.textSecondary,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: decimal
              ? const TextInputType.numberWithOptions(decimal: true)
              : TextInputType.number,
          onChanged: (_) => setState(() {}),
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: DalinColors.textPrimary,
          ),
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: DalinColors.inputFill,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            suffixText: unit,
            suffixStyle: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: DalinColors.textMuted,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(
                color: DalinColors.inputBorder,
                width: 1.2,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(
                color: DalinColors.focusBorder,
                width: 2.0,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _calmNotice(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: DalinColors.inputFill,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: DalinColors.inputBorder),
      ),
      child: Text(
        message,
        style: TextStyle(
          fontSize: 13,
          height: 1.5,
          color: DalinColors.textSecondary,
        ),
      ),
    );
  }

  Widget _metricBox({
    required String label,
    required String value,
    required String sub,
    Color? valueColor,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        decoration: BoxDecoration(
          color: DalinColors.inputFill,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: DalinColors.border),
        ),
        child: Column(
          children: [
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: DalinColors.textSecondary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              value,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: valueColor ?? DalinColors.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              sub,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: DalinColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCaloriesSection({
    required bool ar,
    required double? bmrValue,
    required int? maintValue,
    required int? targetCalories,
    required String kcalUnit,
  }) {
    if (bmrValue == null || maintValue == null || targetCalories == null) {
      return GlassCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionHeader(
              icon: LucideIcons.flame,
              title: ar ? 'السعرات الحرارية' : 'Daily Calories',
            ),
            const SizedBox(height: 12),
            _calmNotice(
              ar
                  ? 'يرجى إدخال أرقام موجبة وصحيحة للعمر (حتى 120) والطول والوزن الحالي لعرض السعرات.'
                  : 'Please enter valid positive numbers for age (up to 120), height, and current weight to view calories.',
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        // Prominent calm emerald target calories hero card (WCAG AA >= 5.48:1)
        Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: DalinColors.gradient,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: DalinColors.emerald.withAlpha(50),
                blurRadius: 20,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(36),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      LucideIcons.flame,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          ar
                              ? 'السعرات المستهدفة يوميًا'
                              : 'Daily Target Calories',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          '${_goalLabel(_goal, ar)} • ${_goalDeltaLabel(_goal, ar)}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Colors.white.withAlpha(235),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '$targetCalories',
                    style: const TextStyle(
                      fontSize: 44,
                      height: 1.0,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text(
                      kcalUnit,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: Colors.white.withAlpha(235),
                      ),
                    ),
                  ),
                ],
              ),
              if (targetCalories == 1200) ...[
                const SizedBox(height: 8),
                Text(
                  ar
                      ? 'تم تطبيق حد الأمان الأدنى (1200 سعرة/يوم).'
                      : 'Minimum safety floor applied (1200 kcal/day).',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Colors.white.withAlpha(235),
                  ),
                ),
              ],
            ],
          ),
        ),

        // BMR & Maintenance row
        Row(
          children: [
            Expanded(
              child: GlassCard(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          LucideIcons.heartPulse,
                          color: DalinColors.emerald,
                          size: 18,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            ar ? 'الحرق الأساسي (BMR)' : 'BMR',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: DalinColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${bmrValue.round()}',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: DalinColors.textPrimary,
                      ),
                    ),
                    Text(
                      kcalUnit,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: DalinColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: GlassCard(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          LucideIcons.utensils,
                          color: DalinColors.emerald,
                          size: 18,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            ar ? 'سعرات الثبات' : 'Maintenance',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: DalinColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '$maintValue',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: DalinColors.textPrimary,
                      ),
                    ),
                    Text(
                      kcalUnit,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: DalinColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBodyFatCard({
    required bool ar,
    required double? bodyFatPct,
    required double? weightKg,
    required String? bodyFatError,
    required String kgUnit,
  }) {
    final Widget content;
    if (bodyFatPct == null || weightKg == null) {
      content = _calmNotice(
        bodyFatError ??
            (ar
                ? 'تعذر حساب نسبة الدهون بالمقاسات الحالية.'
                : 'Could not estimate body fat with these measurements.'),
      );
    } else {
      final fatMass = weightKg * (bodyFatPct / 100);
      final leanMass = weightKg - fatMass;
      content = Column(
        children: [
          Row(
            children: [
              _metricBox(
                label: ar ? 'نسبة الدهون' : 'Body fat',
                value: '${bodyFatPct.toStringAsFixed(1)}%',
                sub: ar ? 'معادلة US Navy' : 'US Navy est.',
                valueColor: DalinColors.mintDark,
              ),
              const SizedBox(width: 8),
              _metricBox(
                label: ar ? 'كتلة الدهون' : 'Fat mass',
                value: fatMass.toStringAsFixed(1),
                sub: kgUnit,
              ),
              const SizedBox(width: 8),
              _metricBox(
                label: ar ? 'الكتلة الصافية' : 'Lean mass',
                value: leanMass.toStringAsFixed(1),
                sub: kgUnit,
                valueColor: DalinColors.mint,
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: (bodyFatPct / 100).clamp(0.0, 1.0),
              minHeight: 7,
              backgroundColor: DalinColors.inputFill,
              valueColor: AlwaysStoppedAnimation(DalinColors.emerald),
            ),
          ),
        ],
      );
    }

    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeader(
            icon: LucideIcons.ruler,
            title: ar ? 'نسبة دهون الجسم (US Navy)' : 'Body Fat (US Navy)',
          ),
          const SizedBox(height: 14),
          content,
        ],
      ),
    );
  }

  Widget _buildJourneyCard({
    required bool ar,
    required JourneyResult? result,
    required double? weightKg,
    required double? targetWeightKg,
    required String? journeyError,
    required String kgUnit,
  }) {
    final Widget content;
    if (result == null || weightKg == null || targetWeightKg == null) {
      content = _calmNotice(
        journeyError ??
            (ar
                ? 'يرجى التحقق من المدخلات لعرض مدة الرحلة.'
                : 'Please check your inputs to view journey duration.'),
      );
    } else if (result.status == JourneyStatus.alreadyAtTarget) {
      content = Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: DalinColors.emeraldSoft,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: DalinColors.emerald.withAlpha(120)),
        ),
        child: Row(
          children: [
            Icon(
              LucideIcons.check,
              color: DalinColors.emerald,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                ar
                    ? 'الوزن الحالي يطابق الوزن المستهدف بالفعل.'
                    : 'Your current weight already matches your target weight.',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: DalinColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
      );
    } else if (result.status == JourneyStatus.reached && result.weeks != null) {
      final weeks = result.weeks!;
      final months = weeks / 4.345;
      final now = DateTime.now();
      final arrival = DateTime(now.year, now.month, now.day + weeks * 7);
      final avgChange = result.avgWeeklyChangeKg;
      final sign = avgChange > 0 ? '+' : '';
      content = Column(
        children: [
          Row(
            children: [
              _metricBox(
                label: ar ? 'الأسابيع' : 'Weeks',
                value: '$weeks',
                sub: ar ? 'أسبوع' : 'weeks',
                valueColor: DalinColors.emerald,
              ),
              const SizedBox(width: 8),
              _metricBox(
                label: ar ? 'الشهور' : 'Months',
                value: months.toStringAsFixed(1),
                sub: ar ? 'شهر تقريبًا' : 'months',
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: DalinColors.inputFill,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: DalinColors.border),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Icon(
                      LucideIcons.calendarCheck,
                      color: DalinColors.emerald,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        ar ? 'تاريخ الوصول المتوقع' : 'Expected arrival date',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: DalinColors.textSecondary,
                        ),
                      ),
                    ),
                    Text(
                      _formatDate(arrival, ar),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: DalinColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Icon(
                      LucideIcons.trendingDown,
                      color: DalinColors.emerald,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        ar ? 'متوسط التغير الأسبوعي' : 'Average weekly change',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: DalinColors.textSecondary,
                        ),
                      ),
                    ),
                    Text(
                      '$sign${avgChange.toStringAsFixed(2)} ${ar ? 'كجم/أسبوع' : 'kg/wk'}',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: DalinColors.emerald,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      );
    } else {
      content = _calmNotice(
        _journeyUnavailableMessage(result, weightKg, targetWeightKg, ar),
      );
    }

    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeader(
            icon: LucideIcons.calendarCheck,
            title: ar ? 'مدة الرحلة المتوقعة' : 'Estimated Journey',
            subtitle: weightKg != null && targetWeightKg != null
                ? '${_formatInput(weightKg)} → ${_formatInput(targetWeightKg)} $kgUnit'
                : null,
          ),
          const SizedBox(height: 14),
          content,
        ],
      ),
    );
  }

  Widget _buildWeightTableCard({
    required bool ar,
    required Map<double, int> weightTable,
    required double? closestTableWeight,
    required String kgUnit,
    required String kcalUnit,
  }) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeader(
            icon: LucideIcons.calculator,
            title: ar
                ? 'جدول السعرات لكل وزن (50 – 120 كجم)'
                : 'Calories by Weight (50 – 120 kg)',
            subtitle: ar
                ? 'الصف المميّز هو الأقرب لوزنك الحالي'
                : 'Highlighted row is closest to your current weight',
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    ar ? 'الوزن ($kgUnit)' : 'Weight ($kgUnit)',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: DalinColors.textSecondary,
                    ),
                  ),
                ),
                Text(
                  ar ? 'السعرات المستهدفة' : 'Target calories',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: DalinColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Divider(color: DalinColors.border, height: 12),
          for (final entry in weightTable.entries)
            _buildTableRow(
              ar: ar,
              weight: entry.key,
              calories: entry.value,
              isClosest: entry.key == closestTableWeight,
              kgUnit: kgUnit,
              kcalUnit: kcalUnit,
            ),
        ],
      ),
    );
  }

  Widget _buildTableRow({
    required bool ar,
    required double weight,
    required int calories,
    required bool isClosest,
    required String kgUnit,
    required String kcalUnit,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isClosest ? DalinColors.emeraldSoft : DalinColors.inputFill,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isClosest ? DalinColors.focusBorder : DalinColors.border,
          width: isClosest ? 1.5 : 1.0,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                Text(
                  '${weight.toStringAsFixed(0)} $kgUnit',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: isClosest ? FontWeight.w900 : FontWeight.w700,
                    color: isClosest
                        ? DalinColors.emerald
                        : DalinColors.textSecondary,
                  ),
                ),
                if (isClosest) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: DalinColors.emerald,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      ar ? 'الأقرب' : 'Closest',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: DalinColors.onEmerald,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          Text(
            '$calories $kcalUnit',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color:
                  isClosest ? DalinColors.emerald : DalinColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    DalinColors.sync(context);
    final ar = AppStateScope.of(context).language == 'ar';
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    final rawAge = _parsePositiveInt(_ageCtrl.text);
    final validAge = (rawAge != null && rawAge <= 120) ? rawAge : null;
    final heightCm = _parsePositiveDouble(_heightCtrl.text);
    final weightKg = _parsePositiveDouble(_weightCtrl.text);
    final targetWeightKg = _parsePositiveDouble(_targetWeightCtrl.text);
    final waistCm = _parsePositiveDouble(_waistCtrl.text);
    final neckCm = _parsePositiveDouble(_neckCtrl.text);
    final hipCm = _parsePositiveDouble(_hipCtrl.text);

    double? bmrValue;
    int? maintValue;
    int? targetCalories;
    Map<double, int>? weightTable;
    double? closestTableWeight;

    if (validAge != null && heightCm != null && weightKg != null) {
      bmrValue = bmr(
        sex: _sex,
        weightKg: weightKg,
        heightCm: heightCm,
        age: validAge,
      );
      maintValue = maintenanceCalories(
        sex: _sex,
        weightKg: weightKg,
        heightCm: heightCm,
        age: validAge,
        activity: _activity,
      );
      targetCalories = dailyCalories(
        sex: _sex,
        weightKg: weightKg,
        heightCm: heightCm,
        age: validAge,
        activity: _activity,
        goal: _goal,
      );
      weightTable = caloriesForEachWeight(
        sex: _sex,
        heightCm: heightCm,
        age: validAge,
        activity: _activity,
        goal: _goal,
        fromKg: 50,
        toKg: 120,
        stepKg: 5,
      );
      var minDiff = double.infinity;
      for (final w in weightTable.keys) {
        final diff = (w - weightKg).abs();
        if (diff < minDiff) {
          minDiff = diff;
          closestTableWeight = w;
        }
      }
    }

    double? bodyFatPct;
    String? bodyFatError;
    if (heightCm == null || weightKg == null) {
      bodyFatError = ar
          ? 'أدخل قيمًا موجبة للطول والوزن أولًا لحساب نسبة الدهون.'
          : 'Enter positive height and weight first to calculate body fat.';
    } else if (waistCm == null ||
        neckCm == null ||
        (_sex == Sex.female && hipCm == null)) {
      bodyFatError = _bodyFatErrorText(
        ar: ar,
        waist: waistCm,
        neck: neckCm,
        hip: hipCm,
      );
    } else {
      try {
        bodyFatPct = bodyFatPercent(
          sex: _sex,
          heightCm: heightCm,
          waistCm: waistCm,
          neckCm: neckCm,
          hipCm: _sex == Sex.female ? hipCm : null,
        );
      } catch (_) {
        bodyFatError = _bodyFatErrorText(
          ar: ar,
          waist: waistCm,
          neck: neckCm,
          hip: hipCm,
        );
      }
    }

    JourneyResult? journeyResult;
    String? journeyError;
    if (validAge == null ||
        heightCm == null ||
        weightKg == null ||
        targetWeightKg == null) {
      journeyError = ar
          ? 'أدخل قيمًا موجبة للعمر والطول والوزن الحالي والمستهدف لحساب مدة الرحلة.'
          : 'Enter positive age, height, current weight, and target weight to estimate your journey.';
    } else {
      try {
        journeyResult = journeyDuration(
          sex: _sex,
          currentWeightKg: weightKg,
          targetWeightKg: targetWeightKg,
          heightCm: heightCm,
          age: validAge,
          activity: _activity,
          goal: _goal,
        );
      } catch (_) {
        journeyError = ar
            ? 'تعذر حساب مدة الرحلة بهذه المدخلات، يرجى مراجعة الأرقام.'
            : 'Could not simulate the journey with these values. Please check your inputs.';
      }
    }

    final kcalUnit = ar ? 'سعرة/يوم' : 'kcal/day';
    final kgUnit = ar ? 'كجم' : 'kg';
    final cmUnit = ar ? 'سم' : 'cm';

    return Scaffold(
      backgroundColor: DalinColors.bg,
      appBar: AppBar(
        backgroundColor: DalinColors.bg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          tooltip: ar ? 'رجوع' : 'Back',
          onPressed: () => Navigator.of(context).maybePop(),
          icon: Icon(
            isRtl ? LucideIcons.arrowRight : LucideIcons.arrowLeft,
            color: DalinColors.textPrimary,
          ),
        ),
        title: Row(
          children: [
            Icon(
              LucideIcons.calculator,
              color: DalinColors.emerald,
              size: 20,
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                ar ? 'حاسبة السعرات والدهون' : 'Calorie & Fat Calculator',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: DalinColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        children: [
          // Trial defaults & estimate disclaimer
          Container(
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: DalinColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: DalinColors.border),
            ),
            child: Text(
              ar
                  ? 'ملحوظة: القيم الافتراضية للتجربة وتُعدّل حسب بيانات كل شخص، وجميع النتائج تقديرية.'
                  : 'Note: Default values are for trial and should be adjusted to your own data. All results are estimates.',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                height: 1.5,
                color: DalinColors.textSecondary,
              ),
            ),
          ),

          // Inputs card
          GlassCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _sectionHeader(
                  icon: LucideIcons.ruler,
                  title: ar ? 'بياناتك ومقاساتك' : 'Your Measurements',
                  subtitle: ar
                      ? 'يتم تحديث النتائج فورًا عند تعديل أي رقم'
                      : 'Results update immediately as you edit',
                ),
                const SizedBox(height: 14),
                Text(
                  ar ? 'الجنس' : 'Sex',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: DalinColors.textSecondary,
                  ),
                ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _capsuleButton(
                        label: ar ? 'ذكر' : 'Male',
                        selected: _sex == Sex.male,
                        expand: true,
                        onTap: () => setState(() => _sex = Sex.male),
                      ),
                      const SizedBox(width: 10),
                      _capsuleButton(
                        label: ar ? 'أنثى' : 'Female',
                        selected: _sex == Sex.female,
                        expand: true,
                        onTap: () => setState(() => _sex = Sex.female),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _numberField(
                          controller: _ageCtrl,
                          label: ar ? 'العمر' : 'Age',
                          unit: ar ? 'سنة' : 'yr',
                          decimal: false,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _numberField(
                          controller: _heightCtrl,
                          label: ar ? 'الطول' : 'Height',
                          unit: cmUnit,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _numberField(
                          controller: _weightCtrl,
                          label: ar ? 'الوزن الحالي' : 'Current weight',
                          unit: kgUnit,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _numberField(
                          controller: _targetWeightCtrl,
                          label: ar ? 'الوزن المستهدف' : 'Target weight',
                          unit: kgUnit,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _numberField(
                          controller: _waistCtrl,
                          label: ar ? 'محيط الخصر' : 'Waist',
                          unit: cmUnit,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _numberField(
                          controller: _neckCtrl,
                          label: ar ? 'محيط الرقبة' : 'Neck',
                          unit: cmUnit,
                        ),
                      ),
                    ],
                  ),
                  if (_sex == Sex.female) ...[
                    const SizedBox(height: 12),
                    _numberField(
                      controller: _hipCtrl,
                      label: ar ? 'محيط الأرداف' : 'Hip circumference',
                      unit: cmUnit,
                    ),
                  ],
                ],
              ),
            ),

            // Activity & Goal card
            GlassCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionHeader(
                    icon: LucideIcons.dumbbell,
                    title: ar ? 'مستوى النشاط' : 'Activity Level',
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final act in Activity.values)
                        _capsuleButton(
                          label: _activityLabel(act, ar),
                          selected: _activity == act,
                          onTap: () => setState(() => _activity = act),
                        ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  _sectionHeader(
                    icon: LucideIcons.target,
                    title: ar ? 'الهدف' : 'Goal',
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final g in Goal.values)
                        _capsuleButton(
                          label: _goalLabel(g, ar),
                          selected: _goal == g,
                          onTap: () => setState(() => _goal = g),
                        ),
                    ],
                  ),
                ],
              ),
            ),

            // Calories results
            _buildCaloriesSection(
              ar: ar,
              bmrValue: bmrValue,
              maintValue: maintValue,
              targetCalories: targetCalories,
              kcalUnit: kcalUnit,
            ),

            // Body fat card (US Navy)
            _buildBodyFatCard(
              ar: ar,
              bodyFatPct: bodyFatPct,
              weightKg: weightKg,
              bodyFatError: bodyFatError,
              kgUnit: kgUnit,
            ),

            // Journey duration card
            _buildJourneyCard(
              ar: ar,
              result: journeyResult,
              weightKg: weightKg,
              targetWeightKg: targetWeightKg,
              journeyError: journeyError,
              kgUnit: kgUnit,
            ),

            // Steps calculator card
            _buildStepsCard(
              context: context,
              ar: ar,
              weightKg: weightKg ?? 80,
              heightCm: heightCm ?? 175,
              kcalUnit: kcalUnit,
            ),

            // Weight-to-calories table (50 -> 120 kg, step 5)
            if (weightTable != null)
              _buildWeightTableCard(
                ar: ar,
                weightTable: weightTable,
                closestTableWeight: closestTableWeight,
                kgUnit: kgUnit,
                kcalUnit: kcalUnit,
              ),
          ],
        ),
    );
  }

  Widget _buildStepsCard({
    required BuildContext context,
    required bool ar,
    required double weightKg,
    required double heightCm,
    required String kcalUnit,
  }) {
    final steps = _parsePositiveInt(_stepsCtrl.text) ?? 0;
    final state = AppStateScope.of(context);
    final calibratedStride = state.calculatorProfile.calibratedStrideMeters;
    final metrics = calculateStepsMetrics(
      steps: steps,
      weightKg: weightKg,
      heightCm: heightCm,
      sex: _sex,
      strideMetersOverride: calibratedStride,
    );
    final steps300 = stepsForCalories(
      targetCalories: 300,
      weightKg: weightKg,
      heightCm: heightCm,
      sex: _sex,
      strideMetersOverride: calibratedStride,
    );

    Widget statTile(String label, String value) {
      return Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
          decoration: BoxDecoration(
            color: DalinColors.inputFill,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: DalinColors.border),
          ),
          child: Column(
            children: [
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: DalinColors.emerald,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: DalinColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _sectionHeader(
            icon: LucideIcons.footprints,
            title: ar ? 'حساب عدد الخطوات' : 'Steps Calculator',
          ),
          const SizedBox(height: 12),
          _numberField(
            controller: _stepsCtrl,
            label: ar ? 'عدد الخطوات اليومية' : 'Daily steps',
            unit: ar ? 'خطوة' : 'steps',
            decimal: false,
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: (metrics.goalPercent / 100).clamp(0.0, 1.0),
              minHeight: 7,
              backgroundColor: DalinColors.inputFill,
              valueColor: AlwaysStoppedAnimation(DalinColors.emerald),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            ar
                ? '${metrics.goalPercent}% من الهدف اليومي (${metrics.dailyGoal} خطوة)'
                : '${metrics.goalPercent}% of daily goal (${metrics.dailyGoal} steps)',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: DalinColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              statTile(
                ar ? 'حرق تقريبي' : 'Burned',
                '${metrics.caloriesBurned} $kcalUnit',
              ),
              const SizedBox(width: 8),
              statTile(
                ar ? 'المسافة' : 'Distance',
                '${metrics.distanceKm.toStringAsFixed(1)} ${ar ? 'كم' : 'km'}',
              ),
              const SizedBox(width: 8),
              statTile(
                ar ? 'وقت المشي' : 'Walk time',
                '${metrics.activeMinutes} ${ar ? 'د' : 'm'}',
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            ar
                ? 'لحرق 300 سعرة إضافية تحتاج حوالي $steps300 خطوة بوزنك الحالي.'
                : 'To burn ~300 extra kcal at your weight, aim for ~$steps300 steps.',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              height: 1.45,
              color: DalinColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () async {
              final state = AppStateScope.of(context);
              final todayKey = dateKey(DateTime.now());
              await state.updateCalculatorProfile(
                sex: _sex == Sex.female ? 'female' : 'male',
                age: _parsePositiveInt(_ageCtrl.text),
                heightCm: _parsePositiveDouble(_heightCtrl.text),
                waistCm: _parsePositiveDouble(_waistCtrl.text),
                neckCm: _parsePositiveDouble(_neckCtrl.text),
                hipCm: _parsePositiveDouble(_hipCtrl.text),
                goal: _goal.name,
              );
              await state.updateDailyLog(
                state.currentJourney.id,
                todayKey,
                (l) => l.steps = steps,
              );
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      ar
                          ? 'تم حفظ بيانات الحاسبة و$steps خطوة'
                          : 'Saved calculator profile and $steps steps',
                    ),
                  ),
                );
              }
            },
            icon: const Icon(LucideIcons.check, size: 18),
            label: Text(
              ar ? 'احفظ بيانات الحاسبة والخطوات' : 'Save profile & steps',
            ),
          ),
        ],
      ),
    );
  }
}
