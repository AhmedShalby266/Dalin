// DALIN-HOME-V7: impeccable mobile streak badge tokens & tabular numerals (2026-12-19).
// DALIN-HOME-V6: shipped with calm home design pack (2026-12-19).
/// Phase 1: silent Streak packages wired as small services.
/// flip_board and video_player_win are present in pubspec only:
/// flip_board is abandoned (2023) and video_player_win is Windows-only,
/// so neither is imported in the Android code path.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' show FontFeature;

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:uuid/uuid.dart';

import '../main.dart';

class StreakCoreModel extends ChangeNotifier {
  String? lastBackupPath;
  void setBackup(String path) {
    lastBackupPath = path;
    notifyListeners();
  }
}

class StreakCoreScope extends StatelessWidget {
  const StreakCoreScope({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) =>
      ChangeNotifierProvider(create: (_) => StreakCoreModel(), child: child);
}

String newStreakId() => const Uuid().v4();
String streakHash(String input) =>
    sha256.convert(utf8.encode(input)).toString();

Future<String> appVersionLabel() async {
  final info = await PackageInfo.fromPlatform();
  return '${info.version}+${info.buildNumber}';
}

Future<bool> openExternal(String url) =>
    launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);

/// Zip a JSON backup into the app documents folder (local only).
Future<String> zipJsonBackup(String json) async {
  final dir = await getApplicationDocumentsDirectory();
  final encoded = utf8.encode(json);
  final archive = Archive()
    ..addFile(ArchiveFile('dalin-backup.json', encoded.length, encoded));
  final bytes = ZipEncoder().encode(archive) ?? <int>[];
  final file = File('${dir.path}/dalin-backup-${newStreakId()}.zip');
  await file.writeAsBytes(bytes, flush: true);
  return file.path;
}

class StreakFlameBadge extends StatelessWidget {
  const StreakFlameBadge({super.key, required this.days});
  final int days;
  @override
  Widget build(BuildContext context) => Chip(
        backgroundColor: DalinColors.surface,
        side: const BorderSide(color: DalinColors.border),
        avatar: const Icon(
          LucideIcons.flame,
          size: 16,
          color: DalinColors.lime,
        ),
        label: Text(
          '$days',
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            color: DalinColors.textPrimary,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
      );
}
