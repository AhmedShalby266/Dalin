// DALIN-HOME-V11: added Google Sign-In account card with bottom-sheet sign-out confirmation (2026-12-19).
// DALIN-HOME-V10: removed December 2026 plan from About card, fixed activity dropdown overlap & CSV button clipping (2026-12-19).
// DALIN-HOME-V7: impeccable mobile settings — zero emojis, bottom-sheet confirmations, calm tokens & 48dp targets (2026-12-19).
// DALIN-HOME-V6: shipped with calm home design pack (2026-12-19).
import 'dart:io';
import 'dart:ui' show FontFeature;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:share_plus/share_plus.dart';

import '../logic.dart';
import '../main.dart';
import '../models.dart';
import '../services/auth_service.dart';
import '../state/app_state.dart';

const _settingsTabular = [FontFeature.tabularFigures()];

Future<bool?> _showConfirmBottomSheet(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  required String cancelLabel,
  bool destructive = false,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    backgroundColor: DalinColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetContext) => SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(20, 12, 20, 20),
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
            const SizedBox(height: 20),
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: DalinColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: const TextStyle(
                fontSize: 14,
                height: 1.55,
                color: DalinColors.textSecondary,
              ),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () => Navigator.pop(sheetContext, true),
              style: FilledButton.styleFrom(
                backgroundColor:
                    destructive ? DalinColors.danger : DalinColors.lime,
                foregroundColor:
                    destructive ? Colors.white : DalinColors.onLime,
                minimumSize: const Size.fromHeight(48),
              ),
              child: Text(confirmLabel),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () => Navigator.pop(sheetContext, false),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
              child: Text(cancelLabel),
            ),
          ],
        ),
      ),
    ),
  );
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final s = state.strings;
    final journey = state.currentJourney;

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 24),
      children: [
        Text(
          s.t('settingsTitle'),
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 22,
            color: DalinColors.textPrimary,
          ),
        ),
        const SizedBox(height: 14),

        // ---- 0. Google Account ----
        const _GoogleAccountCard(),
        const SizedBox(height: 14),

        // ---- 1. Current journey settings ----
        _JourneySettingsForm(
          key: ValueKey('settings-${journey.id}'),
          journey: journey,
        ),
        const SizedBox(height: 14),

        // ---- 2. Language ----
        Container(
          decoration: BoxDecoration(
            color: DalinColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: DalinColors.border),
          ),
          child: ListTile(
            contentPadding: const EdgeInsetsDirectional.fromSTEB(16, 4, 12, 4),
            leading: const Icon(
              Icons.language,
              color: DalinColors.textSecondary,
            ),
            title: Text(
              s.t('language'),
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: DalinColors.textPrimary,
              ),
            ),
            trailing: TextButton(
              onPressed: () => state.toggleLanguage(),
              child: Text(
                state.language == 'ar' ? 'English' : 'العربية',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),

        // ---- 3. All journeys ----
        Text(
          s.t('allJourneys'),
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 18,
            color: DalinColors.textPrimary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          s.t('newJourneyHint'),
          style: const TextStyle(
            fontSize: 13,
            color: DalinColors.textSecondary,
          ),
        ),
        const SizedBox(height: 10),
        ...state.journeys.map((j) {
          final p = journeyProgress(
            startWeight: j.startWeight,
            currentWeight: j.currentWeight,
            targetWeight: j.targetWeight,
          );
          final selected = j.id == journey.id;

          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: selected ? DalinColors.limeSoft : DalinColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: selected ? DalinColors.lime : DalinColors.border,
              ),
            ),
            child: ListTile(
              contentPadding:
                  const EdgeInsetsDirectional.fromSTEB(16, 6, 8, 6),
              title: Text(
                '${j.name} • ${formatWeight(j.currentWeight)} ${s.t('kg')}',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                  color: DalinColors.textPrimary,
                  fontFeatures: _settingsTabular,
                ),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  '${j.isCompleted ? s.t('completed') : s.t('active')} • '
                  '${s.t('targetWeight')}: ${formatWeight(j.targetWeight)} ${s.t('kg')} • '
                  '${p.percent.toStringAsFixed(0)}%',
                  style: const TextStyle(
                    fontSize: 13,
                    color: DalinColors.textSecondary,
                    fontFeatures: _settingsTabular,
                  ),
                ),
              ),
              trailing: PopupMenuButton<String>(
                iconColor: DalinColors.textSecondary,
                onSelected: (value) async {
                  if (value == 'open') {
                    await state.selectJourney(j.id);
                  } else if (value == 'complete') {
                    await state.completeJourney(j.id);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(s.t('journeyCompleted'))),
                      );
                    }
                  } else if (value == 'reopen') {
                    await state.reopenJourney(j.id);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(s.t('journeyReopened'))),
                      );
                    }
                  } else if (value == 'delete') {
                    final confirmed = await _showConfirmBottomSheet(
                      context,
                      title: s.t('confirmDelete'),
                      message: j.name,
                      confirmLabel: s.t('delete'),
                      cancelLabel: s.t('cancel'),
                      destructive: true,
                    );
                    if (confirmed == true) {
                      final ok = await state.deleteJourney(j.id);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              ok
                                  ? s.t('journeyDeleted')
                                  : s.t('cannotDeleteLast'),
                            ),
                          ),
                        );
                      }
                    }
                  }
                },
                itemBuilder: (ctx) => [
                  PopupMenuItem(
                    value: 'open',
                    child: Text(s.t('selectJourney')),
                  ),
                  if (!j.isCompleted)
                    PopupMenuItem(
                      value: 'complete',
                      child: Text(s.t('completeJourney')),
                    ),
                  if (j.isCompleted)
                    PopupMenuItem(
                      value: 'reopen',
                      child: Text(s.t('reopenJourney')),
                    ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Text(
                      s.t('deleteJourney'),
                      style: const TextStyle(color: DalinColors.danger),
                    ),
                  ),
                ],
              ),
              onTap: () => state.selectJourney(j.id),
            ),
          );
        }),

        // ---- 4. Start new journey ----
        const SizedBox(height: 10),
        const _NewJourneyForm(),
        const SizedBox(height: 16),

        // ---- 5. Backup: export / import ----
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
                s.t('backup'),
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                  color: DalinColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                s.t('backupHint'),
                style: const TextStyle(
                  fontSize: 13,
                  color: DalinColors.textSecondary,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final file = File(
                          '${Directory.systemTemp.path}/dalin-${journey.id}.json',
                        );
                        await file.writeAsString(
                          state.exportJourneyJson(journey.id),
                        );
                        await Share.shareXFiles(
                          [XFile(file.path)],
                          subject: 'Dalin backup',
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 12,
                        ),
                      ),
                      icon: const Icon(Icons.download, size: 18),
                      label: Text(
                        state.language == 'ar' ? 'تصدير JSON' : 'Export JSON',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final file = File(
                          '${Directory.systemTemp.path}/dalin-${journey.id}.csv',
                        );
                        await file.writeAsString(
                          state.exportJourneyCsv(journey.id),
                        );
                        await Share.shareXFiles(
                          [XFile(file.path)],
                          subject: 'Dalin backup',
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 12,
                        ),
                      ),
                      icon: const Icon(Icons.table_chart, size: 18),
                      label: Text(
                        state.language == 'ar' ? 'تصدير CSV' : 'Export CSV',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () async {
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
                    final ok = text != null &&
                        await state.importJourneyJson(
                          journey.id,
                          text,
                        );
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            ok ? s.t('importSuccess') : s.t('importFailed'),
                          ),
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.upload, size: 18),
                  label: Text(s.t('importJson')),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // ---- 6. Reset journey ----
        Container(
          decoration: BoxDecoration(
            color: DalinColors.dangerSoft,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: DalinColors.danger.withOpacity(0.35)),
          ),
          child: ListTile(
            contentPadding: const EdgeInsetsDirectional.fromSTEB(16, 4, 16, 4),
            leading: const Icon(
              Icons.restart_alt,
              color: DalinColors.danger,
            ),
            title: Text(
              s.t('resetJourney'),
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: DalinColors.danger,
              ),
            ),
            onTap: () async {
              final confirmed = await _showConfirmBottomSheet(
                context,
                title: s.t('resetJourney'),
                message: s.t('resetConfirm'),
                confirmLabel: s.t('confirm'),
                cancelLabel: s.t('cancel'),
                destructive: true,
              );
              if (confirmed == true) {
                await state.resetJourney(journey.id);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(s.t('resetDone'))),
                  );
                }
              }
            },
          ),
        ),
        const SizedBox(height: 14),

        // ---- 7. About ----
        Container(
          decoration: BoxDecoration(
            color: DalinColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: DalinColors.border),
          ),
          child: ListTile(
            contentPadding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 8),
            leading: ClipOval(
              child: Image.asset(
                'assets/images/dalin_logo.jpg',
                width: 40,
                height: 40,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => const Icon(
                  LucideIcons.dumbbell,
                  color: DalinColors.lime,
                ),
              ),
            ),
            title: Text(
              s.t('aboutTitle'),
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: DalinColors.textPrimary,
              ),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                state.language == 'ar'
                    ? 'دالين — متابع التغذية الاقتصادي. ببروتين كافٍ ودهون طبيعية وكارب طبيعي، بأرخص المصادر المتاحة.'
                    : 'Dalin — budget-friendly nutrition tracker with enough protein, natural fats, and natural carbs from the most affordable sources.',
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.45,
                  color: DalinColors.textSecondary,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Settings form for the currently selected journey.
