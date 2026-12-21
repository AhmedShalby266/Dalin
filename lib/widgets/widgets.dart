// DALIN-HOME-V7: impeccable mobile widgets — full-card ripples, 48dp targets, 4-step grid & sheet CTA (2026-12-19).
// DALIN-HOME-V6: calm meal rows + flat cards (2026-12-19).
// DALIN-MEALS-V5: meal cards open a full detail sheet (2026-12-19).
import 'dart:math' as math;
import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../data/seed_data.dart';
import '../l10n/app_strings.dart';
import '../main.dart';
import 'glass_painters.dart';

const _tabularFigures = [FontFeature.tabularFigures()];

/// Calm neutral surface card with 1px hairline border and zero neon glow.
/// Class name kept for untouched screens.
class GlassCard extends StatelessWidget {
  const GlassCard({super.key, required this.child, this.padding, this.margin});

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin ?? const EdgeInsets.only(bottom: 12),
      padding: padding,
      decoration: BoxDecoration(
        color: DalinColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: DalinColors.border),
      ),
      child: child,
    );
  }
}

/// Activity grid: one rounded square per day, intensity by completion
/// score (0-100). Days are chronological LTR; [scores] oldest first.
class ActivityGrid extends StatelessWidget {
  const ActivityGrid({super.key, required this.scores});

  final List<int?> scores; // null = no log that day

  Color _color(int? s) {
    if (s == null || s == 0) return DalinColors.surfaceElevated;
    if (s < 35) return const Color(0xFF233012);
    if (s < 65) return const Color(0xFF476914);
    if (s < 90) return const Color(0xFF7FB31D);
    return DalinColors.lime;
  }

  @override
  Widget build(BuildContext context) {
    if (scores.isEmpty) return const SizedBox.shrink();
    final weeks = (scores.length / 7).ceil();
    return Directionality(
      textDirection: TextDirection.ltr,
      child: LayoutBuilder(
        builder: (context, c) {
          final cell = math.max(0.0, (c.maxWidth - (weeks - 1) * 4) / weeks);
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (var w = 0; w < weeks; w++)
                Column(
                  children: [
                    for (var d = 0; d < 7; d++)
                      Container(
                        width: cell,
                        height: cell,
                        margin: EdgeInsets.only(bottom: d == 6 ? 0 : 4),
                        decoration: BoxDecoration(
                          color: _color(
                            w * 7 + d < scores.length
                                ? scores[w * 7 + d]
                                : null,
                          ),
                          borderRadius: BorderRadius.circular(cell * 0.28),
                        ),
                      ),
                  ],
                ),
            ],
          );
        },
      ),
    );
  }
}

/// Flame streak badge: consecutive committed days.
class StreakBadge extends StatelessWidget {
  const StreakBadge({super.key, required this.days, required this.label});

  final int days;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: DalinColors.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: DalinColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(LucideIcons.flame, color: DalinColors.lime, size: 18),
          const SizedBox(width: 6),
          Text(
            '$days',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: DalinColors.textPrimary,
              fontFeatures: _tabularFigures,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: DalinColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Small progress ring around an icon (macro / water indicators).
class MiniRing extends StatelessWidget {
  const MiniRing({
    super.key,
    required this.fraction,
    required this.color,
    required this.child,
    this.size = 56,
  });

  final double fraction; // 0-1
  final Color color;
  final Widget child;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _MiniRingPainter(fraction: fraction, color: color),
        child: Center(child: child),
      ),
    );
  }
}

class _MiniRingPainter extends CustomPainter {
  _MiniRingPainter({required this.fraction, required this.color});

  final double fraction;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 4;
    if (radius <= 0) return;
    final track = Paint()
      ..color = DalinColors.surfaceElevated
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, track);
    final arc = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * fraction.clamp(0, 1),
      false,
      arc,
    );
  }

  @override
  bool shouldRepaint(covariant _MiniRingPainter old) =>
      old.fraction != fraction || old.color != color;
}

