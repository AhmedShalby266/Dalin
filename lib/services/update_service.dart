import 'dart:convert';
import 'dart:io' show HttpClient, Platform;

import 'package:flutter/foundation.dart' show ChangeNotifier, kIsWeb;
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Metadata for the latest stable Dalin release retrieved from GitHub Releases.
class AppReleaseInfo {
  const AppReleaseInfo({
    required this.version,
    required this.tagName,
    required this.title,
    required this.notes,
    required this.releasePageUrl,
    this.publishedAt,
    this.androidApkUrl,
    this.iosIpaUrl,
    this.checkedAt,
  });

  final String version;
  final String tagName;
  final String title;
  final String notes;
  final String releasePageUrl;
  final String? publishedAt;
  final String? androidApkUrl;
  final String? iosIpaUrl;
  final DateTime? checkedAt;

  Map<String, dynamic> toJson() => {
        'version': version,
        'tagName': tagName,
        'title': title,
        'notes': notes,
        'releasePageUrl': releasePageUrl,
        if (publishedAt != null) 'publishedAt': publishedAt,
        if (androidApkUrl != null) 'androidApkUrl': androidApkUrl,
        if (iosIpaUrl != null) 'iosIpaUrl': iosIpaUrl,
        if (checkedAt != null) 'checkedAt': checkedAt!.toIso8601String(),
      };

  factory AppReleaseInfo.fromJson(Map<String, dynamic> json) => AppReleaseInfo(
        version: json['version']?.toString() ?? '1.0.0',
        tagName: json['tagName']?.toString() ?? 'v1.0.0',
        title: json['title']?.toString() ?? 'Dalin',
        notes: json['notes']?.toString() ?? '',
        releasePageUrl: json['releasePageUrl']?.toString() ??
            UpdateService.releasesPageUrl,
        publishedAt: json['publishedAt']?.toString(),
        androidApkUrl: json['androidApkUrl']?.toString(),
        iosIpaUrl: json['iosIpaUrl']?.toString(),
        checkedAt: json['checkedAt'] != null
            ? DateTime.tryParse(json['checkedAt'].toString())
            : null,
      );
}

enum UpdateCheckStatus {
  idle,
  checking,
  upToDate,
  updateAvailable,
  error,
}

/// Checks GitHub Releases for newer stable versions of Dalin, compares semantic
/// versions against the natively installed app version, caches the last result
/// for offline viewing, and opens direct Android APK / iOS Release downloads.
class UpdateService extends ChangeNotifier {
  UpdateService._();

  static final UpdateService instance = UpdateService._();

  static const String githubOwner = 'AhmedShalby266';
  static const String githubRepo = 'Dalin';
  static const String fallbackVersion = '1.0.0';
  static const int fallbackBuildNumber = 1;

  static const String latestReleaseApiUrl =
      'https://api.github.com/repos/$githubOwner/$githubRepo/releases/latest';
  static const String releasesPageUrl =
      'https://github.com/$githubOwner/$githubRepo/releases/latest';

  static const String _cacheKey = 'dalin_latest_release_cache_v1';
  static const Duration _autoCheckInterval = Duration(hours: 12);

  static const MethodChannel _utilsChannel =
      MethodChannel('com.dalin.nutrition/app_utils');

  String _currentVersion = fallbackVersion;
  int _buildNumber = fallbackBuildNumber;
  UpdateCheckStatus _status = UpdateCheckStatus.idle;
  AppReleaseInfo? _latestRelease;
  String? _lastError;
  bool _initialized = false;
  bool _bannerDismissed = false;

  String get currentVersion => _currentVersion;
  int get buildNumber => _buildNumber;
  UpdateCheckStatus get status => _status;
  AppReleaseInfo? get latestRelease => _latestRelease;
  String? get lastError => _lastError;
  bool get hasUpdate => _status == UpdateCheckStatus.updateAvailable;
  bool get shouldShowHomeBanner => hasUpdate && !_bannerDismissed;

