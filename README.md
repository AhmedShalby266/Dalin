# Dalin — دالين | متابِع التغذية والوزن الاقتصادي

تطبيق Flutter مفتوح الهيكلة لتتبع التغذية اليومية، حساب السعرات والماكروز بالجرام (بقاعدة أطعمة مصرية مدمجة بدون إنترنت)، الصيام المتقطع، ومزامنة الخطوات والنوم والوزن عبر Android Health Connect.

Dalin is a bilingual (Arabic RTL / English LTR) dark-mode Flutter nutrition, fasting, and weight-loss tracker with an offline Egyptian food database by the gram, body-fat & calorie calculator, and native Android Health Connect sync.

---

## الميزات الأساسية / Core Features

- **قاعدة أطعمة مصرية بالجرام (`lib/features/food_db/`):** 59 صنف مصري شائع بقيم دقيقة لكل 100 جم + حصص منزلية مصرية جاهزة (رغيف بلدي 90 جم، قرص طعمية 30 جم، طبق كشري 300 جم، جبن قريش 100 جم، صدور فراخ، كبدة، ملوخية، محشي...) مع بحث عربي مرن (توحيد أ/إ/آ والـ ة/ه والتشكيل) + بحث اختياري أونلاين في **Open Food Facts** لمنتجات السوبرماركت، وتوزيع الوجبات على (فطار / غداء / عشاء / سناك) مع حساب السعرات والبروتين والكارب والدهون لحظياً.
- **حاسبة السعرات والدهون ومدة النزول (`lib/logic/calculator_logic.dart`):** معادلة Mifflin-St Jeor للسعرات، معادلة US Navy لنسبة الدهون، حساب المدة المتوقعة للوصول للوزن المستهدف، ومقاييس المشي والخطوات.
- **مزامنة Health Connect (Samsung Health / Google Fit):** قراءة الخطوات، المسافة الدقيقة بالكيلومتر، السعرات النشطة، النوم، والوزن مع معايرة تلقائية لطول الخطوة (`calibratedStrideMeters`) لتطابق النسبة 1:1.
- **الصيام المتقطع (`lib/screens/fasting_screen.dart`):** مؤقت حي (14:10 / 16:8 / 18:6 / 20:4) وسجل جلسات الصيام المكتملة.
- **وجبات اقتصادية + وصفات سريعة + قائمة تسوق (`lib/screens/meals_screen.dart`):** خطة وجبات يومية ببدائل اقتصادية، تسجيل الوصفات بضغطة واحدة، وعدّاد الحصص.
- **متابعة أسبوعية وإنجازات (`lib/screens/progress_screen.dart`):** رسم بياني للوزن وخط الهدف، رسم بياني لخطوات آخر 7 أيام، وإنجازات محسوبة تلقائياً من الالتزام والسلسلة.
- **خصوصية كاملة ومحلي 100%:** حفظ فوري على الجهاز + نسخ احتياطي واسترجاع كامل بملف JSON، بالإضافة لويدجت شاشة رئيسية لأندرويد وقفل بصمة اختياري.

---

## هيكل المجلدات / Project Structure (Feature-First + Clean Layers)

```text
Dalin/
├── lib/
│   ├── main.dart                                # نقطة الدخول وتجهيز الثيم الداكن (Dark/Lime)
│   ├── models.dart                              # موديلات البيانات (Journey, DailyLog, CustomMealEntry, Fasting...)
│   ├── logic.dart                               # حسابات نقية: الماكروز، الالتزام، السلسلة، الصيام، ملخص 7 أيام
│   ├── logic/
│   │   └── calculator_logic.dart                # حاسبة السعرات (Mifflin-St Jeor)، الدهون (US Navy)، والخطوات
│   ├── features/
│   │   └── food_db/                             # وحدة قاعدة الأطعمة المصرية بالجرام (Feature-first)
│   │       ├── domain/food_item.dart            # نماذج الطعام وحاسبة الجرام والبحث العربي المرن
│   │       ├── data/egyptian_foods_data.dart    # قاعدة بيانات 59 صنف مصري بالجرام (Offline)
│   │       ├── data/open_food_facts_client.dart # بحث اختياري أونلاين في Open Food Facts v2
│   │       └── presentation/food_search_screen.dart # شاشة البحث وحاسبة الجرام والوجبات
│   ├── data/seed_data.dart                      # بدائل الوجبات الاقتصادية والوصفات السريعة
│   ├── state/app_state.dart                     # إدارة الحالة المركزية (ChangeNotifier + SharedPreferences JSON)
│   ├── services/                                # Health Connect bridge, Reminders, Backup, Auth, Lock
│   ├── widgets/                                 # مكونات واجهة دالين القابلة لإعادة الاستخدام
│   └── screens/                                 # الشاشات: اليوم، الوجبات، المتابعة، الصيام، النوم، الإعدادات...
├── test/
│   ├── app_logic_test.dart                      # اختبارات حسابات الماكروز والالتزام والرحلة
│   ├── calculator_logic_test.dart               # اختبارات حاسبة السعرات والدهون ومدة النزول
│   └── food_db_test.dart                        # اختبارات قاعدة الأطعمة المصرية وحاسبة الجرام والواجهة
└── android/                                     # كود Kotlin أصلي لـ Health Connect وويدجت الشاشة الرئيسية
```