/// Weight ring wrapper kept for backward compatibility.
class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.percent,
    required this.size,
    required this.centerLabel,
    required this.subLabel,
  });

  final double percent;
  final double size;
  final String centerLabel;
  final String subLabel;

  @override
  Widget build(BuildContext context) {
    return GlassWeightRing(
      percent: percent,
      size: size,
      strokeWidth: 12,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            centerLabel,
            style: const TextStyle(
              fontSize: 40,
              height: 1.05,
              fontWeight: FontWeight.w800,
              color: DalinColors.textPrimary,
              fontFeatures: _tabularFigures,
            ),
          ),
          Text(
            subLabel,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              height: 1.45,
              color: DalinColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Calm - / + counter row for one portion type with 48dp touch targets.
class PortionCounter extends StatelessWidget {
  const PortionCounter({
    super.key,
    required this.label,
    required this.hint,
    required this.value,
    required this.onChanged,
    this.icon,
    this.iconColor,
  });

  final IconData? icon;
  final Color? iconColor;
  final String label;
  final String hint;
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 10, 12),
      decoration: BoxDecoration(
        color: DalinColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: DalinColors.border),
      ),
      child: Row(
        children: [
          if (icon != null) ...[
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: DalinColors.surfaceElevated,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: DalinColors.border),
              ),
              child: Icon(
                icon,
                color: iconColor ?? DalinColors.lime,
                size: 19,
              ),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: DalinColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  hint,
                  style: const TextStyle(
                    fontSize: 12,
                    height: 1.4,
                    color: DalinColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            onPressed: value > 0 ? () => onChanged(value - 1) : null,
            style: IconButton.styleFrom(
              backgroundColor: DalinColors.surfaceElevated,
              minimumSize: const Size(44, 48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(color: DalinColors.border),
              ),
            ),
            icon: Icon(
              LucideIcons.minus,
              size: 18,
              color: value > 0
                  ? DalinColors.textPrimary
                  : DalinColors.textMuted,
            ),
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 34),
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: DalinColors.textPrimary,
                fontFeatures: _tabularFigures,
              ),
            ),
          ),
          IconButton(
            onPressed: () => onChanged(value + 1),
            style: IconButton.styleFrom(
              backgroundColor: DalinColors.surfaceElevated,
              minimumSize: const Size(48, 48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(color: DalinColors.border),
              ),
            ),
            icon: const Icon(
              LucideIcons.plus,
              size: 20,
              color: DalinColors.lime,
            ),
          ),
        ],
      ),
    );
  }
}

/// Eight tappable water cups (goal: 8 cups) — kept for any screen that uses it.
class WaterCups extends StatelessWidget {
  const WaterCups({
    super.key,
    required this.cups,
    required this.onChanged,
    required this.goalLabel,
  });

