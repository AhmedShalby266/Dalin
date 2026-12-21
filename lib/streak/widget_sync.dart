/// Phase 6: home-screen widget data sync (home_widget).
import 'package:flutter/material.dart';
import 'package:home_widget/home_widget.dart';

import '../logic.dart';
import '../state/app_state.dart';

class WidgetSync {
  static Future<void> sync(AppState state) async {
    final journey = state.currentJourney;
    final progress = journeyProgress(
        startWeight: journey.startWeight,
        currentWeight: journey.currentWeight,
        targetWeight: journey.targetWeight);
    await HomeWidget.saveWidgetData<String>('dalin_title', 'Dalin');
    await HomeWidget.saveWidgetData<String>(
        'dalin_weight', '${journey.currentWeight.toStringAsFixed(1)} kg');
    await HomeWidget.saveWidgetData<String>(
        'dalin_remaining', '${progress.remaining.toStringAsFixed(1)} kg to go');
    await HomeWidget.updateWidget(
        name: 'DalinWidgetProvider',
        androidName: 'DalinWidgetProvider',
        qualifiedAndroidName: 'com.dalin.nutrition.DalinWidgetProvider');
  }
}

class WidgetSyncSection extends StatelessWidget {
  const WidgetSyncSection({super.key});
  @override
  Widget build(BuildContext context) {
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const SizedBox(height: 24),
      Text(ar ? 'ويدجت الشاشة الرئيسية' : 'Home widget',
          style: Theme.of(context).textTheme.titleLarge),
      Text(ar
          ? 'بعد التثبيت أضف ويدجت Dalin من شاشة الهاتف الرئيسية، ثم حدّث بياناته من هنا.'
          : 'Add the Dalin widget from your home screen, then sync here.'),
      OutlinedButton(
        onPressed: () async {
          await WidgetSync.sync(AppStateScope.of(context));
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(ar ? 'تم التحديث' : 'Synced')));
          }
        },
        child: Text(ar ? 'تحديث الويدجت' : 'Sync widget'),
      ),
    ]);
  }
}
