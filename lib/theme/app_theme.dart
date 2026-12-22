import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Dalin Design System & Visual Identity.
///
/// Core 4-color palette (HEX):
/// 1. Sunset Coral-Orange: `#FF6B35` (Dark AMOLED variant: `#FF7A45`) — energy, calories, primary CTA
/// 2. Vibrant Emerald:     `#10B981` (Dark AMOLED variant: `#22C58B`) — protein, goals, hydration, success
/// 3. Warm Amber:          `#F59E0B` — natural carbs, streaks, highlights
/// 4. Surface Neutrals:
///    - AMOLED Pure Dark:  `#000000` bg, `#0E100F` surface, `#171B19` elevated, `#242926` border
///    - Warm Cream Light:  `#FAF6F0` bg, `#FFFFFF` surface, `#F2EBE0` elevated, `#E6DDD0` border
class AppPalette {
  const AppPalette._();

  // ---- Brand & Semantic Core (HEX) ----
  static const Color primaryLight = Color(0xFFFF6B35); // Sunset Coral-Orange
  static const Color primaryDark = Color(0xFFFF7A45); // Vivid Sunset Orange on AMOLED
  static const Color primarySoftDark = Color(0x24FF7A45);
  static const Color primarySoftLight = Color(0x1AFF6B35);

  static const Color emeraldLight = Color(0xFF10B981); // Vibrant Emerald
  static const Color emeraldDark = Color(0xFF22C58B); // Luminous Emerald on AMOLED
  static const Color emeraldSoftDark = Color(0x2122C58B);
  static const Color emeraldSoftLight = Color(0x1A10B981);

  static const Color amber = Color(0xFFF59E0B); // Warm Amber (carbs & streaks)
  static const Color amberSoftDark = Color(0x21F59E0B);
  static const Color amberSoftLight = Color(0x1AF59E0B);

  static const Color danger = Color(0xFFEF4444);
  static const Color dangerSoft = Color(0x1FEF4444);

  // ---- Pure AMOLED Dark Surfaces ----
  static const Color darkBg = Color(0xFF000000); // True #000000 AMOLED Black
  static const Color darkSurface = Color(0xFF0E100F);
  static const Color darkSurfaceElevated = Color(0xFF171B19);
  static const Color darkBorder = Color(0xFF242926);
  static const Color darkTextPrimary = Color(0xFFF8F6F2);
  static const Color darkTextSecondary = Color(0xFFA5ABA7);
  static const Color darkTextMuted = Color(0xFF6D7570);
  static const Color onPrimaryDark = Color(0xFF0A0A0A);

  // ---- Warm Sand / Cream Light Surfaces ----
  static const Color lightBg = Color(0xFFFAF6F0); // Warm Cream Beige
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceElevated = Color(0xFFF2EBE0);
  static const Color lightBorder = Color(0xFFE6DDD0);
  static const Color lightTextPrimary = Color(0xFF1C1917);
  static const Color lightTextSecondary = Color(0xFF57534E);
  static const Color lightTextMuted = Color(0xFF8C857B);
  static const Color onPrimaryLight = Color(0xFFFFFFFF);
}

/// Unified linear icon registry using exclusively `lucide_icons_flutter`
/// so every screen shares a single stroke weight and visual language.
class DalinIcons {
  const DalinIcons._();

  static const IconData home = LucideIcons.home;
  static const IconData progress = LucideIcons.barChart3;
  static const IconData meals = LucideIcons.utensils;
  static const IconData settings = LucideIcons.settings;

  static const IconData calories = LucideIcons.flame;
  static const IconData protein = LucideIcons.egg;
  static const IconData carbs = LucideIcons.wheat;
  static const IconData fat = LucideIcons.droplets;
  static const IconData water = LucideIcons.glassWater;
  static const IconData steps = LucideIcons.footprints;
  static const IconData target = LucideIcons.target;
  static const IconData weight = LucideIcons.scale;
  static const IconData trendDown = LucideIcons.trendingDown;

