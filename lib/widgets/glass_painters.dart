// DALIN-CALC-V3: shipped complete with calculator + Lucide icons (2026-12-17); file otherwise as lime v1.
// DALIN-LIME-V1 agy

import 'dart:math' as math;

import 'package:flutter/material.dart';

class GlassWeightRing extends StatelessWidget {
  const GlassWeightRing({
    super.key,
    required this.percent,
    this.size = 160,
    this.strokeWidth = 12,
    this.child,
  });

  final double percent;
  final double size;
  final double strokeWidth;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _GlassWeightRingPainter(
          percent: percent,
          strokeWidth: strokeWidth,
        ),
        child: child == null ? null : Center(child: child),
      ),
    );
  }
}

class _GlassWeightRingPainter extends CustomPainter {
  const _GlassWeightRingPainter({
    required this.percent,
    required this.strokeWidth,
  });

  static const Color _trackColor = Color(0xFF26292E);
  static const Color _cyan = Color(0xFFA3E635);
  static const Color _coral = Color(0xFFC1FF3D);
  static const Color _coralGlow = Color(0x99C1FF3D);
  static const Color _cyanGlow = Color(0x44A3E635);

  final double percent;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - strokeWidth / 2 - 4;
    if (radius <= 0) return;

    final trackPaint = Paint()
      ..color = _trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, trackPaint);

    final fraction = percent.clamp(0.0, 100.0) / 100.0;
    if (fraction <= 0) return;

    const startAngle = -math.pi / 2;
    final sweepAngle = 2 * math.pi * fraction;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final capAngle = math.min(0.25, (strokeWidth / 2) / radius);
    final useCapOffset = sweepAngle < 2 * math.pi - capAngle;
    final rotationAngle = useCapOffset ? startAngle - capAngle : startAngle;
    final gradientEnd = useCapOffset
        ? math.min(2 * math.pi, math.max(capAngle + sweepAngle, 0.01))
        : 2 * math.pi;

    final sweepShader = SweepGradient(
      startAngle: 0,
      endAngle: gradientEnd,
      colors:
          useCapOffset ? const [_cyan, _cyan, _coral] : const [_cyan, _coral],
      stops: useCapOffset
          ? [0.0, (capAngle / gradientEnd).clamp(0.0, 0.99), 1.0]
          : const [0.0, 1.0],
      tileMode: TileMode.clamp,
      transform: GradientRotation(rotationAngle),
    ).createShader(rect);

    final glowArcPaint = Paint()
      ..shader = sweepShader
      ..color = _cyanGlow
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth + 2
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
    canvas.drawArc(rect, startAngle, sweepAngle, false, glowArcPaint);

    final progressPaint = Paint()
      ..shader = sweepShader
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, startAngle, sweepAngle, false, progressPaint);

    final endAngle = startAngle + sweepAngle;
    final dotCenter = Offset(
      center.dx + radius * math.cos(endAngle),
      center.dy + radius * math.sin(endAngle),
    );

    final dotGlowPaint = Paint()
      ..color = _coralGlow
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawCircle(dotCenter, strokeWidth * 0.72, dotGlowPaint);

    final dotOuterPaint = Paint()..color = _coral;
    canvas.drawCircle(dotCenter, strokeWidth * 0.46, dotOuterPaint);

    final dotCorePaint = Paint()..color = const Color(0xFFFFFFFF);
    canvas.drawCircle(dotCenter, strokeWidth * 0.22, dotCorePaint);
  }

  @override
  bool shouldRepaint(_GlassWeightRingPainter oldDelegate) {
    return oldDelegate.percent != percent ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}

class GlassWeightChart extends StatelessWidget {
  const GlassWeightChart({
    super.key,
    required this.weights,
    this.height = 180,
  });

  final List<double> weights;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: CustomPaint(
        painter: _GlassWeightChartPainter(weights: weights),
      ),
    );
  }
}

class _GlassWeightChartPainter extends CustomPainter {
  const _GlassWeightChartPainter({required this.weights});

  static const Color _cyan = Color(0xFFA3E635);
  static const Color _cyanLineGlow = Color(0x88A3E635);
  static const Color _cyanPointHalo = Color(0x44A3E635);
  static const Color _cyanPointGlow = Color(0x99A3E635);
  static const Color _gridColor = Color(0x339AA39B);
  static const Color _dotBacking = Color(0xFF26292E);
  static const Color _areaTop = Color(0x52A3E635);
  static const Color _areaMid = Color(0x18A3E635);
  static const Color _areaBottom = Color(0x00A3E635);

  final List<double> weights;

