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

/// Design Tokens: Warm Cream Light (#FAF6F0) + Sunset Coral-Orange (#FF6B35)
/// & Vibrant Emerald (#10B981) as the default identity. Screens also read
/// `AppTheme.tokens(context)` for instant AMOLED Dark (#000000) switching.
class DalinColors {
  static const bg = AppPalette.lightBg; // #FAF6F0 Warm Cream Beige
  static const surface = AppPalette.lightSurface; // #FFFFFF Crisp Warm White
  static const surfaceElevated = AppPalette.lightSurfaceElevated; // #F2EBE0
  static const textPrimary = AppPalette.lightTextPrimary; // #1C1917 Espresso Ink
  static const textSecondary = AppPalette.lightTextSecondary; // #57534E
  static const textMuted = AppPalette.lightTextMuted; // #8C857B
  static const lime = AppPalette.primaryLight; // #FF6B35 Sunset Coral-Orange
  static const limeSoft = AppPalette.primarySoftLight; // 10% warm tint
  static const onLime = AppPalette.onPrimaryLight; // #FFFFFF
  static const emerald = AppPalette.emeraldLight; // #10B981 Vibrant Emerald
  static const emeraldSoft = AppPalette.emeraldSoftLight;
  static const amber = AppPalette.amber; // #F59E0B Warm Amber
  static const danger = AppPalette.danger;
  static const dangerSoft = AppPalette.dangerSoft;

  // Legacy aliases kept for full backward compatibility.
  static const mint = emerald;
  static const mintDark = AppPalette.emeraldLight;
  static const mintSoft = emeraldSoft;
  static const blue = AppPalette.emeraldLight;
  static const ink = textPrimary;
  static const body = textSecondary;
  static const muted = textSecondary;
  static const border = AppPalette.lightBorder; // #E6DDD0
  static const scaffold = bg;
  static const sky = Color(0xFF0284C7);
  static const glass = surface;
  static const glassBorder = border;
  static const card = surface;
  static const onGold = onLime;
  static const coral = lime;
  static const coralDark = Color(0xFFE55320);
  static const green = emerald;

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
  static const backdrop = LinearGradient(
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