  void dismissHomeBanner() {
    if (_bannerDismissed) return;
    _bannerDismissed = true;
    notifyListeners();
  }

  /// Loads native installed version + cached release info, and silently checks
  /// for updates if more than [_autoCheckInterval] has elapsed.
  Future<void> init({bool autoCheck = true}) async {
    if (_initialized) return;
    _initialized = true;

    await _loadNativeVersion();
    await _loadCache();
    notifyListeners();

    if (autoCheck) {
      final lastChecked = _latestRelease?.checkedAt;
      final stale = lastChecked == null ||
          DateTime.now().difference(lastChecked) >= _autoCheckInterval;
      if (stale) {
        // Fire-and-forget silent check so startup is never delayed.
        checkForUpdate(silent: true);
      }
    }
  }

  Future<void> _loadNativeVersion() async {
    if (kIsWeb) return;
    try {
      final raw = await _utilsChannel
          .invokeMapMethod<String, dynamic>('getAppVersion');
      if (raw != null) {
        final v = raw['versionName']?.toString().trim();
        final b = (raw['buildNumber'] as num?)?.toInt();
        if (v != null && v.isNotEmpty) {
          _currentVersion = normalizeVersion(v);
        }
        if (b != null && b > 0) {
          _buildNumber = b;
        }
      }
    } catch (_) {
      // Fall back cleanly to compiled defaults in unit tests / unsupported hosts.
    }
  }

