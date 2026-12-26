import 'package:dalin/logic.dart';
import 'package:dalin/models.dart';
import 'package:dalin/services/update_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('calculateMacros', () {
    test('moderate activity at 83 kg matches the original tracker', () {
      final macros = calculateMacros(83, 'moderate');
      expect(macros.proteinMin, 91);
      expect(macros.proteinMax, 116);
      expect(macros.fatMin, 37);
      expect(macros.fatMax, 54);
      expect(macros.carbMin, 150);
      expect(macros.carbMax, 200);
    });

    test('light activity uses the 1.0–1.25 protein factors', () {
      final macros = calculateMacros(100, 'light');
      expect(macros.proteinMin, 100);
      expect(macros.proteinMax, 125);
    });

    test('high activity uses the 1.2–1.5 protein factors', () {
      final macros = calculateMacros(100, 'high');
      expect(macros.proteinMin, 120);
      expect(macros.proteinMax, 150);
    });
  });

  group('compliancePercent', () {
    test('all meals, habits and water give 100%', () {
      expect(
        compliancePercent(mealsDone: 4, habitsDone: 3, waterCups: 8),
        100,
      );
    });

    test('matches the original formula: meals 50, habits 35, water 15', () {
      // 2/4 meals = 25, 1/3 habits ≈ 11.67, 4/8 water = 7.5 → 44
      expect(
        compliancePercent(mealsDone: 2, habitsDone: 1, waterCups: 4),
        44,
      );
    });

    test('nothing done gives 0%', () {
      expect(
        compliancePercent(mealsDone: 0, habitsDone: 0, waterCups: 0),
        0,
      );
    });
  });

  group('journeyProgress', () {
    test('Ahmed: 104 → 83, target 76 = 21 lost, 7 left, 75%', () {
      final p = journeyProgress(
        startWeight: 104,
        currentWeight: 83,
        targetWeight: 76,
      );
      expect(p.lost, 21);
      expect(p.remaining, 7);
      expect(p.percent, 75);
    });

    test('reaching the target is 100%', () {
      final p = journeyProgress(
        startWeight: 104,
        currentWeight: 76,
        targetWeight: 76,
      );
      expect(p.percent, 100);
      expect(p.remaining, 0);
    });
  });

  group('formatWeight', () {
    test('drops the trailing .0', () {
      expect(formatWeight(83), '83');
      expect(formatWeight(94.5), '94.5');
    });
  });

  group('formatWeightDeltaSinceStart', () {
    test('handles weight loss cleanly', () {
      expect(
        formatWeightDeltaSinceStart(
          startWeight: 104,
          currentWeight: 83,
          ar: true,
        ),
        '−21 كجم من البداية',
      );
    });

    test('handles weight gain without double minus', () {
      expect(
        formatWeightDeltaSinceStart(
          startWeight: 80,
          currentWeight: 81.5,
          ar: true,
        ),
        '+1.5 كجم من البداية',
      );
      expect(
        formatWeightDeltaSinceStart(
          startWeight: 80,
          currentWeight: 81.5,
          ar: false,
        ),
        '+1.5 kg since start',
      );
    });

    test('handles unchanged weight', () {
      expect(
        formatWeightDeltaSinceStart(
          startWeight: 80,
          currentWeight: 80,
          ar: false,
        ),
        'Same as start',
      );
    });
  });

  group('formatDurationHm', () {
    test('formats minutes as H:MM', () {
      expect(formatDurationHm(400), '6:40');
      expect(formatDurationHm(480), '8:00');
      expect(formatDurationHm(0), '0:00');
    });
  });

  group('localized Arabic numeral parsing', () {
    test('parses Western, Arabic-Indic, Persian digits, and Arabic decimal separators', () {
      expect(parseLocalizedDouble('82.5'), 82.5);
      expect(parseLocalizedDouble('82,5'), 82.5);
      expect(parseLocalizedDouble('٨٢٫٥'), 82.5);
      expect(parseLocalizedDouble('۸۲.۵'), 82.5);
      expect(parseLocalizedDouble('  ١٥٠  '), 150.0);
      expect(parseLocalizedDouble('abc'), isNull);
      expect(parseLocalizedInt('١٢٠'), 120);
      expect(parseLocalizedInt('۸۰'), 80);
      expect(parseLocalizedInt(''), isNull);
    });

    test('JSON models tolerate missing or malformed fields without crashing', () {
      final w = WeightEntry.fromJson(<String, dynamic>{});
      expect(w.date, '');
      expect(w.weight, 0);

      final s = SleepEntry.fromJson(<String, dynamic>{});
      expect(s.durationMinutes, 420);

      final fc = FastingConfig.fromJson(<String, dynamic>{
        'targetHours': 16,
        'history': ['corrupt-item', {'startIso': '2026-01-01T20:00:00', 'endIso': '2026-01-02T12:00:00'}],
      });
      expect(fc.history.length, 1);

      final j = Journey.fromJson(<String, dynamic>{
        'name': 'Partial Backup',
        'weightEntries': ['bad', {'date': '2026-07-15', 'weight': 85}],
      });
      expect(j.name, 'Partial Backup');
      expect(j.startWeight, 80);
      expect(j.targetWeight, 70);
      expect(j.weightEntries.length, 1);
      expect(j.weightEntries.first.weight, 85);
    });
  });

  group('UpdateService', () {
    test('compares semantic versions accurately', () {
      expect(UpdateService.compareVersions('1.0.0', '1.0.0'), 0);
      expect(UpdateService.compareVersions('v1.0.1', '1.0.0'), greaterThan(0));
      expect(UpdateService.compareVersions('1.2.0', '1.1.9'), greaterThan(0));
      expect(UpdateService.compareVersions('2.0.0', '1.9.9'), greaterThan(0));
      expect(UpdateService.compareVersions('1.0.0', '1.0.1'), lessThan(0));
      expect(UpdateService.normalizeVersion('v1.2+5'), '1.2.0');
    });

    test('parses GitHub release JSON and extracts APK & IPA download URLs', () {
      final info = UpdateService.parseGitHubReleaseJson(<String, dynamic>{
        'tag_name': 'v1.1.0',
        'name': 'Dalin v1.1.0 — الإصدار النهائي',
        'body': 'تحسينات الأداء',
        'html_url': 'https://github.com/AhmedShalby266/Dalin/releases/tag/v1.1.0',
        'published_at': '2026-12-26T00:00:00Z',
        'assets': [
          {
            'name': 'dalin-app-release.apk',
            'browser_download_url': 'https://example.com/dalin.apk',
          },
          {
            'name': 'dalin-ios-unsigned.ipa',
            'browser_download_url': 'https://example.com/dalin.ipa',
          },
        ],
      });
      expect(info.version, '1.1.0');
      expect(info.tagName, 'v1.1.0');
      expect(info.androidApkUrl, 'https://example.com/dalin.apk');
      expect(info.iosIpaUrl, 'https://example.com/dalin.ipa');
    });
  });
}
