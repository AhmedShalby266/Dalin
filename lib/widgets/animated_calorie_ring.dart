import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'dalin_ui.dart';

/// Smoothly animated circular calorie & macros ring card that adapts to both
/// Deep Teal Dark (#0A1A1F) and Warm Beige Light (#FAF7F2) themes.
class AnimatedCalorieRingCard extends StatelessWidget {
  const AnimatedCalorieRingCard({
    super.key,
    required this.consumedCalories,
    required this.targetCalories,
    required this.proteinGrams,
    required this.proteinTarget,
    required this.carbsGrams,
    required this.carbsTarget,
    required this.fatGrams,
    required this.fatTarget,
    required this.ar,
    this.onAddFood,
  });

  final int consumedCalories;
  final int targetCalories;
  final int proteinGrams;
  final int proteinTarget;
  final int carbsGrams;
  final int carbsTarget;
  final int fatGrams;
  final int fatTarget;
  final bool ar;
  final VoidCallback? onAddFood;

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.tokens(context);
    final safeTarget = targetCalories > 0 ? targetCalories : 2000;
    final progress = (consumedCalories / safeTarget).clamp(0.0, 1.0);
    final remaining = (safeTarget - consumedCalories).clamp(0, 99999);
    final over = consumedCalories > safeTarget
        ? consumedCalories - safeTarget
        : 0;
    final fatColor =
        t.isDark ? AppPalette.snackBarActionDark : AppPalette.calorieAccentLight;

    Widget macroBar({
      required String label,
      required int value,
      required int target,
      required Color color,
    }) {
      final frac = target > 0 ? (value / target).clamp(0.0, 1.0) : 0.0;
      return Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: t.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerEnd,
                    child: Text(
                      '$value/$target${ar ? ' جم' : 'g'}',
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: t.textPrimary,
                        fontFeatures: DalinFormat.tabular,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(end: frac),
                duration: const Duration(milliseconds: 550),
                curve: Curves.easeOutCubic,
                builder: (_, v, __) => LinearProgressIndicator(
                  value: v,
                  minHeight: 6,
                  backgroundColor: t.surfaceElevated,
                  valueColor: AlwaysStoppedAnimation(color),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: t.heroGradient,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: t.border,
          width: t.isDark ? 1.5 : 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              // Animated Circular Calorie Ring
              SizedBox(
                width: 118,
                height: 118,
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: progress),
                  duration: const Duration(milliseconds: 700),
                  curve: Curves.easeOutCubic,
                  builder: (context, animatedValue, _) {
                    return CustomPaint(
                      painter: _CalorieRingPainter(
                        progress: animatedValue,
                        trackColor: t.surfaceElevated,
                        startColor: t.primary,
                        endColor: over > 0 ? t.danger : t.amber,
                      ),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              over > 0 ? '+$over' : '$remaining',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: over > 0 ? t.danger : t.textPrimary,
                                fontFeatures: DalinFormat.tabular,
                                height: 1.1,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              over > 0
                                  ? (ar ? 'فوق الهدف' : 'over goal')
                                  : (ar ? 'سعرة متبقية' : 'kcal left'),
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: t.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 16),
              // Summary column
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(DalinIcons.calories, size: 16, color: t.primary),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            ar ? 'السعرات اليومية' : 'Daily calories',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: t.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          '$consumedCalories',
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            color: t.textPrimary,
                            fontFeatures: DalinFormat.tabular,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            '/ $safeTarget ${ar ? 'سعرة' : 'kcal'}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              color: t.textMuted,
                              fontFeatures: DalinFormat.tabular,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    if (onAddFood != null)
                      OutlinedButton.icon(
                        onPressed: onAddFood,
                        style: OutlinedButton.styleFrom(
                          backgroundColor: t.primarySoft,
                          foregroundColor: t.primary,
                          side: BorderSide(
                            color: t.primary.withValues(alpha: 0.35),
                          ),
                          minimumSize: const Size(0, 38),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                        ),
                        icon: const Icon(DalinIcons.add, size: 15),
                        label: Text(
                          ar ? 'أضف طعام بالجرام' : 'Log food by gram',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              macroBar(
                label: ar ? 'بروتين' : 'Protein',
                value: proteinGrams,
                target: proteinTarget,
                color: t.emerald,
              ),
              const SizedBox(width: 10),
              macroBar(
                label: ar ? 'كارب' : 'Carbs',
                value: carbsGrams,
                target: carbsTarget,
                color: t.amber,
              ),
              const SizedBox(width: 10),
              macroBar(
                label: ar ? 'دهون' : 'Fat',
                value: fatGrams,
                target: fatTarget,
                color: fatColor,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CalorieRingPainter extends CustomPainter {
  _CalorieRingPainter({
    required this.progress,
    required this.trackColor,
    required this.startColor,
    required this.endColor,
  });

  final double progress;
  final Color trackColor;
  final Color startColor;
  final Color endColor;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 10.5;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - stroke) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);

    if (progress <= 0.001) return;

    final sweep = 2 * math.pi * progress.clamp(0.0, 1.0);
    final arcPaint = Paint()
      ..shader = SweepGradient(
        startAngle: -math.pi / 2,
        endAngle: 1.5 * math.pi,
        colors: [startColor, endColor, startColor],
        stops: const [0.0, 0.65, 1.0],
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, -math.pi / 2, sweep, false, arcPaint);
  }

  @override
  bool shouldRepaint(covariant _CalorieRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.startColor != startColor ||
        oldDelegate.endColor != endColor;
  }
}