  @override
  void paint(Canvas canvas, Size size) {
    const padLeft = 12.0;
    const padRight = 14.0;
    const padTop = 16.0;
    const padBottom = 16.0;

    final chartWidth = size.width - padLeft - padRight;
    final chartHeight = size.height - padTop - padBottom;
    if (chartWidth <= 0 || chartHeight <= 0) return;

    _drawDashedGridlines(canvas, padLeft, padTop, chartWidth, chartHeight);

    if (weights.isEmpty) return;

    final points = _computePoints(padLeft, padTop, chartWidth, chartHeight);

    if (points.length >= 2) {
      final linePath = _buildSmoothPath(points, padTop, padTop + chartHeight);

      final areaPath = Path.from(linePath)
        ..lineTo(points.last.dx, padTop + chartHeight)
        ..lineTo(points.first.dx, padTop + chartHeight)
        ..close();

      final areaRect = Rect.fromLTWH(padLeft, padTop, chartWidth, chartHeight);
      final areaPaint = Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_areaTop, _areaMid, _areaBottom],
          stops: [0.0, 0.55, 1.0],
        ).createShader(areaRect)
        ..style = PaintingStyle.fill;
      canvas.drawPath(areaPath, areaPaint);

      final glowPaint = Paint()
        ..color = _cyanLineGlow
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6.0
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
      canvas.drawPath(linePath, glowPaint);

      final linePaint = Paint()
        ..color = _cyan
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      canvas.drawPath(linePath, linePaint);
    }

    final backingPaint = Paint()..color = _dotBacking;
    final dotPaint = Paint()..color = _cyan;

    for (var i = 0; i < points.length - 1; i++) {
      final pt = points[i];
      canvas.drawCircle(pt, 4.2, backingPaint);
      canvas.drawCircle(pt, 2.9, dotPaint);
    }

    final last = points.last;
    final lastGlowPaint = Paint()
      ..color = _cyanPointGlow
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawCircle(last, 9.5, lastGlowPaint);

    final lastHaloPaint = Paint()..color = _cyanPointHalo;
    canvas.drawCircle(last, 8.0, lastHaloPaint);

    canvas.drawCircle(last, 5.0, dotPaint);

    final lastCorePaint = Paint()..color = const Color(0xFFFFFFFF);
    canvas.drawCircle(last, 2.3, lastCorePaint);
  }

  void _drawDashedGridlines(
    Canvas canvas,
    double left,
    double top,
    double width,
    double height,
  ) {
    final gridPaint = Paint()
      ..color = _gridColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    const dashWidth = 6.0;
    const dashGap = 5.0;
    final right = left + width;

    for (var i = 0; i < 3; i++) {
      final y = top + height * (i / 2);
      var x = left;
      while (x < right) {
        final nextX = math.min(x + dashWidth, right);
        canvas.drawLine(Offset(x, y), Offset(nextX, y), gridPaint);
        x += dashWidth + dashGap;
      }
    }
  }

  List<Offset> _computePoints(
    double left,
    double top,
    double width,
    double height,
  ) {
    if (weights.length == 1) {
      return [Offset(left + width / 2, top + height / 2)];
    }

    var minVal = weights.first;
    var maxVal = weights.first;
    for (var i = 1; i < weights.length; i++) {
      final w = weights[i];
      if (w < minVal) minVal = w;
      if (w > maxVal) maxVal = w;
    }

    final rawSpan = maxVal - minVal;
    final padSpan = rawSpan == 0 ? 1.0 : rawSpan * 0.12;
    final effectiveMin = minVal - padSpan;
    final effectiveSpan = (maxVal + padSpan) - effectiveMin;

    final result = <Offset>[];
    final stepX = width / (weights.length - 1);
    for (var i = 0; i < weights.length; i++) {
      final x = left + stepX * i;
      final normalized = (weights[i] - effectiveMin) / effectiveSpan;
      final y = top + height * (1.0 - normalized);
      result.add(Offset(x, y));
    }
    return result;
  }

  Path _buildSmoothPath(List<Offset> points, double minY, double maxY) {
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 0; i < points.length - 1; i++) {
      final p0 = i > 0 ? points[i - 1] : points[i];
      final p1 = points[i];
      final p2 = points[i + 1];
      final p3 = i + 2 < points.length ? points[i + 2] : p2;

      final cp1 = Offset(
        p1.dx + (p2.dx - p0.dx) / 6,
        (p1.dy + (p2.dy - p0.dy) / 6).clamp(minY, maxY),
      );
      final cp2 = Offset(
        p2.dx - (p3.dx - p1.dx) / 6,
        (p2.dy - (p3.dy - p1.dy) / 6).clamp(minY, maxY),
      );
      path.cubicTo(cp1.dx, cp1.dy, cp2.dx, cp2.dy, p2.dx, p2.dy);
    }
    return path;
  }

  @override
  bool shouldRepaint(_GlassWeightChartPainter oldDelegate) {
    if (oldDelegate.weights.length != weights.length) return true;
    for (var i = 0; i < weights.length; i++) {
      if (oldDelegate.weights[i] != weights[i]) return true;
    }
    return false;
  }
}
