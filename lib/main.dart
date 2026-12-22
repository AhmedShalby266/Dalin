// DALIN-HOME-V11: initializes Firebase AuthService cleanly on startup (2026-12-19).
// DALIN-HOME-V7: impeccable mobile theme tokens, clean M3 surfaces & touch ergonomics (2026-12-19).
// DALIN-HOME-V6: calm neutral tokens, lime accent (2026-12-19).
// DALIN-CALC-V3: shipped complete with calculator + Lucide icons (2026-12-17).
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'screens/home_screen.dart';
import 'screens/welcome_screen.dart';
import 'services/auth_service.dart';
import 'state/app_state.dart';
import 'streak/hive_mirror.dart';
import 'streak/lock_gate.dart';
import 'streak/reminders.dart';
import 'streak/theme_prefs.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AuthService.instance.init();
  final state = await AppState.load();
  final themePrefs = await ThemePrefs.load();
  await HiveMirror.initAndMirror();
  await Reminders.init();
  runApp(
    AppStateScope(
      state: state,
      child: ChangeNotifierProvider.value(
        value: themePrefs,
        child: const LockGate(child: DalinApp()),
      ),
    ),
  );
}

/// Reactive Design Tokens bridged to `AppPalette` so every screen across Dalin
/// switches seamlessly between Warm Cream Light (#FAF6F0) and AMOLED Dark (#000000).
class DalinColors {
  static bool _isDark = false;

  static void apply({required bool isDark}) {
    _isDark = isDark;
  }

  static bool get isDark => _isDark;

  static Color get bg => _isDark ? AppPalette.darkBg : AppPalette.lightBg;
  static Color get surface =>
      _isDark ? AppPalette.darkSurface : AppPalette.lightSurface;
  static Color get surfaceElevated => _isDark
      ? AppPalette.darkSurfaceElevated
      : AppPalette.lightSurfaceElevated;
  static Color get textPrimary =>
      _isDark ? AppPalette.darkTextPrimary : AppPalette.lightTextPrimary;
  static Color get textSecondary =>
      _isDark ? AppPalette.darkTextSecondary : AppPalette.lightTextSecondary;
  static Color get textMuted =>
      _isDark ? AppPalette.darkTextMuted : AppPalette.lightTextMuted;
  static Color get lime =>
      _isDark ? AppPalette.primaryDark : AppPalette.primaryLight;
  static Color get limeSoft =>
      _isDark ? AppPalette.primarySoftDark : AppPalette.primarySoftLight;
  static Color get onLime =>
      _isDark ? AppPalette.onPrimaryDark : AppPalette.onPrimaryLight;
  static Color get emerald =>
      _isDark ? AppPalette.emeraldDark : AppPalette.emeraldLight;
  static Color get emeraldSoft =>
      _isDark ? AppPalette.emeraldSoftDark : AppPalette.emeraldSoftLight;
  static const Color amber = AppPalette.amber;
  static const Color danger = AppPalette.danger;
  static const Color dangerSoft = AppPalette.dangerSoft;

  // Legacy aliases kept for full backward compatibility.
  static Color get mint => emerald;
  static const Color mintDark = AppPalette.emeraldLight;
  static Color get mintSoft => emeraldSoft;
  static const Color blue = AppPalette.emeraldLight;
  static Color get ink => textPrimary;
  static Color get body => textSecondary;
  static Color get muted => textSecondary;
  static Color get border =>
      _isDark ? AppPalette.darkBorder : AppPalette.lightBorder;
  static Color get scaffold => bg;
  static Color get sky =>
      _isDark ? const Color(0xFF38BDF8) : const Color(0xFF0284C7);
  static Color get glass => surface;
  static Color get glassBorder => border;
  static Color get card => surface;
  static Color get onGold => onLime;
  static Color get coral => lime;
  static const Color coralDark = Color(0xFFE55320);
  static Color get green => emerald;

  static const gradient = LinearGradient(
    colors: [AppPalette.primaryLight, AppPalette.primaryDark],
    begin: AlignmentDirectional.topStart,
    end: AlignmentDirectional.bottomEnd,
  );
  static const coralGradient = LinearGradient(
    colors: [AppPalette.primaryLight, AppPalette.amber],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
  static LinearGradient get backdrop => LinearGradient(
        colors: [bg, surface],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      );
}

class DalinApp extends StatelessWidget {
  const DalinApp({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final themePrefs = context.watch<ThemePrefs>();
    final isArabic = state.language == 'ar';
    final platformDark =
        MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    final effectiveDark = switch (themePrefs.themeMode) {
      ThemeMode.dark => true,
      ThemeMode.light => false,
      ThemeMode.system => platformDark,
    };
    DalinColors.apply(isDark: effectiveDark);

    return MaterialApp(
      title: 'Dalin',
      debugShowCheckedModeBanner: false,
      locale: Locale(state.language),
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: AppTheme.warmLight(
        isArabic: isArabic,
        cardRadius: themePrefs.cardRadius,
      ),
      darkTheme: AppTheme.amoledDark(
        isArabic: isArabic,
        cardRadius: themePrefs.cardRadius,
      ),
      themeMode: themePrefs.themeMode,
      home: state.onboardingCompleted
          ? const HomeScreen()
          : const WelcomeScreen(),
    );
  }
}
