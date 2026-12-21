# مرحلة 8: قفل البصمة والخطوات والتخزين
قفل بصمة اختياري مطفي افتراضيًا مع زر متابعة دائمًا. لا MANAGE_EXTERNAL_STORAGE ولا READ_STEPS: التخزين الواسع شبه مستحيل القبول في Play لتطبيق تغذية وبديله منتقي النظام، والخطوات الصحية إذن حساس بلا وظيفة حالية في Dalin — توثيق القرار بدل إعلان إذن يعرّض النشر للرفض.

## خطوات أحمد (سطر واحد)
نزّل dalin-streak-phase8.zip وتأكد أنه في Downloads، ثم الصق في PowerShell:

`cd C:\dalin; if (Test-Path "$env:USERPROFILE\Downloads\dalin-streak-phase8.zip") { Copy-Item pubspec.yaml pubspec.yaml.bak-phase8 -Force; Expand-Archive -Path "$env:USERPROFILE\Downloads\dalin-streak-phase8.zip" -DestinationPath C:\dalin -Force; powershell -ExecutionPolicy Bypass -File tools\streak_apply.ps1; flutter pub get; flutter build apk --release; Get-Item build\app\outputs\flutter-apk\app-release.apk | Select-Object LastWriteTime, Length } else { Write-Host "الملف مش موجود في Downloads" }`

النجاح: وقت APK يتجدد، التثبيت فوق الحالي، ورحلاتك سليمة. صدّر نسخة JSON من التطبيق قبل التثبيت التجريبي.
