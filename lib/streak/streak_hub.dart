// DALIN-HOME-V7: impeccable mobile streak hub — calm grouped cards, SafeArea & bottom-sheet color picker (2026-12-19).
// DALIN-HOME-V6: shipped with calm home design pack (2026-12-19).
/// Streak hub: entry point for merged Streak features, grows per phase.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../main.dart';
import 'focus_screen.dart';
import 'hive_mirror.dart';
import 'lock_gate.dart';
import 'reminders.dart';
import 'stats_share.dart';
import 'theme_prefs.dart';
import 'widget_sync.dart';

class StreakHub extends StatelessWidget {
  const StreakHub({super.key});
  @override
  Widget build(BuildContext context) {
    final prefs = context.watch<ThemePrefs>();
    final ar = Localizations.localeOf(context).languageCode == 'ar';

    return Scaffold(
      backgroundColor: DalinColors.bg,
      appBar: AppBar(
        title: Text(ar ? 'تخصيص Streak' : 'Streak customization'),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 28),
          children: [
            Container(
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
                    ar ? 'التصميم' : 'Design',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: DalinColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final s in DalinStyle.values)
                        ChoiceChip(
                          label: Text(s.name),
                          selected: prefs.style == s,
                          showCheckmark: false,
                          onSelected: (_) {
                            prefs.style = s;
                            prefs.save();
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Divider(height: 1, color: DalinColors.border),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: prefs.accent,
                        shape: BoxShape.circle,
                        border: Border.all(color: DalinColors.border),
                      ),
                    ),
                    title: Text(
                      ar ? 'اللون المميز' : 'Accent color',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: DalinColors.textPrimary,
                      ),
                    ),
                    onTap: () async {
                      var picked = prefs.accent;
                      final ok = await showModalBottomSheet<bool>(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: DalinColors.surface,
                        shape: const RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.vertical(top: Radius.circular(24)),
                        ),
                        builder: (ctx) => SafeArea(
                          top: false,
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.all(20),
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
                                const SizedBox(height: 16),
                                ColorPicker(
                                  pickerColor: picked,
                                  onColorChanged: (c) => picked = c,
                                ),
                                const SizedBox(height: 12),
                                FilledButton(
                                  onPressed: () => Navigator.pop(ctx, true),
                                  child: Text(ar ? 'حفظ اللون' : 'Apply color'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                      if (ok == true) {
                        prefs.accent = picked;
                        await prefs.save();
                      }
                    },
                  ),
                  const Divider(height: 1, color: DalinColors.border),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.image_outlined,
                      color: DalinColors.textSecondary,
                    ),
                    title: Text(
                      ar
                          ? 'خلفية مصورة (المعرض فقط)'
                          : 'Photo background (gallery only)',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: DalinColors.textPrimary,
                      ),
                    ),
                    subtitle: prefs.backgroundPath == null
                        ? null
                        : Text(
                            prefs.backgroundPath!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              color: DalinColors.textMuted,
                            ),
                          ),
                    onTap: () async {
                      final img = await ImagePicker()
                          .pickImage(source: ImageSource.gallery);
                      if (img != null) {
                        prefs.backgroundPath = img.path;
                        await prefs.save();
                      }
                    },
                    trailing: prefs.backgroundPath == null
                        ? null
                        : IconButton(
                            style: IconButton.styleFrom(
                              minimumSize: const Size(48, 48),
                            ),
                            icon: const Icon(
                              Icons.clear,
                              color: DalinColors.textSecondary,
                            ),
                            onPressed: () {
                              prefs.backgroundPath = null;
                              prefs.save();
                            },
                          ),
                  ),
                  if (prefs.backgroundPath != null) ...[
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.file(
                        File(prefs.backgroundPath!),
                        height: 150,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const StatsShareSection(),
            const HiveMirrorSection(),
            const RemindersSection(),
            const WidgetSyncSection(),
            const FocusSection(),
            const LockSection(),
          ],
        ),
      ),
    );
  }
}
