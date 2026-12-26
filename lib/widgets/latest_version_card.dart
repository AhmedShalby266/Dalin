import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../main.dart';
import '../services/update_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'dalin_ui.dart';

/// Settings card showing the installed stable release version, checking GitHub
/// Releases for newer versions, and letting users download updates directly.
class LatestVersionCard extends StatelessWidget {
  const LatestVersionCard({super.key});

  String _formatCheckedTime(DateTime? dt, bool ar) {
    if (dt == null) return ar ? 'لم يتم الفحص بعد' : 'Not checked yet';
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return ar ? 'الآن' : 'Just now';
    if (diff.inMinutes < 60) {
      return ar ? 'منذ ${diff.inMinutes} دقيقة' : '${diff.inMinutes}m ago';
    }
    if (diff.inHours < 24) {
      return ar ? 'منذ ${diff.inHours} ساعة' : '${diff.inHours}h ago';
    }
    final d = '${dt.year}-${dt.month.toString().padLeft(2, '0')}-'
        '${dt.day.toString().padLeft(2, '0')}';
    return ar ? 'آخر فحص: $d' : 'Last checked: $d';
  }

  @override
  Widget build(BuildContext context) {
    DalinColors.sync(context);
    final t = AppTheme.tokens(context);
    final ar = AppStateScope.of(context).language == 'ar';
    final svc = UpdateService.instance;

    return ListenableBuilder(
      listenable: svc,
      builder: (context, _) {
        final release = svc.latestRelease;
        final status = svc.status;
        final checking = status == UpdateCheckStatus.checking;
        final hasUpdate = status == UpdateCheckStatus.updateAvailable;
        final isUpToDate = status == UpdateCheckStatus.upToDate;
        final isError = status == UpdateCheckStatus.error;

        final badgeBg = hasUpdate
            ? (t.isDark ? AppPalette.primarySoftDark : AppPalette.emeraldSoftLight)
            : (t.isDark ? AppPalette.darkSurfaceElevated : const Color(0xFFECFDF5));
        final badgeFg = hasUpdate
            ? t.primary
            : (t.isDark ? AppPalette.primaryDark : AppPalette.emeraldLight);

        final statusText = checking
            ? (ar ? 'جاري فحص آخر إصدار على GitHub...' : 'Checking GitHub Releases...')
            : hasUpdate
                ? (ar
                    ? 'تحديث جديد متاح: v${release!.version}'
                    : 'New update available: v${release!.version}')
                : isUpToDate
                    ? (ar
                        ? 'أنت على أحدث إصدار نهائي (v${svc.currentVersion})'
                        : 'You are on the latest stable release (v${svc.currentVersion})')
                    : isError
                        ? (ar
                            ? 'تعذّر فحص التحديثات — تأكد من الاتصال بالإنترنت'
                            : 'Could not check for updates — check your connection')
                        : (ar
                            ? 'الإصدار النهائي المستقر v${svc.currentVersion}'
                            : 'Stable final release v${svc.currentVersion}');

        final isAndroid = !kIsWeb && Platform.isAndroid;

        return Container(
          decoration: BoxDecoration(
            color: t.surface,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(
              color: hasUpdate ? t.primary : t.border,
              width: hasUpdate ? 1.8 : 1.5,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ---- Header row ----
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
                child: Row(
                  children: [
                    DalinCircleIcon(
                      icon: hasUpdate
                          ? LucideIcons.sparkles
                          : LucideIcons.shieldCheck,
                      size: 50,
                      iconSize: 22,
                      backgroundColor: badgeBg,
                      iconColor: badgeFg,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  ar ? 'آخر إصدار والتحديثات' : 'Latest version & updates',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: t.textPrimary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: badgeBg,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  hasUpdate
                                      ? (ar ? 'تحديث' : 'Update')
                                      : (ar ? 'نسخة نهائية' : 'Stable'),
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: badgeFg,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            ar
                                ? 'الإصدار المثبّت: v${svc.currentVersion} (بناء ${svc.buildNumber})'
                                : 'Installed: v${svc.currentVersion} (Build ${svc.buildNumber})',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: t.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              Divider(height: 1.5, thickness: 1.5, indent: 18, endIndent: 18, color: t.border),

              // ---- Live Status & Release Info ----
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        if (checking)
                          SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: t.primary,
                            ),
                          )
                        else
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isError
                                  ? t.amber
                                  : hasUpdate
                                      ? t.primary
                                      : t.emerald,
                            ),
                          ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            statusText,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: hasUpdate ? t.primary : t.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          release != null
                              ? (ar
                                  ? 'آخر إصدار منشور: v${release.version}'
                                  : 'Latest published: v${release.version}')
                              : (ar
                                  ? 'مصدر التحديثات: GitHub Releases'
                                  : 'Update channel: GitHub Releases'),
                          style: TextStyle(
                            fontSize: 12,
                            color: t.textSecondary,
                          ),
                        ),
                        Text(
                          _formatCheckedTime(release?.checkedAt, ar),
                          style: TextStyle(
                            fontSize: 11.5,
                            color: t.textMuted,
                          ),
                        ),
                      ],
                    ),
                    if (hasUpdate && release != null && release.notes.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: t.inputFill,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: t.inputBorder),
                        ),
                        child: Text(
                          release.notes,
                          maxLines: 4,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.5,
                            height: 1.45,
                            color: t.textSecondary,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: checking
                                ? null
                                : () async {
                                    if (hasUpdate) {
                                      final ok = await svc.openUpdateDownload();
                                      if (!ok && context.mounted) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              ar
                                                  ? 'افتح رابط الإصدارات على GitHub لتحميل التحديث'
                                                  : 'Open GitHub Releases to download the update',
                                            ),
                                          ),
                                        );
                                      }
                                    } else {
                                      final result =
                                          await svc.checkForUpdate();
                                      if (!context.mounted) return;
                                      final msg = switch (result) {
                                        UpdateCheckStatus.updateAvailable => ar
                                            ? 'تحديث جديد متاح (v${svc.latestRelease?.version})!'
                                            : 'Update v${svc.latestRelease?.version} is available!',
                                        UpdateCheckStatus.upToDate => ar
                                            ? 'التطبيق محدّث بالفعل على آخر إصدار نهائي'
                                            : 'Dalin is already up to date',
                                        _ => ar
                                            ? 'تعذّر الاتصال بـ GitHub حالياً'
                                            : 'Could not reach GitHub Releases',
                                      };
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(content: Text(msg)),
                                      );
                                    }
                                  },
                            icon: Icon(
                              hasUpdate
                                  ? LucideIcons.download
                                  : LucideIcons.refreshCw,
                              size: 16,
                            ),
                            label: Text(
                              hasUpdate
                                  ? (ar
                                      ? (isAndroid ? 'تحديث الآن' : 'فتح التحديث')
                                      : (isAndroid ? 'Update now' : 'Get update'))
                                  : (ar ? 'فحص التحديثات' : 'Check updates'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                          ),
                          onPressed: () => svc.openReleasesPage(),
                          icon: const Icon(Icons.open_in_new_rounded, size: 16),
                          label: Text(
                            ar ? 'الإصدارات' : 'Releases',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Compact non-intrusive banner shown at the top of Today ONLY when a newer
/// stable Dalin release is available on GitHub Releases.
class HomeUpdateBanner extends StatelessWidget {
  const HomeUpdateBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final svc = UpdateService.instance;
    return ListenableBuilder(
      listenable: svc,
      builder: (context, _) {
        if (!svc.shouldShowHomeBanner) return const SizedBox.shrink();
        DalinColors.sync(context);
        final t = AppTheme.tokens(context);
        final ar = AppStateScope.of(context).language == 'ar';
        final ver = svc.latestRelease?.version ?? '';

        return Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: t.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: t.primary, width: 1.5),
            ),
            child: Row(
              children: [
                DalinCircleIcon(
                  icon: LucideIcons.sparkles,
                  size: 38,
                  iconSize: 18,
                  backgroundColor: t.isDark
                      ? AppPalette.primarySoftDark
                      : AppPalette.emeraldSoftLight,
                  iconColor: t.primary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ar
                            ? 'إصدار جديد متاح v$ver'
                            : 'New version v$ver available',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: t.textPrimary,
                        ),
                      ),
                      Text(
                        ar
                            ? 'حدّث Dalin للحصول على آخر التحسينات'
                            : 'Update Dalin for the latest improvements',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.5,
                          color: t.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    minimumSize: const Size(0, 36),
                  ),
                  onPressed: () => svc.openUpdateDownload(),
                  child: Text(ar ? 'تحديث' : 'Update'),
                ),
                IconButton(
                  tooltip: ar ? 'إخفاء' : 'Dismiss',
                  visualDensity: VisualDensity.compact,
                  onPressed: svc.dismissHomeBanner,
                  icon: Icon(
                    Icons.close_rounded,
                    size: 18,
                    color: t.textMuted,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
