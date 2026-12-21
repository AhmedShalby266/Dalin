import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../main.dart';
import '../state/app_state.dart';
import '../widgets/dalin_ui.dart';

class DataBackupScreen extends StatefulWidget {
  const DataBackupScreen({super.key});

  @override
  State<DataBackupScreen> createState() => _DataBackupScreenState();
}

class _DataBackupScreenState extends State<DataBackupScreen> {
  bool _busy = false;

  String _formatLastBackup(String? iso, bool ar) {
    if (iso == null) return ar ? 'لسه ما اتعملتش نسخة' : 'No backup yet';
    final dt = DateTime.tryParse(iso);
    if (dt == null) return ar ? 'تم الحفظ' : 'Saved';
    return DalinFormat.relativeDateTime(dt, ar: ar);
  }

  Future<void> _exportJson(BuildContext context) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final state = AppStateScope.of(context);
      final journey = state.currentJourney;
      final file = File(
        '${Directory.systemTemp.path}/dalin-${journey.id}.json',
      );
      await file.writeAsString(state.exportJourneyJson(journey.id));
      await state.markBackupNow();
      await Share.shareXFiles([XFile(file.path)], subject: 'Dalin backup');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _exportCsv(BuildContext context) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final state = AppStateScope.of(context);
      final journey = state.currentJourney;
      final file = File(
        '${Directory.systemTemp.path}/dalin-${journey.id}.csv',
      );
      await file.writeAsString(state.exportJourneyCsv(journey.id));
      await Share.shareXFiles(
        [XFile(file.path)],
        subject: 'Dalin weight history CSV',
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _importJson(BuildContext context) async {
    if (_busy) return;
    final state = AppStateScope.of(context);
    final ar = state.language == 'ar';
    final journey = state.currentJourney;
    setState(() => _busy = true);
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
      );
      if (result == null || result.isEmpty) return;
      String? text;
      try {
        final picked = result.first;
        if (picked.path != null) {
          text = await File(picked.path!).readAsString();
        }
      } catch (_) {
        text = null;
      }
      final ok = text != null && await state.importJourneyJson(journey.id, text);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              ok
                  ? (ar ? 'تم استعادة النسخة بنجاح' : 'Backup restored')
                  : (ar
                      ? 'الملف مش نسخة احتياطية صالحة من Dalin'
                      : 'Not a valid Dalin backup file'),
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final ar = state.language == 'ar';
    final hasBackup = state.lastBackupIso != null;

    return Scaffold(
      backgroundColor: DalinColors.bg,
      appBar: AppBar(backgroundColor: DalinColors.bg, elevation: 0),
      body: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 4, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DalinPageHeader(
                title: ar ? 'بياناتك' : 'Your data',
                subtitle: ar ? 'نسخ احتياطي وتصدير' : 'Backup & export',
              ),
              const SizedBox(height: 18),
              Expanded(
                child: ListView(
                  physics: const BouncingScrollPhysics(),
                  children: [
                    DalinListRow(
                      icon: Icons.storage_outlined,
                      title: ar ? 'آخر نسخة احتياطية' : 'Last backup',
                      subtitle: _formatLastBackup(state.lastBackupIso, ar),
                      trailingText: hasBackup
                          ? (ar ? 'تم' : 'Done')
                          : (ar ? 'جديد' : 'New'),
                    ),
                    const Divider(color: DalinColors.border, height: 1),
                    DalinListRow(
                      icon: Icons.download_outlined,
                      title: ar ? 'تصدير JSON' : 'Export JSON',
                      subtitle: ar ? 'رحلاتك ووجباتك' : 'Journeys, meals & logs',
                      trailingText: ar ? 'جاهز' : 'Ready',
                      accentTrailing: true,
                      onTap: () => _exportJson(context),
                    ),
                    const Divider(color: DalinColors.border, height: 1),
                    DalinListRow(
                      icon: Icons.table_chart_outlined,
                      title: ar ? 'تصدير CSV (Excel)' : 'Export CSV (Excel)',
                      subtitle: ar ? 'سجل قياسات الوزن' : 'Weight log table',
                      trailingText: ar ? 'جاهز' : 'Ready',
                      accentTrailing: true,
                      onTap: () => _exportCsv(context),
                    ),
                    const Divider(color: DalinColors.border, height: 1),
                    DalinListRow(
                      icon: Icons.verified_user_outlined,
                      title: ar ? 'الخصوصية' : 'Privacy',
                      subtitle: ar
                          ? 'البيانات على جهازك'
                          : 'Saved locally on your device',
                      trailingText: ar ? 'محلي' : 'Local',
                    ),
                    const Divider(color: DalinColors.border, height: 1),
                    DalinListRow(
                      icon: Icons.sync,
                      title: ar ? 'استعادة نسخة' : 'Restore backup',
                      subtitle: ar ? 'من ملف عندك' : 'From a JSON file',
                      trailingText: ar ? 'اختيار ملف' : 'Pick file',
                      accentTrailing: true,
                      onTap: () => _importJson(context),
                    ),
                    const Divider(color: DalinColors.border, height: 1),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              DalinPrimaryAction(
                label: ar ? 'اعمل نسخة احتياطية دلوقتي' : 'Back up now',
                caption: ar
                    ? 'قبل أي تحديث أو حذف'
                    : 'Recommended before any update or reset',
                busy: _busy,
                onPressed: () => _exportJson(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
