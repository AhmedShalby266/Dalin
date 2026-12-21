# مرحلة 6: ويدجت الشاشة الرئيسية
ويدجت وزن/متبقي بكود Kotlin/XML. بعد التثبيت أضفه من الشاشة الرئيسية وجرّب التحديث من مركز Streak على جهازك الحقيقي.

## خطوات أحمد (سطر واحد)
نزّل dalin-streak-phase6.zip وتأكد أنه في Downloads، ثم الصق في PowerShell:

`cd C:\dalin; if (Test-Path "$env:USERPROFILE\Downloads\dalin-streak-phase6.zip") { Copy-Item pubspec.yaml pubspec.yaml.bak-phase6 -Force; Expand-Archive -Path "$env:USERPROFILE\Downloads\dalin-streak-phase6.zip" -DestinationPath C:\dalin -Force; powershell -ExecutionPolicy Bypass -File tools\streak_apply.ps1; flutter pub get; flutter build apk --release; Get-Item build\app\outputs\flutter-apk\app-release.apk | Select-Object LastWriteTime, Length } else { Write-Host "الملف مش موجود في Downloads" }`

النجاح: وقت APK يتجدد، التثبيت فوق الحالي، ورحلاتك سليمة. صدّر نسخة JSON من التطبيق قبل التثبيت التجريبي.
