# Dalin — متابِع التغذية الاقتصادي

# Dalin — Economic Nutrition Tracker

> **ملاحظة مهمة / Important note:** تم إنشاء هذا المشروع كمصدر كامل جاهز للبناء، لكن **لم يتم بناء APK هنا** لأن Flutter غير مثبّت في هذه البيئة، ولم يتم تشغيل `flutter analyze` أو `flutter build apk` هنا.
> This project was created as complete, build-ready source code, but **no APK was built here** because Flutter is not installed in this environment, and `flutter analyze` / `flutter build apk` were not run here. Install Flutter (3.19+) and follow the steps below.

---

## ما هذا التطبيق؟ / What is this app?

تطبيق دالين لتتبع التغذية الاقتصادية وخسارة الوزن — نفس بيانات وميزات تطبيق الويب الحالي، أُعيد بناؤه بـ Flutter ليشتغل كتطبيق موبايل حقيقي ويطلع منه APK.

Dalin is a budget nutrition and weight-loss tracker — the same data and features as the current web app, rebuilt in Flutter so it runs as a real mobile app and can be built into an APK.

**البيانات الأصلية / Original data:**
- رحلة أحمد: 104 كجم (2026-07-15) ← 94.5 (2026-09-01) ← 83 (2026-11-01) ← 83 (2026-11-29)، الهدف 76 كجم، خسارة 21 كجم، محيط الخصر 112 / 103 / 93 / 93 سم.
- Ahmed's journey: 104 kg (2026-07-15) → 94.5 (2026-09-01) → 83 (2026-11-01) → 83 (2026-11-29), target 76 kg, lost 21 kg, waist 112 / 103 / 93 / 93 cm.
- الاحتياج اليومي: بروتين 91–116 جم، دهون طبيعية 37–54 جم، كارب طبيعي 150–200 جم (حسب الوزن والنشاط).
- Daily needs: protein 91–116 g, natural fat 37–54 g, natural carbs 150–200 g (by weight and activity).

## الميزات / Features

- **رحلات متعددة (Multi-journey):** كل شخص له رحلة مستقلة (الاسم، وزن وتاريخ البداية، الهدف، النشاط) بقياسات وسجلات يومية منفصلة. بدء رحلة جديدة **لا يمسح** أي رحلة أخرى. يمكن إنهاء رحلة وإعادة فتحها وحذفها، والتنقل بين الرحلات من الشريط العلوي.
  **Multi-journey:** each person has an independent journey (name, start weight/date, target, activity) with separate weigh-ins and daily logs. Starting a new journey **never deletes** another one. Journeys can be finished, reopened and deleted, and switched from the top bar.
- **اليومي (Today):** حلقة تقدم الرحلة، الاحتياج اليومي، عدّاد الحصص (بروتين/كارب/دهون)، الوجبات الأربع مع 13 بديلاً وزر "بديل" وعلامة "تم"، أكواب الماء (8)، العادات الثلاث، ونسبة الالتزام بنفس معادلة الملف الأصلي (وجبات 50% + عادات 35% + ماء 15%).
  **Today:** journey progress ring, daily needs, portion counters, the 4 daily meals with 13 alternatives plus "Alternative" and done-check, 8 water cups, the 3 habits, and the compliance % using the original formula (meals 50% + habits 35% + water 15%).
- **المتابعة (Progress):** تسجيل وزن/خصر/طاقة/ملاحظات، رسم بياني للوزن مع خط الهدف، وسجل القياسات.
  **Progress:** log weight/waist/energy/notes, a weight chart with the target line, and the measurement history.
- **البدائل (Guide):** دليل البدائل الاقتصادية التسعة مع فلاتر (بروتين / كارب / دهون).
  **Guide:** the 9 economic alternatives with protein / carb / fat filters.
- **الإعدادات (Settings):** تعديل الهدف والنشاط، إدارة كل الرحلات، بدء رحلة جديدة، تصدير JSON وCSV، استيراد نسخة JSON احتياطية، إعادة ضبط الرحلة.
  **Settings:** edit target and activity, manage all journeys, start a new journey, export JSON and CSV, import a JSON backup, reset a journey.
- **لغتان (Bilingual):** عربي / English مع زر تبديل في الشريط العلوي، والاختيار محفوظ. الاتجاه RTL/LTR يتبدل تلقائياً.
  **Bilingual:** Arabic / English with a toggle in the top bar; the choice is saved. RTL/LTR direction switches automatically.
