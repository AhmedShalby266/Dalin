# إغلاق Google Play بعد دمج Streak — 2026-12-15

## الأذونات المعلنة بعد كل المراحل (راجع المانيفست النهائي)
- POST_NOTIFICATIONS, RECEIVE_BOOT_COMPLETED, VIBRATE (تذكيرات محلية)
- WAKE_LOCK (تركيز فقط)
- USE_BIOMETRIC / USE_FINGERPRINT (قفل اختياري)
- INTERNET (موجود أصلًا، غير مستخدم فعليًا — يُنصح بحذفه قبل النشر)
- غير معلنة عمدًا: MANAGE_EXTERNAL_STORAGE, READ_STEPS, USE_EXACT_ALARM/SCHEDULE_EXACT_ALARM

## Data safety
- لا جمع بيانات، لا مشاركة، لا شبكة من الحزم المدمجة؛ كل البيانات محلية.
- الصور: خلفية من المعرض وبطاقة تُحفظ في المعرض بطلب المستخدم فقط.
- الإشعارات محلية بالكامل.

## GPL
- LICENSE وNOTICE في جذر المشروع وإسناد داخل التطبيق.
- إتاحة مصدر Dalin بشروط GPLv3 عند التوزيع.

## أسئلة لأحمد قبل أي إعلان Play
1. تعارض AdMob: أي تطبيق تخصه الإعلانات الحية؟ لا تُحسم إعلانات «لا إعلانات» قبل إجابته.
2. حذف إذن INTERNET غير المستخدم؟
3. إزالة رحلة أحمد المزروعة من نسخة النشر وسياسة خصوصية منشورة برابط عام.

## بناء AAB تجريبي
`cd C:\dalin; flutter build appbundle --release; Get-Item build\app\outputs\bundle\release\app-release.aab | Select-Object LastWriteTime, Length`