  Future<void> _loadCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_cacheKey);
      if (raw == null || raw.isEmpty) return;
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        final cached = AppReleaseInfo.fromJson(decoded);
        _latestRelease = cached;
        _status = compareVersions(cached.version, _currentVersion) > 0
            ? UpdateCheckStatus.updateAvailable
            : UpdateCheckStatus.upToDate;
      }
    } catch (_) {
      // Ignore corrupt cache gracefully.
    }
  }

  Future<void> _saveCache(AppReleaseInfo info) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_cacheKey, jsonEncode(info.toJson()));
    } catch (_) {}
  }

  /// Queries GitHub Releases for the latest stable release.
  Future<UpdateCheckStatus> checkForUpdate({bool silent = false}) async {
    if (_status == UpdateCheckStatus.checking) return _status;
    if (!silent) {
      _status = UpdateCheckStatus.checking;
      _lastError = null;
      notifyListeners();
    }

    HttpClient? client;
    try {
      client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
      final req = await client
          .getUrl(Uri.parse(latestReleaseApiUrl))
          .timeout(const Duration(seconds: 8));
      req.headers.set('Accept', 'application/vnd.github+json');
      req.headers.set('User-Agent', 'Dalin-App/$_currentVersion');
      final res = await req.close().timeout(const Duration(seconds: 8));
      final body = await res
          .transform(utf8.decoder)
          .join()
          .timeout(const Duration(seconds: 8));

      if (res.statusCode != 200) {
        if (!silent) {
          _status = UpdateCheckStatus.error;
          _lastError = 'HTTP ${res.statusCode}';
          notifyListeners();
        }
        return _status;
      }

      final decoded = jsonDecode(body);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Invalid GitHub release payload');
      }

      final info = parseGitHubReleaseJson(decoded, checkedAt: DateTime.now());
      _latestRelease = info;
      _lastError = null;
      _status = compareVersions(info.version, _currentVersion) > 0
          ? UpdateCheckStatus.updateAvailable
          : UpdateCheckStatus.upToDate;
      if (_status == UpdateCheckStatus.updateAvailable) {
        _bannerDismissed = false;
      }
      await _saveCache(info);
      notifyListeners();
      return _status;
    } catch (e) {
      if (!silent) {
        _status = UpdateCheckStatus.error;
        _lastError = e.toString();
        notifyListeners();
      }
      return _status;
    } finally {
      client?.close(force: true);
    }
  }

  /// Opens the best download link for the current platform:
  /// - Android: direct `.apk` asset URL (falls back to release page)
  /// - iOS / other: GitHub Release page so user can grab `.ipa` + notes
  Future<bool> openUpdateDownload() async {
    final release = _latestRelease;
    String targetUrl = release?.releasePageUrl ?? releasesPageUrl;
    if (!kIsWeb && Platform.isAndroid && release?.androidApkUrl != null) {
      targetUrl = release!.androidApkUrl!;
    }
    return openExternalUrl(targetUrl);
  }

  Future<bool> openReleasesPage() {
    return openExternalUrl(_latestRelease?.releasePageUrl ?? releasesPageUrl);
  }

  Future<bool> openExternalUrl(String url) async {
    if (kIsWeb) return false;
    try {
      final ok = await _utilsChannel.invokeMethod<bool>(
        'openUrl',
        <String, dynamic>{'url': url},
      );
      return ok ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Parses GitHub `/releases/latest` JSON into [AppReleaseInfo].
  static AppReleaseInfo parseGitHubReleaseJson(
    Map<String, dynamic> json, {
    DateTime? checkedAt,
  }) {
    final tag = json['tag_name']?.toString().trim() ?? '';
    final name = json['name']?.toString().trim() ?? '';
    final body = json['body']?.toString().trim() ?? '';
    final htmlUrl = json['html_url']?.toString().trim();
    final publishedAt = json['published_at']?.toString().trim();

    String? apkUrl;
    String? ipaUrl;
    final assets = json['assets'];
    if (assets is List) {
      for (final item in assets) {
        if (item is! Map) continue;
        final assetName = item['name']?.toString().toLowerCase() ?? '';
        final dlUrl = item['browser_download_url']?.toString();
        if (dlUrl == null || dlUrl.isEmpty) continue;
        if (assetName.endsWith('.apk') && apkUrl == null) {
          apkUrl = dlUrl;
        } else if (assetName.endsWith('.ipa') && ipaUrl == null) {
          ipaUrl = dlUrl;
        }
      }
    }

    final version = extractSemanticVersion(
      tagName: tag,
      releaseName: name,
      body: body,
    );

    return AppReleaseInfo(
      version: version,
      tagName: tag.isNotEmpty ? tag : 'v$version',
      title: name.isNotEmpty ? name : 'Dalin v$version',
      notes: body,
      releasePageUrl: (htmlUrl != null && htmlUrl.isNotEmpty)
          ? htmlUrl
          : releasesPageUrl,
      publishedAt: publishedAt,
      androidApkUrl: apkUrl,
      iosIpaUrl: ipaUrl,
      checkedAt: checkedAt,
    );
  }

  /// Normalizes a version string such as `v1.2.3+4` -> `1.2.3`.
  static String normalizeVersion(String raw) {
    final match = RegExp(r'(\d+\.\d+(?:\.\d+)?)').firstMatch(raw.trim());
    if (match == null) return fallbackVersion;
    final parts = match.group(1)!.split('.');
    while (parts.length < 3) {
      parts.add('0');
    }
    return parts.take(3).join('.');
  }

  /// Extracts semantic version from `tag_name`, then `name`, then `body`.
  static String extractSemanticVersion({
    required String tagName,
    String releaseName = '',
    String body = '',
  }) {
    final semverRe = RegExp(r'v?(\d+\.\d+\.\d+)');
    for (final candidate in [tagName, releaseName, body]) {
      final m = semverRe.firstMatch(candidate);
      if (m != null) return m.group(1)!;
    }
    return fallbackVersion;
  }

  /// Compares two semantic versions (`1.2.0` vs `1.1.9`).
  /// Returns > 0 if [a] is newer than [b], 0 if equal, < 0 if older.
  static int compareVersions(String a, String b) {
    final pa = normalizeVersion(a)
        .split('.')
        .map((e) => int.tryParse(e) ?? 0)
        .toList();
    final pb = normalizeVersion(b)
        .split('.')
        .map((e) => int.tryParse(e) ?? 0)
        .toList();
    for (var i = 0; i < 3; i++) {
      final diff = pa[i] - pb[i];
      if (diff != 0) return diff;
    }
    return 0;
  }
}