  static const IconData recipes = LucideIcons.salad;
  static const IconData shopping = LucideIcons.layoutGrid;
  static const IconData foodDb = LucideIcons.utensils;
  static const IconData fasting = LucideIcons.clock;
  static const IconData sleep = LucideIcons.moon;
  static const IconData calculator = LucideIcons.calculator;
  static const IconData heart = LucideIcons.heartPulse;
  static const IconData calendar = LucideIcons.calendar;
  static const IconData calendarCheck = LucideIcons.calendarCheck;
  static const IconData sync = LucideIcons.zap;
  static const IconData workout = LucideIcons.dumbbell;
  static const IconData naturalFood = LucideIcons.leaf;
  static const IconData noSugar = LucideIcons.ban;

  static const IconData add = LucideIcons.plus;
  static const IconData remove = LucideIcons.minus;
  static const IconData check = LucideIcons.check;
  static const IconData checkCircle = LucideIcons.checkCircle2;
  static const IconData delete = LucideIcons.trash2;
  static const IconData lightMode = LucideIcons.sun;
  static const IconData darkMode = LucideIcons.moon;
  static const IconData bell = LucideIcons.bell;
  static const IconData user = LucideIcons.user;
  static const IconData chevronLeft = LucideIcons.chevronLeft;
  static const IconData chevronRight = LucideIcons.chevronRight;
}

/// Theme-adaptive color tokens exposed via `Theme.of(context).extension<DalinThemeTokens>()`.
class DalinThemeTokens extends ThemeExtension<DalinThemeTokens> {
  const DalinThemeTokens({
    required this.isDark,
    required this.bg,
    required this.surface,
    required this.surfaceElevated,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.primary,
    required this.primarySoft,
    required this.onPrimary,
    required this.emerald,
    required this.emeraldSoft,
    required this.amber,
    required this.amberSoft,
    required this.danger,
    required this.dangerSoft,
  });

  final bool isDark;
  final Color bg;
  final Color surface;
  final Color surfaceElevated;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color primary;
  final Color primarySoft;
  final Color onPrimary;
  final Color emerald;
  final Color emeraldSoft;
  final Color amber;
  final Color amberSoft;
  final Color danger;
  final Color dangerSoft;

  LinearGradient get heroGradient => LinearGradient(
        begin: AlignmentDirectional.topStart,
        end: AlignmentDirectional.bottomEnd,
        colors: isDark
            ? [
                primary.withValues(alpha: 0.16),
                surface,
                emerald.withValues(alpha: 0.08),
              ]
            : [
                primary.withValues(alpha: 0.12),
                surface,
                emerald.withValues(alpha: 0.07),
              ],
      );

  static const amoledDark = DalinThemeTokens(
    isDark: true,
    bg: AppPalette.darkBg,
    surface: AppPalette.darkSurface,
    surfaceElevated: AppPalette.darkSurfaceElevated,
    border: AppPalette.darkBorder,
    textPrimary: AppPalette.darkTextPrimary,
    textSecondary: AppPalette.darkTextSecondary,
    textMuted: AppPalette.darkTextMuted,
    primary: AppPalette.primaryDark,
    primarySoft: AppPalette.primarySoftDark,
    onPrimary: AppPalette.onPrimaryDark,
    emerald: AppPalette.emeraldDark,
    emeraldSoft: AppPalette.emeraldSoftDark,
    amber: AppPalette.amber,
    amberSoft: AppPalette.amberSoftDark,
    danger: AppPalette.danger,
    dangerSoft: AppPalette.dangerSoft,
  );

