# مرحلة 1: الحزم الصامتة
11 حزمة بلا تغيير شاشات. flip_board وvideo_player_win في pubspec فقط بلا استيراد أندرويد (الثانية ويندوز فقط). لا تخفيض file_picker/share_plus/intl.

## خطوات أحمد (سطر واحد)
نزّل dalin-streak-phase1.zip وتأكد أنه في Downloads، ثم الصق في PowerShell:

`cd C:\dalin; if (Test-Path "$env:USERPROFILE\Downloads\dalin-streak-phase1.zip") { Copy-Item pubspec.yaml pubspec.yaml.bak-phase1 -Force; Expand-Archive -Path "$env:USERPROFILE\Downloads\dalin-streak-phase1.zip" -DestinationPath C:\dalin -Force; powershell -ExecutionPolicy Bypass -File tools\streak_apply.ps1; flutter pub get; flutter build apk --release; Get-Item build\app\outputs\flutter-apk\app-release.apk | Select-Object LastWriteTime, Length } else { Write-Host "الملف مش موجود في Downloads" }`

النجاح: وقت APK يتجدد، التثبيت فوق الحالي، ورحلاتك سليمة. صدّر نسخة JSON من التطبيق قبل التثبيت التجريبي.
