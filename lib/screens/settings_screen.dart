// DALIN-V12: calm hub SettingsScreen routing to focused Notifications, Language, DataBackup, and Journeys sub-screens + optional health module toggles.
// DALIN-HOME-V11: added Google Sign-In account card with bottom-sheet sign-out confirmation (2026-12-19).
// DALIN-HOME-V10: removed December 2026 plan from About card, fixed activity dropdown overlap & CSV button clipping (2026-12-19).
// DALIN-HOME-V7: impeccable mobile settings — zero emojis, bottom-sheet confirmations, calm tokens & 48dp targets (2026-12-19).
import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../logic.dart';
import '../main.dart';
import '../models.dart';
import '../services/auth_service.dart';
import '../state/app_state.dart';
import '../streak/lock_gate.dart';
import '../streak/theme_prefs.dart';
import '../theme/app_theme.dart';
import 'data_backup_screen.dart';
import 'health_connect_screen.dart';
import 'language_screen.dart';
import 'notifications_screen.dart';
import 'welcome_screen.dart';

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
    final ar = state.language == 'ar';
    final journey = state.currentJourney;
    final modules = state.healthModules;
    final chevron =
        ar ? LucideIcons.chevronLeft : LucideIcons.chevronRight;

    Widget menuRow({
      required IconData icon,
      required String title,
      required String subtitle,
      String? badge,
      required VoidCallback onTap,
    }) {
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: DalinColors.limeSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Icon(icon, color: DalinColors.lime, size: 20),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: DalinColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: DalinColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (badge != null) ...[
                const SizedBox(width: 8),
                Text(
                  badge,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: DalinColors.textSecondary,
                  ),
                ),
              ],
              const SizedBox(width: 6),
              Icon(chevron, size: 18, color: DalinColors.textMuted),
            ],
          ),
        ),
      );
    }

    Widget moduleSwitch({
      required IconData icon,
      required String title,
      required String subtitle,
      required bool value,
      required ValueChanged<bool> onChanged,
    }) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
        child: Row(
          children: [
            Icon(icon, color: DalinColors.lime, size: 20),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: DalinColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: DalinColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Switch(value: value, onChanged: onChanged),
          ],
        ),
      );
    }

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 24),
      children: [
        Text(
          ar ? 'الإعدادات' : 'Settings',
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 26,
            color: DalinColors.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          ar
              ? 'خصص التطبيق والرحلة والنسخ الاحتياطي براحتك'
              : 'Customize your app, journey, and local backups',
          style: const TextStyle(
            fontSize: 13,
            color: DalinColors.textSecondary,
          ),
        ),
        const SizedBox(height: 16),

        // ---- 1. Primary Sub-screens Hub ----
        Builder(
          builder: (context) {
            final themePrefs = context.watch<ThemePrefs>();
            final t = AppTheme.tokens(context);
            final isDark = themePrefs.themeMode != ThemeMode.light;
            return Container(
              decoration: BoxDecoration(
                color: t.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: t.border),
              ),
              child: Column(
                children: [
                  moduleSwitch(
                    icon: isDark ? DalinIcons.darkMode : DalinIcons.lightMode,
                    title: ar ? 'الوضع الداكن AMOLED' : 'AMOLED Dark mode',
                    subtitle: ar
                        ? (isDark
                            ? 'أسود نقي (#000000) موفّر للبطارية'
                            : 'وضع فاتح دافئ (#FAF6F0)')
                        : (isDark
                            ? 'Pure black (#000000) for AMOLED screens'
                            : 'Warm cream light theme (#FAF6F0)'),
                    value: isDark,
                    onChanged: (v) => themePrefs.setThemeMode(
                      v ? ThemeMode.dark : ThemeMode.light,
                    ),
                  ),
                  Divider(height: 1, color: t.border),
                  menuRow(
                    icon: DalinIcons.bell,
                    title: ar ? 'الإشعارات' : 'Notifications',
                    subtitle: ar
                        ? 'تذكير الماء، الوجبات، وقت النوم والإنجازات'
                        : 'Water, meals, bedtime & achievements',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const NotificationsScreen(),
                      ),
                    ),
                  ),
                  Divider(height: 1, color: t.border),
                  menuRow(
                    icon: DalinIcons.user,
                    title: 'اللغة · Language',
                    subtitle: ar
                        ? 'العربية (RTL) / English'
                        : 'Arabic (RTL) / English',
                    badge: ar ? 'العربية' : 'English',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const LanguageScreen(),
                      ),
                    ),
                  ),
                  Divider(height: 1, color: t.border),
                  menuRow(
                    icon: DalinIcons.shopping,
                    title: ar ? 'بياناتك' : 'Your data',
                    subtitle: ar
                        ? 'نسخ احتياطي محلي، تصدير JSON/CSV واستعادة'
                        : 'Local backup, JSON/CSV export & restore',
                    badge: ar ? 'محلي' : 'Local',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const DataBackupScreen(),
                      ),
                    ),
                  ),
                  Divider(height: 1, color: t.border),
                  menuRow(
                    icon: DalinIcons.sync,
                    title: ar ? 'مزامنة الصحة' : 'Health sync',
                    subtitle: ar
                        ? 'الخطوات، النوم والوزن · Samsung Health وGoogle Fit'
                        : 'Steps, sleep & weight · Samsung Health & Google Fit',
                    badge: state.healthConnectAutoSync
                        ? (ar ? 'متصل' : 'Synced')
                        : null,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const HealthConnectScreen(),
                      ),
                    ),
                  ),
                  Divider(height: 1, color: t.border),
                  menuRow(
                    icon: DalinIcons.target,
                    title: ar ? 'رحلتك والأهداف' : 'Journeys & goals',
                    subtitle: ar
                        ? '${journey.name} · الهدف ${formatWeight(journey.targetWeight)} كجم (${state.journeys.length} رحلة)'
                        : '${journey.name} · Goal ${formatWeight(journey.targetWeight)} kg (${state.journeys.length})',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const JourneysManagerScreen(),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 16),

        // ---- 2. Optional Health Tracking Modules ----
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 4, bottom: 8),
          child: Text(
            ar ? 'المتابعة الصحية الإضافية (اختيارية)' : 'Optional health trackers',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: DalinColors.textPrimary,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: DalinColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: DalinColors.border),
          ),
          child: Column(
            children: [
              moduleSwitch(
                icon: LucideIcons.moon,
                title: ar ? 'متابعة النوم' : 'Sleep tracking',
                subtitle: ar
                    ? 'تظهر في الرئيسية لمتابعة آخر 7 ليالي'
                    : 'Shows on Home for last 7 nights',
                value: modules.sleepEnabled,
                onChanged: (v) => state.setHealthModule(sleepEnabled: v),
              ),
              const Divider(height: 1, color: DalinColors.border),
              moduleSwitch(
                icon: LucideIcons.heartPulse,
                title: ar ? 'ضغط الدم' : 'Blood pressure',
                subtitle: ar
                    ? 'متابعة بس، مش تشخيص — تظهر في التقدم'
                    : 'Tracking only, not diagnosis — in Progress',
                value: modules.bloodPressureEnabled,
                onChanged: (v) =>
                    state.setHealthModule(bloodPressureEnabled: v),
              ),
              const Divider(height: 1, color: DalinColors.border),
              moduleSwitch(
                icon: LucideIcons.clock,
                title: ar ? 'الصيام المتقطع' : 'Intermittent fasting',
                subtitle: ar
                    ? 'مؤقّت 16:8 / 14:10 / 18:6 يظهر في الرئيسية'
                    : '16:8 / 14:10 / 18:6 timer on Home',
                value: modules.fastingEnabled,
                onChanged: (v) => state.setHealthModule(fastingEnabled: v),
              ),
              const Divider(height: 1, color: DalinColors.border),
              moduleSwitch(
                icon: LucideIcons.droplet,
                title: ar ? 'سكر الدم' : 'Blood sugar',
                subtitle: ar
                    ? 'صايم وبعد الأكل — تظهر في التقدم'
                    : 'Fasting & post-meal — in Progress',
                value: modules.bloodSugarEnabled,
                onChanged: (v) => state.setHealthModule(bloodSugarEnabled: v),
              ),
            ],
          ),
        ),

        // ---- 2b. Biometric Privacy Lock ----
        const LockSection(),
        const SizedBox(height: 16),

        // ---- 3. Optional Google Account Card ----
        const _GoogleAccountCard(),
        const SizedBox(height: 16),

        // ---- 4. About Dalin ----
        Container(
          decoration: BoxDecoration(
            color: DalinColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: DalinColors.border),
          ),
          child: Column(
            children: [
              ListTile(
                contentPadding:
                    const EdgeInsetsDirectional.fromSTEB(16, 10, 16, 6),
                leading: ClipOval(
                  child: Image.asset(
                    'assets/images/dalin_logo.jpg',
                    width: 42,
                    height: 42,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => const Icon(
                      LucideIcons.dumbbell,
                      color: DalinColors.lime,
                    ),
                  ),
                ),
                title: Text(
                  ar ? 'عن دالين' : 'About Dalin',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: DalinColors.textPrimary,
                  ),
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: Text(
                    ar
                        ? 'دالين — رفيق رحلة الوزن والتغذية الاقتصادية. بياناتك كلها محفوظة على جهازك ببساطة وخصوصية.'
                        : 'Dalin — your calm weight & budget nutrition companion. Your data stays private on your device.',
                    style: const TextStyle(
                      fontSize: 13,
                      height: 1.45,
                      color: DalinColors.textSecondary,
                    ),
                  ),
                ),
              ),
              const Divider(height: 1, color: DalinColors.border),
              ListTile(
                contentPadding:
                    const EdgeInsetsDirectional.fromSTEB(16, 2, 16, 2),
                leading: const Icon(
                  LucideIcons.footprints,
                  color: DalinColors.lime,
                  size: 18,
                ),
                title: Text(
                  ar ? 'عرض شاشة البداية مرة تانية' : 'View welcome screen',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: DalinColors.textPrimary,
                  ),
                ),
                trailing: Icon(chevron, size: 18, color: DalinColors.textMuted),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (ctx) => WelcomeScreen(
                      onFinished: () => Navigator.of(ctx).pop(),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Dedicated sub-screen for editing the active journey, managing multiple journeys, and resetting data.
class JourneysManagerScreen extends StatelessWidget {
  const JourneysManagerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final s = state.strings;
    final ar = state.language == 'ar';
    final journey = state.currentJourney;

    return Scaffold(
      backgroundColor: DalinColors.bg,
      appBar: AppBar(
        title: Text(ar ? 'رحلتك والأهداف' : 'Journeys & goals'),
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 24),
        children: [
          _JourneySettingsForm(
            key: ValueKey('settings-${journey.id}'),
            journey: journey,
          ),
          const SizedBox(height: 20),
          Text(
            ar ? 'كل رحلاتك' : 'All journeys',
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 18,
              color: DalinColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            ar
                ? 'كل رحلة منفصلة بقياساتها ويومياتها، وبدء رحلة جديدة مش بيمسح اللي فات.'
                : s.t('newJourneyHint'),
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
                    '${ar ? 'الهدف' : 'Goal'}: ${formatWeight(j.targetWeight)} ${s.t('kg')} • '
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
          const SizedBox(height: 10),
          const _NewJourneyForm(),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: DalinColors.dangerSoft,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: DalinColors.danger.withValues(alpha: 0.35),
              ),
            ),
            child: ListTile(
              contentPadding:
                  const EdgeInsetsDirectional.fromSTEB(16, 4, 16, 4),
              leading: const Icon(
                Icons.restart_alt,
                color: DalinColors.danger,
              ),
              title: Text(
                ar ? 'إعادة ضبط الرحلة الحالية' : s.t('resetJourney'),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: DalinColors.danger,
                ),
              ),
              onTap: () async {
                final confirmed = await _showConfirmBottomSheet(
                  context,
                  title: ar ? 'إعادة ضبط الرحلة؟' : s.t('resetJourney'),
                  message: ar
                      ? 'كل السجلات الجديدة في الرحلة دي هتتمسح وترجع لنقطة البداية. متأكد؟'
                      : s.t('resetConfirm'),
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
        ],
      ),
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
            initialValue: _activity,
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
            initialValue: _activity,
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
              icon: const Icon(LucideIcons.plus,
                  color: DalinColors.lime, size: 18),
              label: Text(s.t('startNewJourney')),
            ),
          ),
        ],
      ),
    );
  }
}

/// Optional Google Sign-In account card in Settings.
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
                              Row(
                                children: [
                                  Text(
                                    ar ? 'حساب جوجل' : 'Google account',
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: DalinColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: DalinColors.surfaceElevated,
                                      borderRadius: BorderRadius.circular(99),
                                    ),
                                    child: Text(
                                      ar ? 'اختياري' : 'Optional',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: DalinColors.textSecondary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                ar
                                    ? 'بياناتك شغالة محلياً من غير حساب — وتقدر تربط جوجل لصورتك واسمك بس'
                                    : 'Your data stays local — link Google only if you want your photo & name',
                                style: const TextStyle(
                                  fontSize: 12,
                                  height: 1.4,
                                  color: DalinColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton(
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
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: DalinColors.lime,
                              ),
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  LucideIcons.logIn,
                                  size: 17,
                                  color: DalinColors.lime,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  ar
                                      ? 'ربط حساب جوجل (اختياري)'
                                      : 'Link Google account (optional)',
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
                                    ? 'بيانات رحلتك هتفضل محفوظة على جهازك وتقدر ترجع تسجل تاني في أي وقت.'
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
