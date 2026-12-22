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

/// Design Tokens: True AMOLED Pure Black (#000000) + Warm Sunset Orange (#FF7A45)
/// & Vibrant Emerald (#22C58B). Legacy names preserved for backward compatibility
/// while new and updated screens also read `AppTheme.tokens(context)` for Light/Dark switching.
class DalinColors {
  static const bg = AppPalette.darkBg; // #000000 Pure AMOLED
  static const surface = AppPalette.darkSurface; // #0E100F
  static const surfaceElevated = AppPalette.darkSurfaceElevated; // #171B19
  static const textPrimary = AppPalette.darkTextPrimary; // #F8F6F2
  static const textSecondary = AppPalette.darkTextSecondary; // #A5ABA7
  static const textMuted = AppPalette.darkTextMuted; // #6D7570
  static const lime = AppPalette.primaryDark; // #FF7A45 Sunset Coral-Orange
  static const limeSoft = AppPalette.primarySoftDark; // 14% warm tint
  static const onLime = AppPalette.onPrimaryDark; // #0A0A0A
  static const emerald = AppPalette.emeraldDark; // #22C58B Vibrant Emerald
  static const emeraldSoft = AppPalette.emeraldSoftDark;
  static const amber = AppPalette.amber; // #F59E0B Warm Amber
  static const danger = AppPalette.danger;
  static const dangerSoft = AppPalette.dangerSoft;

  // Legacy aliases kept for full backward compatibility.
  static const mint = emerald;
  static const mintDark = AppPalette.emeraldLight;
  static const mintSoft = emeraldSoft;
  static const blue = AppPalette.emeraldLight;
  static const ink = textPrimary;
  static const body = Color(0xFFEAE7E1);
  static const muted = textSecondary;
  static const border = AppPalette.darkBorder; // #242926
  static const scaffold = bg;
  static const sky = Color(0xFF38BDF8);
  static const glass = surface;
  static const glassBorder = border;
  static const card = surface;
  static const onGold = onLime;
  static const coral = lime;
  static const coralDark = AppPalette.primaryLight;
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