class _JourneySettingsForm extends StatefulWidget {
  const _JourneySettingsForm({super.key, required this.journey});
  final Journey journey;

  @override
  State<_JourneySettingsForm> createState() => _JourneySettingsFormState();
}

class _JourneySettingsFormState extends State<_JourneySettingsForm> {
  static const _validActivities = {'light', 'moderate', 'high'};

  late final TextEditingController _nameController;
  late final TextEditingController _targetController;
  late String _activity;

  String _safeActivity(String value) =>
      _validActivities.contains(value) ? value : 'moderate';

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.journey.name);
    _targetController = TextEditingController(
      text: formatWeight(widget.journey.targetWeight),
    );
    _activity = _safeActivity(widget.journey.activity);
  }

  @override
  void didUpdateWidget(covariant _JourneySettingsForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.journey != widget.journey) {
      _nameController.text = widget.journey.name;
      _targetController.text = formatWeight(widget.journey.targetWeight);
      _activity = _safeActivity(widget.journey.activity);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _targetController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final s = state.strings;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: DalinColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: DalinColors.border),
      ),
      child: Column(
        children: [
          TextField(
            controller: _nameController,
            decoration: InputDecoration(
              labelText: s.t('journeyName'),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _targetController,
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
            ),
            style: const TextStyle(
              fontSize: 15,
              fontFeatures: _settingsTabular,
            ),
            decoration: InputDecoration(
              labelText: s.t('targetWeight'),
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: _activity,
            isExpanded: true,
            dropdownColor: DalinColors.surfaceElevated,
            decoration: InputDecoration(
              labelText: s.t('activity'),
            ),
            items: const ['light', 'moderate', 'high']
                .map(
                  (code) => DropdownMenuItem(
                    value: code,
                    child: Text(
                      s.activityLabel(code),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                )
                .toList(),
            onChanged: (v) => setState(() => _activity = v ?? 'moderate'),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () async {
                final target = double.tryParse(_targetController.text.trim());
                if (target == null ||
                    !target.isFinite ||
                    target < 40 ||
                    target > 250) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(s.t('invalidNumber'))),
                  );
                  return;
                }
                await state.updateJourneySettings(
                  journeyId: widget.journey.id,
                  name: _nameController.text.trim().isEmpty
                      ? widget.journey.name
                      : _nameController.text.trim(),
                  targetWeight: target,
                  activity: _activity,
                );
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(s.t('settingsSaved'))),
                  );
                }
              },
              child: Text(s.t('saveChanges')),
            ),
          ),
        ],
      ),
    );
  }
}