---

## التشغيل وبناء APK خطوة بخطوة / Run & Build APK

### المتطلبات
- Flutter SDK `3.19+` وDart `3.3+`
- Android SDK (لتشغيل التطبيق أو بناء APK — `minSdkVersion 26` لدعم Health Connect)

### 1. تثبيت الحزم وتشغيل التطبيق
```bash
git clone https://github.com/AhmedShalby266/Dalin.git
cd Dalin
flutter pub get
flutter run
```

### 2. تشغيل اختبارات الوحدة والواجهات (Unit & Widget Tests)
```bash
flutter test
```

### 3. بناء ملف APK للأندرويد
```bash
# APK واحد لكل الأجهزة
flutter build apk --release
# المسار الناتج:
# build/app/outputs/flutter-apk/app-release.apk

# أو ملفات APK أصغر مقسّمة حسب المعمارية
flutter build apk --release --split-per-abi
```

---

## التصميم ونظام الألوان / Design System (`lib/theme/app_theme.dart`)

| الدور / Role | الوضع الداكن AMOLED Dark | الوضع الفاتح الدافئ Warm Light | الاستخدام |
| :--- | :---: | :---: | :--- |
| **الأساسي (Sunset Coral-Orange)** | `#FF7A45` | `#FF6B35` | حلقة السعرات، الأزرار الأساسية، الطاقة |
| **الأخضر الزمردي (Vibrant Emerald)** | `#22C58B` | `#10B981` | البروتين، تحقيق الأهداف، الماء والصحة |
| **العنبري الدافئ (Warm Amber)** | `#F59E0B` | `#F59E0B` | الكربوهيدرات الطبيعية والسلاسل |
| **الخلفية (Background)** | `#000000` (أسود نقي AMOLED) | `#FAF6F0` (بيج/كريمي دافئ) | راحة العين وتوفير بطارية شاشات OLED |
| **البطاقات (Surface)** | `#0E100F` / حدود `#242926` | `#FFFFFF` / حدود `#E6DDD0` | مساحات واسعة وبطاقات بزوايا ناعمة `20-24px` |

- **أيقونات موحّدة:** مكتبة واحدة فقط (`lucide_icons_flutter`) عبر السجل الموحّد `DalinIcons` في `lib/theme/app_theme.dart`.
- **حركات سلسة:** حركة دائرية ناعمة لحلقة السعرات وأشرطة الماكروز (`AnimatedCalorieRingCard`) وانتقالات شاشة هادئة (`Fade + Slide`).

---

## الإلهام مفتوح المصدر والتراخيص / Open-Source Inspirations

تم كتابة كامل كود دالين من الصفر بدون نسخ حرفي لأي مشروع آخر، مع الاستلهام المعماري والتصميمي من المشاريع مفتوحة المصدر التالية:

- **[InFit (`Premkumar2910A/infit`)](https://github.com/Premkumar2910A/infit)** — إلهام تصميمي للوضع الداكن النقي AMOLED والألوان الدافئة المتوازنة (بدون نسخ كود).
- **[Calories App (`NotVNT/Calories-App`)](https://github.com/NotVNT/Calories-App)** (MIT License) — إلهام معماري لتكامل Health Connect وتنظيم المزايا النظيف.
- **[FitBook (`brandonp2412/FitBook`)](https://github.com/brandonp2412/FitBook)** (MIT License) — فكرة الخصوصية الكاملة بدون حساب والتسجيل السريع للوجبات بالجرام محلياً.
- **[Open Food Facts (`openfoodfacts/smooth-app`)](https://github.com/openfoodfacts/smooth-app)** (Apache-2.0 License) — التكامل الاختياري مع واجهة Open Food Facts v2 لمنتجات السوبرماركت.
- **[CalorieGoal-App (`Cisco0xf/CalorieGoal-App`)](https://github.com/Cisco0xf/CalorieGoal-App)** (MIT License) — وضوح تتبع الهدف اليومي لحظياً.
- **[OpenNutriTracker (`simonoppowa/OpenNutriTracker`)](https://github.com/simonoppowa/OpenNutriTracker)** و**[FoodTracker (`FoodTrackerPoliBa/FoodTracker`)](https://github.com/FoodTrackerPoliBa/FoodTracker)** (GPL-3.0 License — إلهام معماري وواجهات فقط بدون نسخ أي كود).
