// DALIN-V12: dedicated Data & Local Backup sub-screen with live last-backup time, JSON/CSV export, and JSON restore.
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../logic.dart';
import '../main.dart';
import '../state/app_state.dart';

class DataBackupScreen extends StatefulWidget {
  const DataBackupScreen({super.key});

  @override
  State<DataBackupScreen> createState() => _DataBackupScreenState();
}

class _DataBackupScreenState extends State<DataBackupScreen> {
  bool _busy = false;

  String _formatLastBackup(String? iso, bool ar) {
    if (iso == null) {
      return ar ? 'لسه ما اتعملتش نسخة' : 'No backup yet';
    }
    final dt = DateTime.tryParse(iso);
    if (dt == null) return ar ? 'تم الحفظ' : 'Saved';
    final now = DateTime.now();
    final isToday = dateKey(dt) == dateKey(now);
    final period = dt.hour >= 12 ? (ar ? 'م' : 'PM') : (ar ? 'ص' : 'AM');
    final h12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final mm = dt.minute.toString().padLeft(2, '0');
    if (isToday) {
      return ar ? 'النهارده $h12:$mm $period' : 'Today $h12:$mm $period';
    }
    return '${dateKey(dt)} · $h12:$mm $period';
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
      await Share.shareXFiles(
        [XFile(file.path)],
        subject: 'Dalin backup',
      );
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
                  ? (ar ? 'تم استعادة النسخة بنجاح' : 'Backup restored successfully')
                  : (ar
                      ? 'الملف مش نسخة احتياطية صالحة من Dalin'
                      : 'Could not import this file. Make sure it is a valid Dalin backup.'),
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

    Widget row({
      required IconData icon,
      required String title,
      required String subtitle,
      required String trailing,
      VoidCallback? onTap,
    }) {
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 4),
          child: Row(
            children: [
              Icon(icon, color: DalinColors.lime, size: 22),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: DalinColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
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
                trailing,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: onTap != null
                      ? DalinColors.lime
                      : DalinColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      );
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
                ar ? 'بياناتك' : 'Your data',
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: DalinColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                ar ? 'نسخ احتياطي وتصدير' : 'Backup & export',
                style: const TextStyle(
                  fontSize: 14,
                  color: DalinColors.textSecondary,
                ),
              ),
              const SizedBox(height: 18),
              Expanded(
                child: ListView(
                  physics: const BouncingScrollPhysics(),
                  children: [
                    row(
                      icon: Icons.storage_outlined,
                      title: ar ? 'آخر نسخة احتياطية' : 'Last backup',
                      subtitle: _formatLastBackup(state.lastBackupIso, ar),
                      trailing: hasBackup
                          ? (ar ? 'تم' : 'Done')
                          : (ar ? 'جديد' : 'New'),
                    ),
                    const Divider(color: DalinColors.border, height: 1),
                    row(
                      icon: Icons.download_outlined,
                      title: ar ? 'تصدير JSON' : 'Export JSON',
                      subtitle: ar ? 'رحلاتك ووجباتك' : 'Journeys, meals & logs',
                      trailing: ar ? 'جاهز' : 'Ready',
                      onTap: () => _exportJson(context),
                    ),
                    const Divider(color: DalinColors.border, height: 1),
                    row(
                      icon: Icons.table_chart_outlined,
                      title: ar ? 'تصدير CSV (Excel)' : 'Export CSV (Excel)',
                      subtitle: ar ? 'سجل قياسات الوزن' : 'Weight log table',
                      trailing: ar ? 'جاهز' : 'Ready',
                      onTap: () => _exportCsv(context),
                    ),
                    const Divider(color: DalinColors.border, height: 1),
                    row(
                      icon: Icons.verified_user_outlined,
                      title: ar ? 'الخصوصية' : 'Privacy',
                      subtitle: ar
                          ? 'البيانات على جهازك'
                          : 'Saved locally on your device',
                      trailing: ar ? 'محلي' : 'Local',
                    ),
                    const Divider(color: DalinColors.border, height: 1),
                    row(
                      icon: Icons.sync,
                      title: ar ? 'استعادة نسخة' : 'Restore backup',
                      subtitle: ar ? 'من ملف عندك' : 'From a JSON file',
                      trailing: ar ? 'اختيار ملف' : 'Pick file',
                      onTap: () => _importJson(context),
                    ),
                    const Divider(color: DalinColors.border, height: 1),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _busy ? null : () => _exportJson(context),
                style: FilledButton.styleFrom(
                  backgroundColor: DalinColors.lime,
                  foregroundColor: DalinColors.onLime,
                  minimumSize: const Size.fromHeight(54),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                child: _busy
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: DalinColors.onLime,
                        ),
                      )
                    : Text(
                        ar ? 'اعمل نسخة احتياطية دلوقتي' : 'Back up now',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
              ),
              const SizedBox(height: 8),
              Text(
                ar
                    ? 'قبل أي تحديث أو حذف'
                    : 'Recommended before any update or reset',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  color: DalinColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