/// Form to start a brand-new, independent journey.
class _NewJourneyForm extends StatefulWidget {
  const _NewJourneyForm();

  @override
  State<_NewJourneyForm> createState() => _NewJourneyFormState();
}

class _NewJourneyFormState extends State<_NewJourneyForm> {
  final _nameController = TextEditingController();
  final _startWeightController = TextEditingController();
  final _targetController = TextEditingController();
  String _startDate = dateKey(DateTime.now());
  String _activity = 'moderate';

  @override
  void dispose() {
    _nameController.dispose();
    _startWeightController.dispose();
    _targetController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final s = state.strings;
    return Container(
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
            s.t('startNewJourney'),
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 16,
              color: DalinColors.textPrimary,
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _nameController,
            decoration: InputDecoration(
              labelText: s.t('journeyName'),
              hintText: s.t('enterName'),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _startWeightController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  style: const TextStyle(
                    fontSize: 15,
                    fontFeatures: _settingsTabular,
                  ),
                  decoration: InputDecoration(
                    labelText: s.t('startWeight'),
                    hintText: '90',
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _targetController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  style: const TextStyle(
                    fontSize: 15,
                    fontFeatures: _settingsTabular,
                  ),
                  decoration: InputDecoration(
                    labelText: s.t('targetWeight'),
                    hintText: '78',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () async {
              final firstDate = DateTime(2026, 1, 1);
              final lastDate = DateTime(2030, 12, 31);
              final rawDate = DateTime.tryParse(_startDate) ?? DateTime.now();
              final initialDate = rawDate.isBefore(firstDate)
                  ? firstDate
                  : (rawDate.isAfter(lastDate) ? lastDate : rawDate);
              final picked = await showDatePicker(
                context: context,
                initialDate: initialDate,
                firstDate: firstDate,
                lastDate: lastDate,
              );
              if (picked != null && mounted) {
                setState(() => _startDate = dateKey(picked));
              }
            },
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: s.t('startDate'),
                suffixIcon: const Icon(
                  LucideIcons.calendar,
                  size: 18,
                  color: DalinColors.textSecondary,
                ),
              ),
              child: Text(
                _startDate,
                style: const TextStyle(
                  fontSize: 14,
                  fontFeatures: _settingsTabular,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: _activity,
            isExpanded: true,
            dropdownColor: DalinColors.surfaceElevated,
            decoration: InputDecoration(
              labelText: s.t('activity'),
            ),
            items: const ['light', 'moderate', 'high']
                .map(
                  (code) => DropdownMenuItem(
                    value: code,
                    child: Text(
                      s.activityLabel(code),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                )
                .toList(),
            onChanged: (v) => setState(() => _activity = v ?? 'moderate'),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () async {
                final name = _nameController.text.trim();
                final startWeight =
                    double.tryParse(_startWeightController.text.trim());
                final target = double.tryParse(_targetController.text.trim());
                if (name.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(s.t('enterName'))),
                  );
                  return;
                }
                if (startWeight == null ||
                    !startWeight.isFinite ||
                    startWeight < 40 ||
                    startWeight > 250 ||
                    target == null ||
                    !target.isFinite ||
                    target < 40 ||
                    target > 250) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(s.t('invalidNumber'))),
                  );
                  return;
                }
                await state.createJourney(
                  name: name,
                  startWeight: startWeight,
                  startDate: _startDate,
                  targetWeight: target,
                  activity: _activity,
                );
                if (!mounted) return;
                _nameController.clear();
                _startWeightController.clear();
                _targetController.clear();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(s.t('journeyCreated'))),
                  );
                }
              },
              icon: const Icon(LucideIcons.plus, color: DalinColors.lime, size: 18),
              label: Text(s.t('startNewJourney')),
            ),
          ),
        ],
      ),
    );
  }
}
/// Calm Google Sign-In account card at the top of the Account tab.
class _GoogleAccountCard extends StatelessWidget {
  const _GoogleAccountCard();

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final ar = state.language == 'ar';
    final auth = AuthService.instance;

