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
import '../services/health_connect_service.dart';
import '../state/app_state.dart';
import '../streak/lock_gate.dart';
import '../streak/theme_prefs.dart';
import '../theme/app_theme.dart';
import '../widgets/dalin_ui.dart';
import '../widgets/latest_version_card.dart';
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
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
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
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: DalinColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: TextStyle(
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
                    destructive ? DalinColors.danger : DalinColors.emerald,
                foregroundColor:
                    destructive ? Colors.white : DalinColors.onEmerald,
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
    DalinColors.sync(context);
    final state = AppStateScope.of(context);
    final t = AppTheme.tokens(context);
    final ar = state.language == 'ar';
    final journey = state.currentJourney;
    final modules = state.healthModules;
    final chevron =
        ar ? LucideIcons.chevronLeft : LucideIcons.chevronRight;

    Widget sectionLabel(String text) => Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(8, 20, 8, 10),
          child: Text(
            text,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: t.textPrimary,
            ),
          ),
        );

    Widget insetDivider() => Divider(
          height: t.isDark ? 1.5 : 1.0,
          thickness: t.isDark ? 1.5 : 1.0,
          indent: 20,
          endIndent: 20,
          color: t.border,
        );

    Widget settingsCard({required List<Widget> children}) => Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: t.surface,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: t.border,
              width: t.isDark ? 1.5 : 1.0,
            ),
          ),
          child: Column(children: children),
        );

    Widget menuRow({
      required IconData icon,
      required String title,
      required String subtitle,
      String? badge,
      String? statusLabel,
      IconData? trailingIcon,
      required VoidCallback onTap,
    }) {
      return InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 18),
          child: Row(
            children: [
              DalinCircleIcon(icon: icon, size: 48, iconSize: 22),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: t.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.35,
                        color: t.textSecondary,
                      ),
                    ),
                    if (statusLabel != null) ...[
                      const SizedBox(height: 6),
                      DalinStatusDot(label: statusLabel),
                    ],
                  ],
                ),
              ),
              if (badge != null) ...[
                const SizedBox(width: 8),
                Text(
                  badge,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: t.textSecondary,
                  ),
                ),
              ],
              const SizedBox(width: 6),
              Icon(
                trailingIcon ?? chevron,
                size: 20,
                color: t.isDark ? t.textPrimary : t.textMuted,
              ),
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
      return InkWell(
        onTap: () => onChanged(!value),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 18),
          child: Row(
            children: [
              DalinCircleIcon(icon: icon, size: 48, iconSize: 22),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: t.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.35,
                        color: t.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              DalinPillSwitch(value: value, onChanged: onChanged),
            ],
          ),
        ),
      );
    }

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 16, 32),
      children: [
        // ---- Header with Gold Gear Circle Badge ----
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(4, 4, 4, 8),
          child: Row(
            children: [
              DalinCircleIcon(
                icon: LucideIcons.settings,
                size: 58,
                iconSize: 28,
                backgroundColor: t.isDark
                    ? AppPalette.darkSurfaceElevated
                    : const Color(0xFFFEF3C7),
                iconColor:
                    t.isDark ? AppPalette.gold : const Color(0xFFB45309),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ar ? 'الإعدادات' : 'Settings',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 26,
                        height: 1.15,
                        color: t.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      ar
                          ? 'خصص التطبيق والرحلة والنسخ الاحتياطي براحتك'
                          : 'Customize your app, journey, and local backups',
                      style: TextStyle(
                        fontSize: 13,
                        color: t.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // ---- 1. Primary Sub-screens Hub ----
        sectionLabel(ar ? 'المظهر والتخصيص' : 'Appearance & preferences'),
        Builder(
          builder: (context) {
            final themePrefs = context.watch<ThemePrefs>();
            final isDark = themePrefs.themeMode != ThemeMode.light;
            return settingsCard(
              children: [
                moduleSwitch(
                  icon: isDark ? DalinIcons.darkMode : DalinIcons.lightMode,
                  title: ar ? 'الوضع الداكن (Deep Teal)' : 'Deep Teal Dark mode',
                  subtitle: ar
                      ? (isDark
                          ? 'أزرق بترولي داكن (#0A1A1F) وأخضر مريح للعين'
                          : 'وضع فاتح بيج دافئ (#FAF7F2)')
                      : (isDark
                          ? 'Deep ocean teal (#0A1A1F) & soft green'
                          : 'Warm beige light theme (#FAF7F2)'),
                  value: isDark,
                  onChanged: (v) => themePrefs.setThemeMode(
                    v ? ThemeMode.dark : ThemeMode.light,
                  ),
                ),
                insetDivider(),
                menuRow(
                  icon: DalinIcons.bell,
                  title: ar ? 'الإشعارات والتذكيرات' : 'Notifications',
                  subtitle: ar
                      ? 'تذكير الماء، الوجبات، وقت النوم والإنجازات'
                      : 'Water, meals, bedtime & achievements',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const NotificationsScreen(),
                    ),
                  ),
                ),
                insetDivider(),
                menuRow(
                  icon: Icons.language_rounded,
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
                insetDivider(),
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
                insetDivider(),
                menuRow(
                  icon: DalinIcons.sync,
                  title: ar ? 'مزامنة الصحة' : 'Health sync',
                  subtitle: HealthConnectService.instance.isIOS
                      ? (ar
                          ? 'الخطوات، النوم والوزن · صحة آبل (Apple Health)'
                          : 'Steps, sleep & weight · Apple Health')
                      : (ar
                          ? 'الخطوات، النوم والوزن · Samsung Health وGoogle Fit'
                          : 'Steps, sleep & weight · Samsung Health & Google Fit'),
                  statusLabel: state.healthConnectAutoSync
                      ? (ar ? 'متصل' : 'Connected')
                      : null,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const HealthConnectScreen(),
                    ),
                  ),
                ),
                insetDivider(),
                menuRow(
                  icon: Icons.edit_outlined,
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
            );
          },
        ),

        // ---- 2. Optional Health Tracking Modules ----
        sectionLabel(
          ar ? 'المتابعة الصحية الإضافية (اختيارية)' : 'Optional health trackers',
        ),
        settingsCard(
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
            insetDivider(),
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
            insetDivider(),
            moduleSwitch(
              icon: LucideIcons.clock,
              title: ar ? 'الصيام المتقطع' : 'Intermittent fasting',
              subtitle: ar
                  ? 'مؤقّت 16:8 / 14:10 / 18:6 يظهر في الرئيسية'
                  : '16:8 / 14:10 / 18:6 timer on Home',
              value: modules.fastingEnabled,
              onChanged: (v) => state.setHealthModule(fastingEnabled: v),
            ),
            insetDivider(),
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

        // ---- 2b. Biometric Privacy Lock ----
        sectionLabel(ar ? 'الخصوصية والحساب' : 'Privacy & account'),
        const LockSection(),
        const SizedBox(height: 14),

        // ---- 3. Optional Google Account Card ----
        const _GoogleAccountCard(),

        // ---- 3b. Latest Version & Updates Card ----
        sectionLabel(ar ? 'الإصدار والتحديثات' : 'Version & updates'),
        const LatestVersionCard(),

        // ---- 4. About Dalin ----
        sectionLabel(ar ? 'عن Dalin' : 'About Dalin'),
        settingsCard(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              child: Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0FDF4),
                      shape: BoxShape.circle,
                      border: Border.all(color: t.border),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Image.asset(
                      'assets/images/dalin_logo.jpg',
                      width: 50,
                      height: 50,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          const DalinCircleIcon(
                        icon: LucideIcons.dumbbell,
                        size: 50,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Dalin',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: t.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          ar
                              ? 'رفيق رحلة الوزن والتغذية الاقتصادية. بياناتك كلها محفوظة على جهازك ببساطة وخصوصية.'
                              : 'Your calm weight & budget nutrition companion. Your data stays private on your device.',
                          style: TextStyle(
                            fontSize: 13,
                            height: 1.4,
                            color: t.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            insetDivider(),
            menuRow(
              icon: LucideIcons.footprints,
              title: ar ? 'عرض شاشة البداية مرة تانية' : 'View welcome screen',
              subtitle: ar
                  ? 'افتح جولة الترحيب السريعة في أي وقت'
                  : 'Reopen the quick welcome tour anytime',
              trailingIcon: Icons.open_in_new_rounded,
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
      ],
    );
  }
}

/// Dedicated sub-screen for editing the active journey, managing multiple journeys, and resetting data.
class JourneysManagerScreen extends StatelessWidget {
  const JourneysManagerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    DalinColors.sync(context);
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
            style: TextStyle(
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
            style: TextStyle(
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
                  style: TextStyle(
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
                    style: TextStyle(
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
                        style: TextStyle(color: DalinColors.danger),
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
              leading: Icon(
                Icons.restart_alt,
                color: DalinColors.danger,
              ),
              title: Text(
                ar ? 'إعادة ضبط الرحلة الحالية' : s.t('resetJourney'),
                style: TextStyle(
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
    DalinColors.sync(context);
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
                final target = parseLocalizedDouble(_targetController.text);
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
    DalinColors.sync(context);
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
            style: TextStyle(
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
                suffixIcon: Icon(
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
                    parseLocalizedDouble(_startWeightController.text);
                final target = parseLocalizedDouble(_targetController.text);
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
              icon: Icon(LucideIcons.plus,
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
    DalinColors.sync(context);
    final state = AppStateScope.of(context);
    final ar = state.language == 'ar';
    final auth = AuthService.instance;

    return ListenableBuilder(
      listenable: auth,
      builder: (context, _) {
        final user = auth.user;
        final busy = auth.isBusy;

        final t = AppTheme.tokens(context);
        return Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: t.surface,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: t.border,
              width: t.isDark ? 1.5 : 1.0,
            ),
          ),
          child: user == null
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: t.isDark
                                ? AppPalette.darkSurfaceElevated
                                : AppPalette.emeraldSoftLight,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'G',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: t.emerald,
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    ar ? 'حساب جوجل' : 'Google account',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: t.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: t.surfaceElevated,
                                      borderRadius: BorderRadius.circular(99),
                                    ),
                                    child: Text(
                                      ar ? 'اختياري' : 'Optional',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: t.textSecondary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 3),
                              Text(
                                ar
                                    ? 'بياناتك شغالة محلياً من غير حساب — وتقدر تربط جوجل لصورتك واسمك بس'
                                    : 'Your data stays local — link Google only if you want your photo & name',
                                style: TextStyle(
                                  fontSize: 13,
                                  height: 1.4,
                                  color: t.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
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
                          ? SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: t.emerald,
                              ),
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  LucideIcons.logIn,
                                  size: 17,
                                  color: t.emerald,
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
                            color: t.surfaceElevated,
                            shape: BoxShape.circle,
                            border: Border.all(color: t.border),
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
                                    style: TextStyle(
                                      color: t.emerald,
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
                                  style: TextStyle(
                                    color: t.emerald,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user.displayName?.trim().isNotEmpty == true
                                    ? user.displayName!.trim()
                                    : (ar ? 'حساب جوجل' : 'Google user'),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: t.textPrimary,
                                ),
                              ),
                              if (user.email != null &&
                                  user.email!.isNotEmpty) ...[
                                const SizedBox(height: 2),
                                Text(
                                  user.email!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: t.textSecondary,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 6),
                              DalinStatusDot(
                                label: ar ? 'متصل' : 'Connected',
                              ),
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
