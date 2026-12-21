# مرحلة 2: الثيمات واللون والخلفية
Classic/Minimal/Express + منتقي لون + خلفية من المعرض فقط. افتح أيقونة اللوحة في الأعلى للتجربة.

## خطوات أحمد (سطر واحد)
نزّل dalin-streak-phase2.zip وتأكد أنه في Downloads، ثم الصق في PowerShell:

`cd C:\dalin; if (Test-Path "$env:USERPROFILE\Downloads\dalin-streak-phase2.zip") { Copy-Item pubspec.yaml pubspec.yaml.bak-phase2 -Force; Expand-Archive -Path "$env:USERPROFILE\Downloads\dalin-streak-phase2.zip" -DestinationPath C:\dalin -Force; powershell -ExecutionPolicy Bypass -File tools\streak_apply.ps1; flutter pub get; flutter build apk --release; Get-Item build\app\outputs\flutter-apk\app-release.apk | Select-Object LastWriteTime, Length } else { Write-Host "الملف مش موجود في Downloads" }`

النجاح: وقت APK يتجدد، التثبيت فوق الحالي، ورحلاتك سليمة. صدّر نسخة JSON من التطبيق قبل التثبيت التجريبي.