    return ListenableBuilder(
      listenable: auth,
      builder: (context, _) {
        final user = auth.user;
        final busy = auth.isBusy;

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: DalinColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: DalinColors.border),
          ),
          child: user == null
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: DalinColors.surfaceElevated,
                            shape: BoxShape.circle,
                            border: Border.all(color: DalinColors.border),
                          ),
                          alignment: Alignment.center,
                          child: const Text(
                            'G',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: DalinColors.lime,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                ar ? 'حساب جوجل' : 'Google account',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: DalinColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                ar
                                    ? 'سجّل الدخول لربط اسمك وصورتك الشخصية في التطبيق'
                                    : 'Sign in to link your name and profile photo',
                                style: const TextStyle(
                                  fontSize: 13,
                                  height: 1.4,
                                  color: DalinColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    FilledButton(
                      onPressed: busy
                          ? null
                          : () async {
                              final err = await auth.signInWithGoogle(ar: ar);
                              if (!context.mounted) return;
                              if (err != null) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(err)),
                                );
                              } else if (auth.isSignedIn) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      ar
                                          ? 'تم تسجيل الدخول بنجاح'
                                          : 'Signed in with Google',
                                    ),
                                  ),
                                );
                              }
                            },
                      child: busy
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                color: DalinColors.onLime,
                              ),
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(LucideIcons.logIn, size: 18),
                                const SizedBox(width: 8),
                                Text(
                                  ar
                                      ? 'تسجيل الدخول بحساب جوجل'
                                      : 'Sign in with Google',
                                ),
                              ],
                            ),
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: DalinColors.surfaceElevated,
                            shape: BoxShape.circle,
                            border: Border.all(color: DalinColors.border),
                          ),
                          clipBehavior: Clip.antiAlias,
                          alignment: Alignment.center,
                          child: user.photoURL != null &&
                                  user.photoURL!.isNotEmpty
                              ? Image.network(
                                  user.photoURL!,
                                  width: 48,
                                  height: 48,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Text(
                                    (user.displayName?.trim().isNotEmpty ??
                                            false)
                                        ? user.displayName!
                                            .trim()
                                            .characters
                                            .first
                                        : 'G',
                                    style: const TextStyle(
                                      color: DalinColors.lime,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                )
                              : Text(
                                  (user.displayName?.trim().isNotEmpty ?? false)
                                      ? user.displayName!
                                          .trim()
                                          .characters
                                          .first
                                      : 'G',
                                  style: const TextStyle(
                                    color: DalinColors.lime,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      user.displayName?.trim().isNotEmpty ==
                                              true
                                          ? user.displayName!.trim()
                                          : (ar ? 'حساب جوجل' : 'Google user'),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                        color: DalinColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: DalinColors.limeSoft,
                                      borderRadius: BorderRadius.circular(99),
                                    ),
                                    child: Text(
                                      ar ? 'متصل' : 'Connected',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: DalinColors.lime,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              if (user.email != null &&
                                  user.email!.isNotEmpty) ...[
                                const SizedBox(height: 2),
                                Text(
                                  user.email!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: DalinColors.textSecondary,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    OutlinedButton.icon(
                      onPressed: busy
                          ? null
                          : () async {
                              final confirmed = await _showConfirmBottomSheet(
                                context,
                                title: ar ? 'تسجيل الخروج؟' : 'Sign out?',
                                message: ar
                                    ? 'ستظل بيانات رحلتك محفوظة على جهازك ويمكنك تسجيل الدخول مرة أخرى في أي وقت.'
                                    : 'Your local journey data stays on this device and you can sign back in anytime.',
                                confirmLabel: ar ? 'تسجيل الخروج' : 'Sign out',
                                cancelLabel: ar ? 'إلغاء' : 'Cancel',
                                destructive: true,
                              );
                              if (confirmed == true) {
                                await auth.signOut();
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        ar
                                            ? 'تم تسجيل الخروج'
                                            : 'Signed out',
                                      ),
                                    ),
                                  );
                                }
                              }
                            },
                      icon: const Icon(LucideIcons.logOut, size: 17),
                      label: Text(ar ? 'تسجيل الخروج' : 'Sign out'),
                    ),
                  ],
                ),
        );
      },
    );
  }
}