  final int cups;
  final ValueChanged<int> onChanged;
  final String goalLabel;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              MiniRing(
                fraction: cups / 8,
                color: DalinColors.lime,
                size: 48,
                child: const Icon(
                  LucideIcons.glassWater,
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
                      goalLabel,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: DalinColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$cups / 8',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: DalinColors.lime,
                        fontFeatures: _tabularFigures,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: List.generate(8, (i) {
              final filled = i < cups;
              return Expanded(
                child: Semantics(
                  button: true,
                  label: 'تعيين الماء إلى ${i + 1} أكواب',
                  child: InkWell(
                    onTap: () => onChanged(cups == i + 1 ? i : i + 1),
                    borderRadius: BorderRadius.circular(10),
                    child: SizedBox(
                      height: 44,
                      child: Icon(
                        filled ? LucideIcons.glassWater : LucideIcons.droplet,
                        size: 22,
                        color: filled
                            ? DalinColors.lime
                            : DalinColors.textMuted,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

/// Calm meal row with full readable text, 48dp completion toggle,
/// alternative cycler, and a full modal detail sheet with a primary CTA.
class MealCard extends StatelessWidget {
  const MealCard({
    super.key,
    required this.template,
    required this.selectedIndex,
    required this.isDone,
    required this.strings,
    required this.onCycle,
    required this.onToggleDone,
    this.onSelectOption,
  });

  final MealTemplate template;
  final int selectedIndex;
  final bool isDone;
  final Strings strings;
  final VoidCallback onCycle;
  final VoidCallback onToggleDone;
  final ValueChanged<int>? onSelectOption;

  @override
  Widget build(BuildContext context) {
    final lang = strings.lang;
    final safeIndex = selectedIndex % template.options.length;
    final option = template.options[safeIndex];

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: isDone
            ? DalinColors.surface.withOpacity(0.62)
            : DalinColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDone
              ? DalinColors.border.withOpacity(0.6)
              : DalinColors.border,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _showMealDetail(context),
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(12, 14, 14, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  button: true,
                  label: isDone
                      ? (lang == 'ar'
                          ? 'إلغاء إكمال ${template.titleText(lang)}'
                          : 'Undo ${template.titleText(lang)}')
                      : (lang == 'ar'
                          ? 'تسجيل ${template.titleText(lang)} كمكتملة'
                          : 'Log ${template.titleText(lang)} as done'),
                  child: InkWell(
                    onTap: onToggleDone,
                    borderRadius: BorderRadius.circular(999),
                    child: SizedBox(
                      width: 44,
                      height: 44,
                      child: Center(
                        child: Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isDone
                                ? DalinColors.lime
                                : Colors.transparent,
                            border: Border.all(
                              color: isDone
                                  ? DalinColors.lime
                                  : DalinColors.textMuted,
                              width: 1.8,
                            ),
                          ),
                          child: isDone
                              ? const Icon(
                                  LucideIcons.check,
                                  size: 16,
                                  color: DalinColors.onLime,
                                )
                              : null,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              template.titleText(lang),
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 16,
                                height: 1.35,
                                decoration: isDone
                                    ? TextDecoration.lineThrough
                                    : TextDecoration.none,
                                color: isDone
                                    ? DalinColors.textSecondary
                                    : DalinColors.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            _mealIcon(template.id),
                            color: DalinColors.textMuted,
                            size: 18,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        option.text(lang),
                        style: TextStyle(
                          fontSize: 14,
                          height: 1.55,
                          color: isDone
                              ? DalinColors.textMuted
                              : DalinColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${template.timeText(lang)} • ${option.macroText(lang)}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: DalinColors.textMuted,
                          fontFeatures: _tabularFigures,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          InkWell(
                            onTap: onCycle,
                            borderRadius: BorderRadius.circular(10),
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(minHeight: 40),
                              child: Align(
                                alignment: AlignmentDirectional.centerStart,
                                child: Padding(
                                  padding: const EdgeInsetsDirectional.only(
                                    end: 8,
                                  ),
                                  child: Text(
                                    '${strings.t('alternative')} (${safeIndex + 1}/${template.options.length})',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: DalinColors.lime,
                                      fontFeatures: _tabularFigures,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const Spacer(),
                          Text(
                            lang == 'ar' ? 'التفاصيل' : 'Details',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: DalinColors.textMuted,
                            ),
                          ),
                          const SizedBox(width: 2),
                          Icon(
                            lang == 'ar'
                                ? LucideIcons.chevronLeft
                                : LucideIcons.chevronRight,
                            size: 14,
                            color: DalinColors.textMuted,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showMealDetail(BuildContext context) {
    final lang = strings.lang;
    final ar = lang == 'ar';
    var index = selectedIndex % template.options.length;
    var done = isDone;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: DalinColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setSheetState) {
          final option = template.options[index];
          return SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: const EdgeInsetsDirectional.fromSTEB(20, 12, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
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
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: DalinColors.surfaceElevated,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: DalinColors.border),
                        ),
                        child: Icon(
                          _mealIcon(template.id),
                          color: DalinColors.lime,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              template.titleText(lang),
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 18,
                                height: 1.3,
                                color: DalinColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              template.timeText(lang),
                              style: const TextStyle(
                                fontSize: 13,
                                color: DalinColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: DalinColors.surfaceElevated,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: DalinColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          ar ? 'الوجبة المختارة' : 'Selected meal',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                            color: DalinColors.lime,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          option.text(lang),
                          style: const TextStyle(
                            fontSize: 15,
                            height: 1.6,
                            color: DalinColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          option.macroText(lang),
                          style: const TextStyle(
                            fontSize: 13,
                            color: DalinColors.textSecondary,
                            fontFeatures: _tabularFigures,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    '${ar ? 'كل البدائل' : 'All alternatives'} (${template.options.length})',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: DalinColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...List.generate(template.options.length, (i) {
                    final alt = template.options[i];
                    final selected = i == index;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        color: selected
                            ? DalinColors.limeSoft
                            : DalinColors.bg,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: selected
                              ? DalinColors.lime
                              : DalinColors.border,
                        ),
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () {
                            setSheetState(() => index = i);
                            onSelectOption?.call(i);
                          },
                          borderRadius: BorderRadius.circular(14),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(top: 2),
                                  child: Icon(
                                    selected
                                        ? LucideIcons.checkCircle2
                                        : LucideIcons.circle,
                                    size: 20,
                                    color: selected
                                        ? DalinColors.lime
                                        : DalinColors.textMuted,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${strings.t('alternative')} ${i + 1}',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: selected
                                              ? DalinColors.lime
                                              : DalinColors.textSecondary,
                                          fontFeatures: _tabularFigures,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        alt.text(lang),
                                        style: const TextStyle(
                                          fontSize: 14,
                                          height: 1.55,
                                          color: DalinColors.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        alt.macroText(lang),
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: DalinColors.textMuted,
                                          fontFeatures: _tabularFigures,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 12),
                  // Single primary CTA inside the sheet for one-handed completion.
                  FilledButton.icon(
                    onPressed: () {
                      setSheetState(() => done = !done);
                      onToggleDone();
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: done
                          ? DalinColors.surfaceElevated
                          : DalinColors.lime,
                      foregroundColor: done
                          ? DalinColors.textPrimary
                          : DalinColors.onLime,
                      minimumSize: const Size.fromHeight(48),
                      side: done
                          ? const BorderSide(color: DalinColors.border)
                          : null,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: Icon(
                      done ? LucideIcons.check : LucideIcons.plus,
                      size: 18,
                    ),
                    label: Text(
                      done
                          ? (ar ? 'مكتملة — اضغط للتراجع' : 'Done — tap to undo')
                          : (ar ? 'تسجيل الوجبة كمكتملة' : 'Mark meal as done'),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

IconData _mealIcon(String id) => switch (id) {
      'preworkout' => LucideIcons.zap,
      'breakfast' => LucideIcons.coffee,
      'lunch' => LucideIcons.salad,
      'dinner' => LucideIcons.utensils,
      _ => LucideIcons.utensils,
    };

/// Calm habit row matching MealCard's circular check ergonomics & full-card ripple.
class HabitTile extends StatelessWidget {
  const HabitTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    this.icon,
  });

  final IconData? icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool?> onChanged;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: value
            ? DalinColors.surface.withOpacity(0.62)
            : DalinColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: value
              ? DalinColors.border.withOpacity(0.6)
              : DalinColors.border,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => onChanged(!value),
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(12, 14, 14, 14),
            child: Row(
              children: [
                SizedBox(
                  width: 44,
                  height: 44,
                  child: Center(
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: value ? DalinColors.lime : Colors.transparent,
                        border: Border.all(
                          color: value
                              ? DalinColors.lime
                              : DalinColors.textMuted,
                          width: 1.8,
                        ),
                      ),
                      child: value
                          ? const Icon(
                              LucideIcons.check,
                              size: 16,
                              color: DalinColors.onLime,
                            )
                          : null,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                          decoration: value
                              ? TextDecoration.lineThrough
                              : TextDecoration.none,
                          color: value
                              ? DalinColors.textSecondary
                              : DalinColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.45,
                          color: value
                              ? DalinColors.textMuted
                              : DalinColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                if (icon != null) ...[
                  const SizedBox(width: 10),
                  Icon(
                    icon,
                    color: value ? DalinColors.lime : DalinColors.textMuted,
                    size: 19,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Compact stat card kept for compatibility with any secondary screens.
class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.label,
    required this.value,
    required this.sub,
    this.icon,
    this.iconColor,
  });

  final IconData? icon;
  final Color? iconColor;
  final String label;
  final String value;
  final String sub;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
      child: Column(
        children: [
          if (icon != null) ...[
            MiniRing(
              fraction: 0.75,
              color: iconColor ?? DalinColors.lime,
              size: 48,
              child: Icon(
                icon,
                color: iconColor ?? DalinColors.lime,
                size: 20,
              ),
            ),
            const SizedBox(height: 8),
          ],
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              color: DalinColors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: DalinColors.textPrimary,
              fontFeatures: _tabularFigures,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            sub,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              color: DalinColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}