  static const warmLight = DalinThemeTokens(
    isDark: false,
    bg: AppPalette.lightBg,
    surface: AppPalette.lightSurface,
    surfaceElevated: AppPalette.lightSurfaceElevated,
    border: AppPalette.lightBorder,
    textPrimary: AppPalette.lightTextPrimary,
    textSecondary: AppPalette.lightTextSecondary,
    textMuted: AppPalette.lightTextMuted,
    primary: AppPalette.primaryLight,
    primarySoft: AppPalette.primarySoftLight,
    onPrimary: AppPalette.onPrimaryLight,
    emerald: AppPalette.emeraldLight,
    emeraldSoft: AppPalette.emeraldSoftLight,
    amber: AppPalette.amber,
    amberSoft: AppPalette.amberSoftLight,
    danger: AppPalette.danger,
    dangerSoft: AppPalette.dangerSoft,
  );

  @override
  DalinThemeTokens copyWith({
    bool? isDark,
    Color? bg,
    Color? surface,
    Color? surfaceElevated,
    Color? border,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? primary,
    Color? primarySoft,
    Color? onPrimary,
    Color? emerald,
    Color? emeraldSoft,
    Color? amber,
    Color? amberSoft,
    Color? danger,
    Color? dangerSoft,
  }) {
    return DalinThemeTokens(
      isDark: isDark ?? this.isDark,
      bg: bg ?? this.bg,
      surface: surface ?? this.surface,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      border: border ?? this.border,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      primary: primary ?? this.primary,
      primarySoft: primarySoft ?? this.primarySoft,
      onPrimary: onPrimary ?? this.onPrimary,
      emerald: emerald ?? this.emerald,
      emeraldSoft: emeraldSoft ?? this.emeraldSoft,
      amber: amber ?? this.amber,
      amberSoft: amberSoft ?? this.amberSoft,
      danger: danger ?? this.danger,
      dangerSoft: dangerSoft ?? this.dangerSoft,
    );
  }

  @override
  DalinThemeTokens lerp(ThemeExtension<DalinThemeTokens>? other, double t) {
    if (other is! DalinThemeTokens) return this;
    return DalinThemeTokens(
      isDark: t < 0.5 ? isDark : other.isDark,
      bg: Color.lerp(bg, other.bg, t) ?? bg,
      surface: Color.lerp(surface, other.surface, t) ?? surface,
      surfaceElevated:
          Color.lerp(surfaceElevated, other.surfaceElevated, t) ?? surfaceElevated,
      border: Color.lerp(border, other.border, t) ?? border,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t) ?? textPrimary,
      textSecondary:
          Color.lerp(textSecondary, other.textSecondary, t) ?? textSecondary,
      textMuted: Color.lerp(textMuted, other.textMuted, t) ?? textMuted,
      primary: Color.lerp(primary, other.primary, t) ?? primary,
      primarySoft: Color.lerp(primarySoft, other.primarySoft, t) ?? primarySoft,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t) ?? onPrimary,
      emerald: Color.lerp(emerald, other.emerald, t) ?? emerald,
      emeraldSoft: Color.lerp(emeraldSoft, other.emeraldSoft, t) ?? emeraldSoft,
      amber: Color.lerp(amber, other.amber, t) ?? amber,
      amberSoft: Color.lerp(amberSoft, other.amberSoft, t) ?? amberSoft,
      danger: Color.lerp(danger, other.danger, t) ?? danger,
      dangerSoft: Color.lerp(dangerSoft, other.dangerSoft, t) ?? dangerSoft,
    );
  }
}

/// Smooth fade + gentle vertical slide page transition for all routes.
class _SmoothPageTransitionsBuilder extends PageTransitionsBuilder {
  const _SmoothPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.03),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );
  }
}

/// Builds both AMOLED Pure Dark (#000000) and Warm Cream Light (#FAF6F0) themes.
class AppTheme {
  const AppTheme._();

  static DalinThemeTokens tokens(BuildContext context) {
    return Theme.of(context).extension<DalinThemeTokens>() ??
        (Theme.of(context).brightness == Brightness.dark
            ? DalinThemeTokens.amoledDark
            : DalinThemeTokens.warmLight);
  }

