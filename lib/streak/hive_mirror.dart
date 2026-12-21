/// Phase 4: Hive mirror of Dalin data. SAFETY RULES:
/// - Original SharedPreferences data is NEVER deleted or modified here.
/// - A JSON backup file is written before mirroring.
/// - App keeps reading from SharedPreferences (dual-run); switching the
///   read source happens only after Ahmed verifies counts himself.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HiveMirror {
  static const boxName = 'dalin_mirror_v1';
  static String status = 'not run';

  static Future<void> initAndMirror() async {
    try {
      await Hive.initFlutter();
      final box = await Hive.openBox(boxName);
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('dalin_state_v1');
      if (raw == null) {
        status = 'no source data yet';
        return;
      }
      final dir = await getApplicationDocumentsDirectory();
      final backup = File('${dir.path}/dalin-json-backup-before-hive.json');
      await backup.writeAsString(raw, flush: true);
      await box.put('dalin_state_v1', raw);
      await box.put('mirrored_at', DateTime.now().toIso8601String());
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final count = (decoded['journeys'] as List? ?? []).length;
      status = 'mirrored $count journeys; backup: ${backup.path}';
    } catch (e) {
      status = 'mirror failed (original untouched): $e';
    }
  }

  static Future<String> verify() async {
    try {
      final box = await Hive.openBox(boxName);
      final mirrored = box.get('dalin_state_v1') as String?;
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('dalin_state_v1');
      if (mirrored == null || raw == null) return 'missing copy';
      int count(String s) =>
          ((jsonDecode(s) as Map<String, dynamic>)['journeys'] as List? ?? [])
              .length;
      return 'original journeys=${count(raw)} hive journeys=${count(mirrored)} '
          'identical=${mirrored == raw}';
    } catch (e) {
      return 'verify failed: $e';
    }
  }
}

class HiveMirrorSection extends StatefulWidget {
  const HiveMirrorSection({super.key});
  @override
  State<HiveMirrorSection> createState() => _HiveMirrorSectionState();
}

class _HiveMirrorSectionState extends State<HiveMirrorSection> {
  String? _result;
  @override
  Widget build(BuildContext context) {
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const SizedBox(height: 24),
      Text(ar ? 'نسخة Hive الاحتياطية' : 'Hive mirror',
          style: Theme.of(context).textTheme.titleLarge),
      Text(HiveMirror.status),
      if (_result != null) Text(_result!),
      OutlinedButton(
        onPressed: () async {
          final r = await HiveMirror.verify();
          if (mounted) setState(() => _result = r);
        },
        child: Text(ar ? 'تحقق من التطابق' : 'Verify match'),
      ),
      Text(ar
          ? 'الأصل لا يُحذف، والقراءة ما زالت من الأصل حتى تتحقق بنفسك.'
          : 'Original is never deleted; reads still use the original.'),
    ]);
  }
}
