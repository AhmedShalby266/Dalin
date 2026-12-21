/// Arabic / English strings for the whole app.
/// Add a key here and in both languages whenever a new label is needed.

class Strings {
  Strings(this.lang);
  final String lang; // 'ar' or 'en'

  static const Map<String, Map<String, String>> _t = {
    'appTitle': {'ar': 'متابِع التغذية الاقتصادي', 'en': 'Economic Nutrition Tracker'},
    'appName': {'ar': 'دالين', 'en': 'Dalin'},
    'decemberPlan': {'ar': 'خطة ديسمبر 2026', 'en': 'December 2026 plan'},
    'launchPhase': {'ar': 'مرحلة الانطلاق', 'en': 'Launch phase'},
    'today': {'ar': 'اليومي', 'en': 'Today'},
    'progress': {'ar': 'المتابعة', 'en': 'Progress'},
    'guide': {'ar': 'البدائل', 'en': 'Guide'},
    'settings': {'ar': 'الإعدادات', 'en': 'Settings'},
    'journey': {'ar': 'الرحلة', 'en': 'Journey'},
    'journeys': {'ar': 'الرحلات', 'en': 'Journeys'},
    'allJourneys': {'ar': 'كل الرحلات', 'en': 'All journeys'},
    'newJourney': {'ar': 'رحلة جديدة', 'en': 'New journey'},
    'startNewJourney': {'ar': 'بدء رحلة جديدة', 'en': 'Start a new journey'},
    'completeJourney': {'ar': 'إنهاء الرحلة', 'en': 'Finish journey'},
    'reopenJourney': {'ar': 'إعادة فتح الرحلة', 'en': 'Reopen journey'},
    'deleteJourney': {'ar': 'حذف الرحلة', 'en': 'Delete journey'},
    'confirmDelete': {'ar': 'هل أنت متأكد من الحذف؟', 'en': 'Are you sure you want to delete?'},
    'cancel': {'ar': 'إلغاء', 'en': 'Cancel'},
    'save': {'ar': 'حفظ', 'en': 'Save'},
    'delete': {'ar': 'حذف', 'en': 'Delete'},
    'close': {'ar': 'إغلاق', 'en': 'Close'},
    'confirm': {'ar': 'تأكيد', 'en': 'Confirm'},
    'currentWeight': {'ar': 'الوزن الحالي', 'en': 'Current weight'},
    'startWeight': {'ar': 'وزن البداية', 'en': 'Start weight'},
    'targetWeight': {'ar': 'الوزن المستهدف', 'en': 'Target weight'},
    'remaining': {'ar': 'المتبقي للهدف', 'en': 'Remaining to goal'},
    'lost': {'ar': 'خسارة سابقة', 'en': 'Lost so far'},
    'ofJourney': {'ar': 'من الرحلة الكلية', 'en': 'of the whole journey'},
    'journeyStart': {'ar': 'البداية', 'en': 'Start'},
    'dailyNeeds': {'ar': 'احتياجك اليومي (حسب وزنك الحالي)', 'en': 'Your daily needs (based on your current weight)'},
    'noCalorieObsession': {'ar': 'بدون هوس السعرات', 'en': 'No calorie obsession'},
    'protein': {'ar': 'البروتين', 'en': 'Protein'},
    'naturalFat': {'ar': 'الدهون الطبيعية', 'en': 'Natural fats'},
    'naturalCarb': {'ar': 'الكارب الطبيعي', 'en': 'Natural carbs'},
    'proteinHint': {'ar': 'جم/كجم', 'en': 'g/kg'},
    'fatHint': {'ar': 'سمن/زبدة/بيض', 'en': 'Ghee / butter / eggs'},
    'carbHint': {'ar': 'بطاطا/أرز/فاكهة', 'en': 'Potato / rice / fruit'},
    'portionsToday': {'ar': 'عدّاد الحصص التقديري اليوم', 'en': 'Estimated portions today'},
    'proteinPortions': {'ar': 'حصص البروتين (الحصة ≈ 20-25 جم)', 'en': 'Protein portions (1 portion ≈ 20–25 g)'},
    'proteinPortionsHint': {'ar': 'مثال: 3 بيضات أو ربع فرخة أو 100جم لحم/كبدة', 'en': 'Example: 3 eggs, a quarter chicken, or 100 g meat/liver'},
    'carbPortions': {'ar': 'حصص الكارب الطبيعي (الحصة ≈ 35-45 جم)', 'en': 'Natural carb portions (1 portion ≈ 35–45 g)'},
    'carbPortionsHint': {'ar': 'مثال: حبة بطاطا متوسطة أو 5 ملاعق أرز أو 2 فاكهة', 'en': 'Example: a medium sweet potato, 5 spoons of rice, or 2 fruits'},
    'fatPortions': {'ar': 'حصص الدهون الطبيعية (الحصة ≈ 10-12 جم)', 'en': 'Natural fat portions (1 portion ≈ 10–12 g)'},
    'fatPortionsHint': {'ar': 'مثال: ملعقة صغيرة سمن بلدي/زبدة أو صفار البيض', 'en': 'Example: a small spoon of baladi ghee/butter or egg yolk'},
    'reset': {'ar': 'تصفير', 'en': 'Reset'},
    'mealsToday': {'ar': 'خطة الوجبات الاقتصادية لليوم', 'en': 'Today’s budget meal plan'},
    'tapAlternative': {'ar': 'اضغط "بديل" للتغيير', 'en': 'Tap “Alternative” to change'},
    'alternative': {'ar': 'بديل', 'en': 'Alternative'},
    'done': {'ar': 'تم', 'en': 'Done'},
    'dailyHabits': {'ar': 'العادات اليومية والالتزام', 'en': 'Daily habits & commitment'},
    'water': {'ar': 'شرب الماء', 'en': 'Drinking water'},
    'waterGoal': {'ar': 'الهدف: 8 - 10 أكواب', 'en': 'Goal: 8–10 cups'},
    'cups': {'ar': 'أكواب', 'en': 'cups'},
    'noSeedOils': {'ar': 'تجنب الزيوت النباتية المكررة والمقليات', 'en': 'Avoid refined seed oils and fried food'},
    'noSeedOilsHint': {'ar': 'الاعتماد على السمن البلدي/الزبدة أو الشوي والسلق', 'en': 'Use baladi ghee/butter, grilling or boiling instead'},
    'noAddedSugar': {'ar': 'الاعتماد على الكارب الطبيعي بدون سكر مصنّع', 'en': 'Natural carbs with no added sugar'},
    'noAddedSugarHint': {'ar': 'فاكهة موسمية، بطاطا، بطاطس، أرز بدون حلويات', 'en': 'Seasonal fruit, sweet potato, potato, rice — no sweets'},
    'workout': {'ar': 'إتمام التمرين أو المشي النشيط (30-45 دقيقة)', 'en': 'Finish the workout or a brisk walk (30–45 min)'},
    'workoutHint': {'ar': 'الحفاظ على الكتلة العضلية ورفع معدل الحرق', 'en': 'Keep muscle mass and raise the burn rate'},
    'compliance': {'ar': 'الالتزام', 'en': 'Compliance'},
    'logDay': {'ar': 'سجل متابعة يوم', 'en': 'Daily log for'},
    'addWeight': {'ar': 'تسجيل قياس وزن جديد', 'en': 'Log a new weigh-in'},
    'date': {'ar': 'التاريخ', 'en': 'Date'},
    'weight': {'ar': 'الوزن (كجم)', 'en': 'Weight (kg)'},
    'waistOptional': {'ar': 'محيط الخصر (سم) - اختياري', 'en': 'Waist (cm) — optional'},
    'energy': {'ar': 'مستوى الطاقة والشبع', 'en': 'Energy & fullness level'},
    'noteOptional': {'ar': 'ملاحظات (اختياري)', 'en': 'Notes (optional)'},
    'saveReading': {'ar': 'حفظ القراءة وتحديث الاحتياجات', 'en': 'Save reading & update needs'},
    'weightHistory': {'ar': 'سجل القياسات والمحطات', 'en': 'Measurements & milestones'},
    'weightChart': {'ar': 'منحنى تطور الوزن', 'en': 'Weight progress chart'},
    'chartHint': {'ar': 'يوضح النزول من وزن البداية حتى الآن والهدف.', 'en': 'Shows the drop from the start weight until now, and the goal.'},
    'noEntriesYet': {'ar': 'لا توجد قياسات بعد.', 'en': 'No measurements yet.'},
    'energyStart': {'ar': 'بداية الرحلة', 'en': 'Journey start'},
    'energyExcellent': {'ar': 'ممتازة ومستقرة', 'en': 'Excellent and stable'},
    'energyVeryGood': {'ar': 'جيدة جداً', 'en': 'Very good'},
    'energyAverage': {'ar': 'متوسطة / جوع بسيط', 'en': 'Average / slight hunger'},
    'energyTired': {'ar': 'إرهاق / يحتاج تعديل', 'en': 'Tired / needs adjustment'},
    'guideTitle': {'ar': 'دليل التسوق والبدائل الاقتصادية الذكية', 'en': 'Smart budget shopping & swaps guide'},
    'guideSubtitle': {'ar': 'بروتين كافٍ + دهون طبيعية + كارب طبيعي، بأرخص المصادر المتاحة في السوق المصري.', 'en': 'Enough protein + natural fats + natural carbs, from the cheapest sources in the Egyptian market.'},
    'all': {'ar': 'الكل', 'en': 'All'},
    'portion': {'ar': 'الحصة', 'en': 'Portion'},
    'settingsTitle': {'ar': 'إعدادات الخطة والهدف', 'en': 'Plan & goal settings'},
    'activity': {'ar': 'مستوى النشاط والتمرين', 'en': 'Activity & training level'},
    'activityLight': {'ar': 'نشاط خفيف / مشي 3 أيام أسبوعياً', 'en': 'Light activity / walking 3 days a week'},
    'activityModerate': {'ar': 'تمرين متوسط 3-4 أيام أسبوعياً', 'en': 'Moderate training 3–4 days a week'},
    'activityHigh': {'ar': 'تمرين مقاومة/جيم 5 أيام أسبوعياً', 'en': 'Resistance / gym training 5 days a week'},
    'backup': {'ar': 'حفظ ونقل بياناتك (النسخ الاحتياطي)', 'en': 'Save & move your data (backup)'},
    'backupHint': {'ar': 'بياناتك محفوظة على جهازك. يمكنك تصدير نسخة احتياطية أو فتحها في Excel (CSV).', 'en': 'Your data is saved on your device. Export a backup or open it in Excel (CSV).'},
    'exportJson': {'ar': 'تصدير JSON', 'en': 'Export JSON'},
    'exportCsv': {'ar': 'تصدير CSV (Excel)', 'en': 'Export CSV (Excel)'},
    'importJson': {'ar': 'استيراد نسخة احتياطية (ملف JSON)', 'en': 'Import a backup (JSON file)'},
    'importSuccess': {'ar': 'تم الاستيراد بنجاح', 'en': 'Imported successfully'},
    'importFailed': {'ar': 'تعذّر استيراد الملف. تأكد أنه نسخة احتياطية صحيحة.', 'en': 'Could not import the file. Make sure it is a valid backup.'},
    'resetJourney': {'ar': 'إعادة ضبط بيانات الرحلة للقيم الافتراضية', 'en': 'Reset this journey’s data to defaults'},
    'resetConfirm': {'ar': 'هل أنت متأكد من مسح كل السجلات الجديدة والعودة لنقطة البداية؟', 'en': 'Are you sure you want to erase the new records and go back to the starting point?'},
    'resetDone': {'ar': 'تمت إعادة الضبط', 'en': 'Reset done'},
    'journeyName': {'ar': 'اسم صاحب الرحلة', 'en': 'Journey owner’s name'},
    'name': {'ar': 'الاسم', 'en': 'Name'},
    'startDate': {'ar': 'تاريخ البداية', 'en': 'Start date'},
    'language': {'ar': 'اللغة', 'en': 'Language'},
    'saved': {'ar': 'تم الحفظ بنجاح', 'en': 'Saved successfully'},
    'selectJourney': {'ar': 'اختر الرحلة', 'en': 'Choose a journey'},
    'completed': {'ar': 'مكتملة', 'en': 'Completed'},
    'active': {'ar': 'نشطة', 'en': 'Active'},
    'kg': {'ar': 'كجم', 'en': 'kg'},
    'g': {'ar': 'جم', 'en': 'g'},
    'cannotDeleteLast': {'ar': 'لا يمكن حذف الرحلة الوحيدة المتبقية.', 'en': 'You cannot delete the only remaining journey.'},
    'journeyCompleted': {'ar': 'تم إنهاء الرحلة. بياناتها محفوظة ويمكن إعادة فتحها.', 'en': 'Journey finished. Its data is saved and it can be reopened.'},
    'journeyReopened': {'ar': 'تمت إعادة فتح الرحلة.', 'en': 'Journey reopened.'},
    'journeyCreated': {'ar': 'تم إنشاء الرحلة الجديدة.', 'en': 'New journey created.'},
    'journeyDeleted': {'ar': 'تم حذف الرحلة.', 'en': 'Journey deleted.'},
    'enterName': {'ar': 'اكتب الاسم', 'en': 'Enter a name'},
    'enterWeight': {'ar': 'اكتب الوزن', 'en': 'Enter the weight'},
    'invalidNumber': {'ar': 'اكتب رقماً صحيحاً', 'en': 'Enter a valid number'},
    'chooseDate': {'ar': 'اختر التاريخ', 'en': 'Choose a date'},
    'settingsSaved': {'ar': 'تم حفظ التعديلات', 'en': 'Changes saved'},
    'waist': {'ar': 'الخصر', 'en': 'Waist'},
    'cm': {'ar': 'سم', 'en': 'cm'},
    'goalLine': {'ar': 'الهدف', 'en': 'Goal'},
    'saveChanges': {'ar': 'حفظ التعديلات', 'en': 'Save changes'},
    'exportDone': {'ar': 'تم إنشاء ملف التصدير', 'en': 'Export file created'},
    'newJourneyHint': {'ar': 'كل رحلة مستقلة: قياساتها وسجلاتها اليومية منفصلة، وبدء رحلة جديدة لا يمسح أي رحلة أخرى.', 'en': 'Every journey is independent: its measurements and daily logs are separate, and starting a new journey never deletes another one.'},
    'aboutTitle': {'ar': 'عن دالين', 'en': 'About Dalin'},
    'aboutBody': {'ar': 'دالين — متابِع التغذية الاقتصادي. خطة ديسمبر 2026 ببروتين كافٍ ودهون طبيعية وكارب طبيعي، بأرخص المصادر المتاحة.', 'en': 'Dalin — the economic nutrition tracker. December 2026 plan: enough protein, natural fats and natural carbs, from the cheapest available sources.'},
  };

  String t(String key) => _t[key]?[lang] ?? _t[key]?['ar'] ?? key;

  String energyLabel(String code) {
    switch (code) {
      case 'start':
        return t('energyStart');
      case 'excellent':
        return t('energyExcellent');
      case 'very_good':
        return t('energyVeryGood');
      case 'average':
        return t('energyAverage');
      case 'tired':
        return t('energyTired');
      default:
        return t('energyExcellent');
    }
  }

  String activityLabel(String code) {
    switch (code) {
      case 'light':
        return t('activityLight');
      case 'high':
        return t('activityHigh');
      case 'moderate':
      default:
        return t('activityModerate');
    }
  }
}
