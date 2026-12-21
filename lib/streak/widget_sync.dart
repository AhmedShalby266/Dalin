/// Phase 6+: home-screen widget data sync (home_widget) with bilingual
/// Arabic/English weight, remaining goal, daily steps, and water cups.
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:home_widget/home_widget.dart';

import '../logic.dart';
import '../state/app_state.dart';

class WidgetSync {
  static Future<void> sync(AppState state) async {
    if (kIsWeb || (!Platform.isAndroid && !Platform.isIOS)) return;
    try {
      final ar = state.language == 'ar';
      final journey = state.currentJourney;
      final progress = journeyProgress(
        startWeight: journey.startWeight,
        currentWeight: journey.currentWeight,
        targetWeight: journey.targetWeight,
      );
      final todayLog = state.dailyLog(journey.id, dateKey(DateTime.now()));
      final weightStr = formatWeight(journey.currentWeight);
      final remStr = formatWeight(progress.remaining);

      await HomeWidget.saveWidgetData<String>(
        'dalin_title',
        ar ? 'دالين' : 'Dalin',
      );
      await HomeWidget.saveWidgetData<String>(
        'dalin_weight',
        ar ? '$weightStr كجم' : '$weightStr kg',
      );
      await HomeWidget.saveWidgetData<String>(
        'dalin_remaining',
        progress.remaining <= 0.05
            ? (ar ? 'وصلت لهدفك!' : 'Goal reached!')
            : (ar ? 'باقي $remStr كجم للهدف' : '$remStr kg to goal'),
      );
      await HomeWidget.saveWidgetData<String>(
        'dalin_metrics',
        ar
            ? '${todayLog.steps} خطوة · ${todayLog.water}/8 ماء'
            : '${todayLog.steps} steps · ${todayLog.water}/8 water',
      );
      await HomeWidget.updateWidget(
        name: 'DalinWidgetProvider',
        androidName: 'DalinWidgetProvider',
        qualifiedAndroidName: 'com.dalin.nutrition.DalinWidgetProvider',
      );
    } catch (_) {
      // Widget may not be pinned on the home screen; ignore gracefully.
    }
  }
}

class WidgetSyncSection extends StatelessWidget {
  const WidgetSyncSection({super.key});
  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final ar = state.language == 'ar';
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const SizedBox(height: 24),
      Text(ar ? 'ويدجت الشاشة الرئيسية' : 'Home widget',
          style: Theme.of(context).textTheme.titleLarge),
      Text(ar
          ? 'بعد التثبيت أضف ويدجت Dalin من شاشة الهاتف الرئيسية، وبيتحدّث تلقائياً مع وزنك وخطواتك.'
          : 'Add the Dalin widget from your home screen; it auto-updates with your weight and steps.'),
      OutlinedButton(
        onPressed: () async {
          await WidgetSync.sync(state);
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(ar ? 'تم تحديث الويدجت' : 'Widget synced')));
          }
        },
        child: Text(ar ? 'تحديث الويدجت' : 'Sync widget'),
      ),
    ]);
  }
}
