// DALIN-HOME-V7: impeccable mobile stats & share card — cohesive brand dark card, LTR bar chart & tabular figures (2026-12-19).
// DALIN-HOME-V6: shipped with calm home design pack (2026-12-19).
/// Phase 3: extended statistics (fl_chart) + share card as image
/// (gal saves to gallery, share_plus 12 API on Ahmed's machine).
import 'dart:io';
import 'dart:ui' as ui;
import 'dart:ui' show FontFeature;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:gal/gal.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../logic.dart';
import '../main.dart';
import '../state/app_state.dart';

double _adherence(dynamic log) {
  if (log == null) return 0;
  var done = 0;
  var total = 0;
  for (final v in (log.completedMeals as Map).values) {
    total++;
    if (v == true) done++;
  }
  for (final v in (log.habits as Map).values) {
    total++;
    if (v == true) done++;
  }
  return total == 0 ? 0 : done / total;
}

class StatsShareSection extends StatefulWidget {
  const StatsShareSection({super.key});
  @override
  State<StatsShareSection> createState() => _StatsShareSectionState();
}

class _StatsShareSectionState extends State<StatsShareSection> {
  static const _tabular = [FontFeature.tabularFigures()];

  final _cardKey = GlobalKey();
  String? _status;

  Future<File?> _capture() async {
    final boundary =
        _cardKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) return null;
    final image = await boundary.toImage(pixelRatio: 3);
    try {
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      if (data == null) return null;
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/dalin-progress.png');
      await file.writeAsBytes(data.buffer.asUint8List(), flush: true);
      return file;
    } finally {
      image.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final journey = state.currentJourney;
    final progress = journeyProgress(
      startWeight: journey.startWeight,
      currentWeight: journey.currentWeight,
      targetWeight: journey.targetWeight,
    );
    final now = DateTime.now();
    final bars = <BarChartGroupData>[];
    for (var i = 13; i >= 0; i--) {
      final d = DateTime(now.year, now.month, now.day - i);
      final key =
          '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
      bars.add(
        BarChartGroupData(
          x: 13 - i,
          barRods: [
            BarChartRodData(
              toY: _adherence(journey.dailyLogs[key]) * 100,
              color: DalinColors.lime,
              width: 10,
              borderRadius: BorderRadius.circular(4),
              backDrawRodData: BackgroundBarChartRodData(
                show: true,
                toY: 100,
                color: DalinColors.surfaceElevated,
              ),
            ),
          ],
        ),
      );
    }
    final ar = state.language == 'ar';

    return Container(
      margin: const EdgeInsets.only(top: 16),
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
            ar ? 'التزام آخر 14 يوم' : 'Last 14 days adherence',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: DalinColors.textPrimary,
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 160,
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: BarChart(
                BarChartData(
                  maxY: 100,
                  barGroups: bars,
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    bottomTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 34,
                        interval: 50,
                        getTitlesWidget: (v, _) => Text(
                          '${v.toInt()}%',
                          style: const TextStyle(
                            fontSize: 11,
                            color: DalinColors.textMuted,
                            fontFeatures: _tabular,
                          ),
                        ),
                      ),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: 50,
                    getDrawingHorizontalLine: (_) => const FlLine(
                      color: DalinColors.border,
                      strokeWidth: 1,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          RepaintBoundary(
            key: _cardKey,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: DalinColors.bg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: DalinColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'DALIN',
                        style: TextStyle(
                          color: DalinColors.lime,
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.4,
                        ),
                      ),
                      Text(
                        '${progress.percent.toStringAsFixed(0)}%',
                        style: const TextStyle(
                          color: DalinColors.textSecondary,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          fontFeatures: _tabular,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    ar
                        ? 'فقدت ${progress.lost.toStringAsFixed(1)} كجم'
                        : 'Lost ${progress.lost.toStringAsFixed(1)} kg',
                    style: const TextStyle(
                      color: DalinColors.textPrimary,
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      fontFeatures: _tabular,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    ar
                        ? 'المتبقي ${progress.remaining.toStringAsFixed(1)} كجم للوصول إلى الهدف'
                        : '${progress.remaining.toStringAsFixed(1)} kg to go until goal',
                    style: const TextStyle(
                      color: DalinColors.textSecondary,
                      fontSize: 14,
                      height: 1.5,
                      fontFeatures: _tabular,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  icon: const Icon(Icons.share, size: 18),
                  label: Text(
                    ar ? 'مشاركة البطاقة' : 'Share card',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  onPressed: () async {
                    try {
                      final f = await _capture();
                      if (f == null) return;
                      await SharePlus.instance.share(
                        ShareParams(files: [XFile(f.path)], text: 'Dalin'),
                      );
                    } catch (_) {
                      if (mounted) {
                        setState(
                          () => _status =
                              ar ? 'تعذّرت المشاركة' : 'Share failed',
                        );
                      }
                    }
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.photo_library_outlined, size: 18),
                  label: Text(
                    ar ? 'حفظ في المعرض' : 'Save',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  onPressed: () async {
                    try {
                      final f = await _capture();
                      if (f == null) return;
                      await Gal.putImage(f.path, album: 'Dalin');
                      if (mounted) {
                        setState(
                          () => _status = ar ? 'تم الحفظ في المعرض' : 'Saved',
                        );
                      }
                    } catch (_) {
                      if (mounted) {
                        setState(
                          () => _status =
                              ar ? 'تعذّر الحفظ في المعرض' : 'Save failed',
                        );
                      }
                    }
                  },
                ),
              ),
            ],
          ),
          if (_status != null)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                _status!,
                style: const TextStyle(
                  fontSize: 13,
                  color: DalinColors.textSecondary,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
