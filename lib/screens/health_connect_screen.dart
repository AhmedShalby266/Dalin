import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../logic.dart';
import '../main.dart';
import '../services/health_connect_service.dart';
import '../state/app_state.dart';
import '../widgets/dalin_ui.dart';

class HealthConnectScreen extends StatefulWidget {
  const HealthConnectScreen({super.key});

  @override
  State<HealthConnectScreen> createState() => _HealthConnectScreenState();
}

class _HealthConnectScreenState extends State<HealthConnectScreen> {
  static const _tabular = [FontFeature.tabularFigures()];

  HealthConnectStatus? _status;
  bool _loading = true;
  bool _syncing = false;

  @override
  void initState() {
    super.initState();
    _refreshStatus();
  }

  Future<void> _refreshStatus() async {
    setState(() => _loading = true);
    final status = await HealthConnectService.instance.getStatus();
    if (!mounted) return;
    setState(() {
      _status = status;
      _loading = false;
    });
  }

  Future<void> _connectAndSync(BuildContext context) async {
    final state = AppStateScope.of(context);
    final ar = state.language == 'ar';

    if (_status?.needsInstall == true) {
      await HealthConnectService.instance.installHealthConnect();
      return;
    }

    setState(() => _syncing = true);
    final result = await state.syncHealthConnectForDate(
      state.currentJourney.id,
      dateKey(DateTime.now()),
      requestPermissionIfNeeded: true,
    );
    HealthSleepWeightSummary? sleepWeight;
    if (result.synced) {
      sleepWeight = await state.syncSleepAndWeightFromHealthConnect(
        state.currentJourney.id,
        requestPermissionIfNeeded: false,
      );
    }
    final freshStatus = await HealthConnectService.instance.getStatus();
    if (!mounted) return;
    setState(() {
      _status = freshStatus;
      _syncing = false;
    });

    final messenger = ScaffoldMessenger.of(context);
    if (result.synced) {
      final src = HealthConnectService.friendlySourceLabel(
        result.source,
        ar: ar,
      );
      final parts = <String>[
        ar ? '${result.steps} خطوة' : '${result.steps} steps',
        if (result.distanceKm != null)
          '${result.distanceKm!.toStringAsFixed(2)} ${ar ? 'كم' : 'km'}',
        if (sleepWeight?.sleepMinutes != null)
          ar
              ? 'نوم ${formatDurationHm(sleepWeight!.sleepMinutes!)}'
              : 'sleep ${formatDurationHm(sleepWeight!.sleepMinutes!)}',
        if (sleepWeight?.weightKg != null)
          ar
              ? 'وزن ${formatWeight(sleepWeight!.weightKg!)} كجم'
              : 'weight ${formatWeight(sleepWeight!.weightKg!)} kg',
      ];
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            ar
                ? 'تمت المزامنة من $src: ${parts.join(' · ')}'
                : 'Synced from $src: ${parts.join(' · ')}',
          ),
        ),
      );
    } else if (result.reason == 'update_required') {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            ar
                ? 'محتاج تثبّت تطبيق Health Connect من متجر Google Play الأول.'
                : 'Please install Health Connect from Google Play first.',
          ),
        ),
      );
    } else if (result.reason == 'permission_required') {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            ar
                ? 'لم يتم منح صلاحية قراءة الخطوات والمسافة في Health Connect.'
                : 'Steps & distance read permission was not granted.',
          ),
        ),
      );
    } else {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            ar
                ? 'Health Connect غير متاح على الجهاز ده حالياً.'
                : 'Health Connect is not available on this device.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    DalinColors.sync(context);
    final state = AppStateScope.of(context);
    final ar = state.language == 'ar';
    final status = _status;
    final todayLog =
        state.dailyLog(state.currentJourney.id, dateKey(DateTime.now()));
    final calibrated = state.calculatorProfile.calibratedStrideMeters;

    final isIOS = HealthConnectService.instance.isIOS;
    final platformBrand = isIOS ? 'Apple Health' : 'Health Connect';
    final statusTitle = _loading
        ? (ar ? 'جاري فحص $platformBrand...' : 'Checking $platformBrand...')
        : switch (status?.availability) {
            HealthConnectAvailability.available =>
              (status?.hasPermissions ?? false)
                  ? (ar ? 'مربوط وجاهز للمزامنة' : 'Connected & ready')
                  : (ar ? 'متاح — جاهز للربط' : 'Available — ready to connect'),
            HealthConnectAvailability.updateRequired =>
              ar ? 'محتاج تثبيت Health Connect' : 'Health Connect app required',
            HealthConnectAvailability.unsupportedPlatform => ar
                ? 'متاح على أجهزة أندرويد وآيفون فقط'
                : 'Available on Android & iOS devices only',
            _ => ar
                ? '$platformBrand غير مفعّل على النسخة دي حالياً'
                : '$platformBrand unavailable on this build',
          };

    final connected =
        status?.isAvailable == true && (status?.hasPermissions ?? false);
    final installedApps = status?.installedApps ?? const <String>[];
    final hasSamsung = installedApps.contains('samsung_health');
    final hasGoogleFit = installedApps.contains('google_fit');

    return Scaffold(
      backgroundColor: DalinColors.bg,
      appBar: AppBar(
        backgroundColor: DalinColors.bg,
        elevation: 0,
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 16, 24),
          children: [
            DalinPageHeader(
              title: ar ? 'مزامنة الصحة' : 'Health sync',
              subtitle: isIOS
                  ? (ar
                      ? 'الخطوات، المسافة، النوم والوزن من تطبيق صحة آبل (Apple Health)'
                      : 'Steps, exact km, sleep & weight from Apple Health')
                  : (ar
                      ? 'الخطوات، المسافة، النوم والوزن من Samsung Health وGoogle Fit'
                      : 'Steps, exact km, sleep & weight from Samsung Health & Google Fit'),
            ),
            const SizedBox(height: 16),

            // ---- Status Card ----
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: DalinColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: connected
                      ? DalinColors.lime.withValues(alpha: 0.45)
                      : DalinColors.border,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: DalinColors.limeSoft,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        alignment: Alignment.center,
                        child: Icon(
                          Icons.sync,
                          color: DalinColors.lime,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              platformBrand,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: DalinColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              statusTitle,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: connected
                                    ? DalinColors.lime
                                    : DalinColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (connected)
                        Icon(
                          LucideIcons.checkCircle2,
                          color: DalinColors.lime,
                          size: 20,
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    isIOS
                        ? (ar
                            ? 'دالين بيقرأ الخطوات + المسافة بالكيلومتر + السعرات النشطة + نوم آخر ليلة + آخر وزن مسجّل من Apple Health عشان أرقامك تبقى مطابقة 100% للآيفون وApple Watch.'
                            : 'Dalin reads steps, exact distance (km), active calories, last night’s sleep, and latest weight directly from Apple Health so your numbers match iPhone & Apple Watch 1:1.')
                        : (ar
                            ? 'دالين بيقرأ الخطوات + المسافة بالكيلومتر + السعرات النشطة + نوم آخر ليلة + آخر وزن مسجّل من Health Connect عشان أرقامك ونسبة الكيلومترات تبقى مطابقة 100% لـ Samsung Health أو Google Fit.'
                            : 'Dalin reads steps, exact distance (km), active calories, last night’s sleep, and latest weight directly from Health Connect so your numbers match Samsung Health or Google Fit 1:1.'),
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.5,
                      color: DalinColors.textSecondary,
                    ),
                  ),
                  if (todayLog.stepsSource != null) ...[
                    const SizedBox(height: 12),
                    Divider(height: 1, color: DalinColors.border),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          ar ? 'آخر مصدر لخطوات النهارده' : 'Today’s synced source',
                          style: TextStyle(
                            fontSize: 12,
                            color: DalinColors.textSecondary,
                          ),
                        ),
                        Text(
                          HealthConnectService.friendlySourceLabel(
                            todayLog.stepsSource,
                            ar: ar,
                          ),
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: DalinColors.lime,
                          ),
                        ),
                      ],
                    ),
                    if (todayLog.syncedDistanceKm != null) ...[
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            ar ? 'المسافة المتزامنة النهارده' : 'Synced distance today',
                            style: TextStyle(
                              fontSize: 12,
                              color: DalinColors.textSecondary,
                            ),
                          ),
                          Text(
                            ar
                                ? '${todayLog.steps} خطوة · ${todayLog.syncedDistanceKm!.toStringAsFixed(2)} كم'
                                : '${todayLog.steps} steps · ${todayLog.syncedDistanceKm!.toStringAsFixed(2)} km',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: DalinColors.textPrimary,
                              fontFeatures: _tabular,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: _syncing || _loading
                        ? null
                        : () => _connectAndSync(context),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(50),
                    ),
                    icon: _syncing
                        ? SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: DalinColors.onLime,
                            ),
                          )
                        : Icon(
                            status?.needsInstall == true
                                ? Icons.download_outlined
                                : Icons.sync,
                            size: 18,
                          ),
                    label: Text(
                      status?.needsInstall == true
                          ? (ar
                              ? 'تثبيت Health Connect من المتجر'
                              : 'Install Health Connect')
                          : (connected
                              ? (ar
                                  ? 'تحديث خطوات النهارده الآن'
                                  : 'Sync today’s steps now')
                              : (ar
                                  ? 'اربط Health Connect واسحب الخطوات'
                                  : 'Connect Health Connect & sync')),
                    ),
                  ),
                  if (status?.isAvailable == true) ...[
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: () async {
                        await HealthConnectService.instance.openSettings();
                        await _refreshStatus();
                      },
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(44),
                      ),
                      icon: const Icon(Icons.open_in_new, size: 16),
                      label: Text(
                        ar
                            ? 'فتح إعدادات Health Connect وترتيب التطبيقات'
                            : 'Open Health Connect & app priority',
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),

            // ---- Auto-sync & Ratio Calibration ----
            Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: DalinColors.surface,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                  color: DalinColors.border,
                  width: DalinColors.isDark ? 1.5 : 1.0,
                ),
              ),
              child: Column(
                children: [
                  InkWell(
                    onTap: () => state
                        .setHealthConnectAutoSync(!state.healthConnectAutoSync),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      child: Row(
                        children: [
                          const DalinCircleIcon(
                            icon: LucideIcons.zap,
                            size: 44,
                            iconSize: 20,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  ar
                                      ? 'مزامنة تلقائية عند فتح التطبيق'
                                      : 'Auto-sync on app open',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: DalinColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  ar
                                      ? 'يسحب أحدث خطوات وكيلومترات تلقائياً من Health Connect'
                                      : 'Automatically refresh steps & km from Health Connect',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: DalinColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          DalinPillSwitch(
                            value: state.healthConnectAutoSync,
                            onChanged: (v) => state.setHealthConnectAutoSync(v),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Divider(
                    height: 1,
                    indent: 18,
                    endIndent: 18,
                    color: DalinColors.border,
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Icon(
                          LucideIcons.footprints,
                          color: DalinColors.lime,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                ar
                                    ? 'نسبة الخطوات للكيلومتر'
                                    : 'Steps-to-km ratio',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: DalinColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                calibrated != null
                                    ? (ar
                                        ? 'معايَر تلقائياً: 1,000 خطوة = ${calibrated.toStringAsFixed(2)} كم'
                                        : 'Calibrated: 1,000 steps = ${calibrated.toStringAsFixed(2)} km')
                                    : (ar
                                        ? 'يتعاير تلقائياً بعد أول مزامنة (حالياً محسوب من طولك)'
                                        : 'Auto-calibrates on first sync (currently height-based)'),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: DalinColors.textSecondary,
                                  fontFeatures: _tabular,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (calibrated != null)
                          TextButton(
                            onPressed: () => state.updateCalculatorProfile(
                              clearCalibratedStride: true,
                            ),
                            child: Text(ar ? 'إعادة ضبط' : 'Reset'),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // ---- Connected Fitness Apps Guide (Samsung Health & Google Fit) ----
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
                    ar
                        ? 'تطبيقات الخطوات المدعومة'
                        : 'Supported fitness apps',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: DalinColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _appGuideRow(
                    title: 'Samsung Health',
                    installed: hasSamsung,
                    ar: ar,
                    stepsHint: ar
                        ? 'من Samsung Health: الإعدادات ← Health Connect ← السماح للخطوات والمسافة.'
                        : 'In Samsung Health: Settings → Health Connect → Allow steps & distance.',
                  ),
                  Divider(height: 20, color: DalinColors.border),
                  _appGuideRow(
                    title: 'Google Fit',
                    installed: hasGoogleFit,
                    ar: ar,
                    stepsHint: ar
                        ? 'من Google Fit: الملف الشخصي ← الإعدادات ← مزامنة Fit مع Health Connect.'
                        : 'In Google Fit: Profile → Settings → Sync Fit with Health Connect.',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _appGuideRow({
    required String title,
    required bool installed,
    required bool ar,
    required String stepsHint,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          installed ? LucideIcons.checkCircle2 : Icons.watch_outlined,
          size: 18,
          color: installed ? DalinColors.lime : DalinColors.textMuted,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: DalinColors.textPrimary,
                    ),
                  ),
                  if (installed) ...[
                    const SizedBox(width: 8),
                    Text(
                      ar ? 'مثبّت' : 'Installed',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: DalinColors.lime,
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 3),
              Text(
                stepsHint,
                style: TextStyle(
                  fontSize: 12,
                  height: 1.45,
                  color: DalinColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
