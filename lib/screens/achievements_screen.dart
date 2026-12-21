// DALIN-V12: dynamic Achievements screen computed live from real journey data.
import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../logic.dart';
import '../main.dart';
import '../state/app_state.dart';

class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key});

  static const _tabular = [FontFeature.tabularFigures()];

  IconData _iconFor(String key) {
    switch (key) {
      case 'trophy':
        return Icons.emoji_events_outlined;
      case 'flame':
        return LucideIcons.flame;
      case 'footprints':
        return LucideIcons.footprints;
      case 'target':
        return LucideIcons.target;
      case 'water':
        return LucideIcons.droplets;
      case 'scale':
        return LucideIcons.scale;
      case 'moon':
        return LucideIcons.moon;
      default:
        return Icons.star_outline_rounded;
    }
  }

  void _showMilestoneSheet(
    BuildContext context,
    AchievementItem item,
    bool ar,
  ) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: DalinColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 12, 20, 24),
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
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: DalinColors.limeSoft,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      _iconFor(item.iconKey),
                      color: DalinColors.lime,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            color: DalinColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          item.subtitle,
                          style: const TextStyle(
                            fontSize: 13,
                            color: DalinColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    item.unlocked ? (ar ? 'تم' : 'Done') : '${item.percent}%',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: DalinColors.lime,
                      fontFeatures: _tabular,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  value: (item.percent / 100).clamp(0.0, 1.0),
                  minHeight: 8,
                  backgroundColor: DalinColors.surfaceElevated,
                  valueColor: const AlwaysStoppedAnimation(DalinColors.lime),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                item.hint,
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.55,
                  color: DalinColors.body,
                ),
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () => Navigator.pop(sheetCtx),
                child: Text(ar ? 'تمام، يلا نكمّل' : 'Got it, let’s keep going'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final ar = state.language == 'ar';
    final items = computeAchievements(state.currentJourney, ar: ar);
    final unlockedCount = items.where((e) => e.unlocked).length;

    // Sort unlocked first, then highest progress descending.
    final sorted = List<AchievementItem>.from(items)
      ..sort((a, b) {
        if (a.unlocked != b.unlocked) return a.unlocked ? -1 : 1;
        return b.percent.compareTo(a.percent);
      });

    AchievementItem? nextUp;
    for (final item in sorted) {
      if (!item.unlocked) {
        nextUp = item;
        break;
      }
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
                ar ? 'إنجازاتك' : 'Your achievements',
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: DalinColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                ar
                    ? '$unlockedCount من ${items.length}'
                    : '$unlockedCount of ${items.length} unlocked',
                style: const TextStyle(
                  fontSize: 14,
                  color: DalinColors.textSecondary,
                  fontFeatures: _tabular,
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.separated(
                  physics: const BouncingScrollPhysics(),
                  itemCount: sorted.length,
                  separatorBuilder: (_, __) =>
                      const Divider(color: DalinColors.border, height: 1),
                  itemBuilder: (context, i) {
                    final item = sorted[i];
                    return InkWell(
                      onTap: () => _showMilestoneSheet(context, item, ar),
                      borderRadius: BorderRadius.circular(14),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 18,
                          horizontal: 4,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              _iconFor(item.iconKey),
                              color: item.unlocked
                                  ? DalinColors.lime
                                  : DalinColors.lime.withValues(alpha: 0.7),
                              size: 24,
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.title,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: DalinColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    item.subtitle,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: DalinColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              item.unlocked
                                  ? (ar ? 'تم' : 'Done')
                                  : '${item.percent}%',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: item.unlocked
                                    ? DalinColors.lime
                                    : DalinColors.textPrimary,
                                fontFeatures: _tabular,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () {
                  final target = nextUp ?? sorted.first;
                  _showMilestoneSheet(context, target, ar);
                },
                style: FilledButton.styleFrom(
                  backgroundColor: DalinColors.lime,
                  foregroundColor: DalinColors.onLime,
                  minimumSize: const Size.fromHeight(54),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                child: Text(
                  nextUp != null
                      ? (ar ? 'شوف الإنجاز الجاي' : 'See next milestone')
                      : (ar ? 'أنجزت كل التحديات!' : 'All milestones unlocked!'),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                nextUp != null
                    ? (ar
                        ? 'قريب من ${nextUp.title} (${nextUp.percent}%)'
                        : 'Close to ${nextUp.title} (${nextUp.percent}%)')
                    : (ar ? 'أداء ممتاز — استمر!' : 'Amazing work — keep going!'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  color: DalinColors.textMuted,
                  fontFeatures: _tabular,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
