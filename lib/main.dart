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

/// Design Tokens: 90% crisp neutrals / 10% brand lime accent.
/// Legacy names preserved so untouched screens adopt the calm palette cleanly.
class DalinColors {
  static const bg = Color(0xFF0B0D0C);
  static const surface = Color(0xFF141716);
  static const surfaceElevated = Color(0xFF1B1F1D);
  static const textPrimary = Color(0xFFF3F5F4);
  static const textSecondary = Color(0xFF98A19C);
  static const textMuted = Color(0xFF6B746F);
  static const lime = Color(0xFFB7F026);
  static const limeSoft = Color(0x1AB7F026); // 10% tint
  static const onLime = Color(0xFF0B0D0C);
  static const danger = Color(0xFFE5534B);
  static const dangerSoft = Color(0x1AE5534B);

  // Legacy aliases kept for full backward compatibility.
  static const mint = lime;
  static const mintDark = lime;
  static const mintSoft = limeSoft;
  static const blue = Color(0xFF4D7C0F);
  static const ink = textPrimary;
  static const body = Color(0xFFE4E8E5);
  static const muted = textSecondary;
  static const border = Color(0xFF252A27);
  static const scaffold = bg;
  static const sky = Color(0xFF38BDF8);
  static const glass = surface;
  static const glassBorder = border;
  static const card = surface;
  static const onGold = onLime;
  static const coral = lime;
  static const coralDark = Color(0xFF4D7C0F);
  static const green = lime;

  static const gradient = LinearGradient(
    colors: [lime, lime],
    begin: AlignmentDirectional.topStart,
    end: AlignmentDirectional.bottomEnd,
  );
  static const coralGradient = LinearGradient(
    colors: [lime, lime],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
  static const backdrop = LinearGradient(
    colors: [bg, bg],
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

    final colorScheme = ColorScheme.fromSeed(
      seedColor: DalinColors.lime,
      brightness: Brightness.dark,
    ).copyWith(
      primary: DalinColors.lime,
      onPrimary: DalinColors.onLime,
      secondary: DalinColors.blue,
      surface: DalinColors.surface,
      onSurface: DalinColors.textPrimary,
      onSurfaceVariant: DalinColors.textSecondary,
      primaryContainer: DalinColors.limeSoft,
      onPrimaryContainer: DalinColors.textPrimary,
      error: DalinColors.danger,
      errorContainer: DalinColors.dangerSoft,
      outline: DalinColors.border,
    );

    final dalinTheme = ThemeData(
      colorScheme: colorScheme,
      useMaterial3: true,
      fontFamily: isArabic ? 'Cairo' : null,
      scaffoldBackgroundColor: DalinColors.bg,
      appBarTheme: const AppBarTheme(
        backgroundColor: DalinColors.bg,
        foregroundColor: DalinColors.textPrimary,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        elevation: 0,
        titleTextStyle: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: DalinColors.textPrimary,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: DalinColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(themePrefs.cardRadius),
          side: const BorderSide(color: DalinColors.border),
        ),
        margin: const EdgeInsets.only(bottom: 12),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: DalinColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: DalinColors.surfaceElevated,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: DalinColors.border),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: DalinColors.border,
        thickness: 1,
        space: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: DalinColors.surfaceElevated,
        contentTextStyle: const TextStyle(
          color: DalinColors.textPrimary,
          fontSize: 14,
          height: 1.4,
        ),
        actionTextColor: DalinColors.lime,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: DalinColors.border),
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: DalinColors.surface,
        selectedItemColor: DalinColors.lime,
        unselectedItemColor: DalinColors.textMuted,
        selectedLabelStyle: TextStyle(fontWeight: FontWeight.w700),
        elevation: 0,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: DalinColors.surface,
        selectedColor: DalinColors.limeSoft,
        side: const BorderSide(color: DalinColors.border),
        labelStyle: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: DalinColors.textPrimary,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(999),
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? DalinColors.lime : null,
        ),
        checkColor: const WidgetStatePropertyAll(DalinColors.onLime),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? DalinColors.onLime
              : DalinColors.textSecondary,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? DalinColors.lime
              : DalinColors.surfaceElevated,
        ),
        trackOutlineColor: const WidgetStatePropertyAll(DalinColors.border),
      ),
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w800,
          color: DalinColors.textPrimary,
          height: 1.25,
        ),
        titleLarge: TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.w700,
          color: DalinColors.textPrimary,
        ),
        titleMedium: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: DalinColors.textPrimary,
        ),
        bodyMedium: TextStyle(
          fontSize: 15,
          height: 1.55,
          color: DalinColors.body,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: DalinColors.lime,
          foregroundColor: DalinColors.onLime,
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 15,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: DalinColors.textPrimary,
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          side: const BorderSide(color: DalinColors.border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: DalinColors.lime,
          minimumSize: const Size(48, 44),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: DalinColors.surfaceElevated,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        labelStyle: const TextStyle(
          color: DalinColors.textSecondary,
          fontSize: 14,
        ),
        hintStyle: const TextStyle(
          color: DalinColors.textMuted,
          fontSize: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: DalinColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: DalinColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: DalinColors.lime, width: 1.5),
        ),
      ),
    );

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
      theme: dalinTheme,
      themeMode: ThemeMode.dark,
      darkTheme: dalinTheme,
      home: state.onboardingCompleted
          ? const HomeScreen()
          : const WelcomeScreen(),
    );
  }
}