- **الحفظ محلياً:** كل البيانات محفوظة على الجهاز بـ `shared_preferences` (JSON) — لا حاجة لإنترنت أو حساب.
  **Local storage:** all data is saved on the device with `shared_preferences` (JSON) — no internet or account needed.
- **شعار دالين:** صورة الشعار في `assets/images/dalin_logo.jpg` وتُستخدم كأيقونة تشغيل مولّدة في `android/app/src/main/res/mipmap-*`.
  **Dalin logo:** the logo image is in `assets/images/dalin_logo.jpg` and was also used to generate the Android launcher icons in `android/app/src/main/res/mipmap-*`.

## بنية المشروع / Project structure

```
dalin/
├── lib/
│   ├── main.dart                 # نقطة الدخول / App entry point
│   ├── logic.dart                # حسابات نقية: ماكروز، التزام، تقدم (بدون Flutter)
│   ├── models.dart               # Journey / WeightEntry / DailyLog (JSON)
│   ├── l10n/app_strings.dart     # كل النصوص عربي + إنجليزي
│   ├── data/seed_data.dart       # الوجبات الـ13 بديلاً + دليل البدائل + رحلة أحمد
│   ├── state/app_state.dart      # الحالة + الحفظ (ChangeNotifier + SharedPreferences)
│   ├── widgets/widgets.dart      # حلقة التقدم، عدّاد الحصص، أكواب الماء، بطاقات الوجبات
│   └── screens/                  # home / daily / progress / guide / settings
├── test/app_logic_test.dart      # اختبارات وحدة للحسابات
├── assets/images/dalin_logo.jpg  # شعار دالين
├── android/                      # إعدادات أندرويد (applicationId: com.dalin.nutrition)
└── ios/Runner/                   # ملفات iOS أساسية (AppDelegate + Info.plist)
```

## التشغيل / Run

```bash
# 1) ثبّت Flutter 3.19+ من https://flutter.dev
#    Install Flutter 3.19+ from https://flutter.dev
flutter doctor

# 2) من داخل مجلد المشروع / from inside the project folder
cd dalin
flutter pub get

# 3) شغّل على جهاز أو محاكي / run on a device or emulator
flutter run

# 4) اختبارات الوحدة / unit tests
flutter test
```

## بناء APK / Build the APK

```bash
cd dalin
flutter build apk --release
# الملف الناتج / output file:
# build/app/outputs/flutter-apk/app-release.apk
```

لتقسيم الحجم حسب المعمارية (أصغر لكل جهاز):
For smaller per-device APKs:

```bash
flutter build apk --release --split-per-abi
```

**ملاحظة عن التوقيع / Signing note:** إصدار الـ release الحالي موقّع بمفتاح الـ debug افتراضياً (مكتوب في `android/app/build.gradle`)، وهو كافٍ للتثبيت المباشر على جهازك. للنشر على Google Play، أنشئ مفتاح توقيع خاص بك واستبدل `signingConfig = signingConfigs.debug` بإعداد التوقيع الخاص بك.
The current release build is signed with the debug key by default (see `android/app/build.gradle`), which is enough to install directly on your device. For Google Play, create your own signing key and replace the debug signing config.

## iOS

مجلد `ios/` فيه الملفات الأساسية فقط (AppDelegate + Info.plist). لبناء نسخة iOS كاملة على جهاز Mac، شغّل `flutter create .` داخل مجلد المشروع لإعادة توليد ملفات منصة iOS كاملة، ثم `flutter build ipa`.
The `ios/` folder contains only the essential files (AppDelegate + Info.plist). To build a full iOS version on a Mac, run `flutter create .` inside the project folder to regenerate the complete iOS platform files, then `flutter build ipa`.

## التقنيات / Tech

- **Flutter + Dart** — كود واحد لأندرويد وiOS / one codebase for Android and iOS
- **ChangeNotifier** (بدون مكتبات إدارة حالة خارجية) — إدارة حالة بسيطة ومدمجة
  **ChangeNotifier** (no external state-management packages) — simple built-in state management
- **shared_preferences** — الحفظ المحلي / local persistence
- **fl_chart** — الرسم البياني للوزن / weight chart
- **share_plus + file_picker** — التصدير والاستيراد / export and import