  static ThemeData amoledDark({
    required bool isArabic,
    double cardRadius = 22,
  }) =>
      _build(
        t: DalinThemeTokens.amoledDark,
        brightness: Brightness.dark,
        isArabic: isArabic,
        cardRadius: cardRadius,
      );

  static ThemeData warmLight({
    required bool isArabic,
    double cardRadius = 22,
  }) =>
      _build(
        t: DalinThemeTokens.warmLight,
        brightness: Brightness.light,
        isArabic: isArabic,
        cardRadius: cardRadius,
      );

  static ThemeData _build({
    required DalinThemeTokens t,
    required Brightness brightness,
    required bool isArabic,
    required double cardRadius,
  }) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: t.primary,
      brightness: brightness,
    ).copyWith(
      primary: t.primary,
      onPrimary: t.onPrimary,
      secondary: t.emerald,
      onSecondary: brightness == Brightness.dark ? Colors.black : Colors.white,
      tertiary: t.amber,
      surface: t.surface,
      onSurface: t.textPrimary,
      onSurfaceVariant: t.textSecondary,
      primaryContainer: t.primarySoft,
      onPrimaryContainer: t.textPrimary,
      error: t.danger,
      errorContainer: t.dangerSoft,
      outline: t.border,
    );

    return ThemeData(
      colorScheme: colorScheme,
      useMaterial3: true,
      brightness: brightness,
      fontFamily: isArabic ? 'Cairo' : null,
      scaffoldBackgroundColor: t.bg,
      extensions: [t],
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: _SmoothPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.linux: _SmoothPageTransitionsBuilder(),
          TargetPlatform.macOS: _SmoothPageTransitionsBuilder(),
          TargetPlatform.windows: _SmoothPageTransitionsBuilder(),
        },
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: t.bg,
        foregroundColor: t.textPrimary,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        elevation: 0,
        titleTextStyle: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: t.textPrimary,
          fontFamily: isArabic ? 'Cairo' : null,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: t.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
          side: BorderSide(color: t.border),
        ),
        margin: const EdgeInsets.only(bottom: 12),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: t.surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: t.surfaceElevated,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: t.border),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: t.border,
        thickness: 1,
        space: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: t.surfaceElevated,
        contentTextStyle: TextStyle(
          color: t.textPrimary,
          fontSize: 14,
          height: 1.4,
        ),
        actionTextColor: t.primary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: t.border),
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: t.surface,
        selectedItemColor: t.primary,
        unselectedItemColor: t.textMuted,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w700),
        elevation: 0,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: t.surface,
        selectedColor: t.primarySoft,
        side: BorderSide(color: t.border),
        labelStyle: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: t.textPrimary,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(999),
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? t.emerald : null,
        ),
        checkColor: WidgetStatePropertyAll(t.onPrimary),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? t.onPrimary
              : t.textSecondary,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? t.primary
              : t.surfaceElevated,
        ),
        trackOutlineColor: WidgetStatePropertyAll(t.border),
      ),
      textTheme: TextTheme(
        headlineMedium: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w800,
          color: t.textPrimary,
          height: 1.25,
        ),
        titleLarge: TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.w700,
          color: t.textPrimary,
        ),
        titleMedium: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: t.textPrimary,
        ),
        bodyMedium: TextStyle(
          fontSize: 15,
          height: 1.55,
          color: t.textSecondary,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: t.primary,
          foregroundColor: t.onPrimary,
          minimumSize: const Size(48, 50),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 15,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: t.textPrimary,
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          side: BorderSide(color: t.border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: t.primary,
          minimumSize: const Size(48, 44),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 14,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: t.surfaceElevated,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        labelStyle: TextStyle(
          color: t.textSecondary,
          fontSize: 14,
        ),
        hintStyle: TextStyle(
          color: t.textMuted,
          fontSize: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: t.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: t.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: t.primary, width: 1.6),
        ),
      ),
    );
  }
}
