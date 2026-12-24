import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Dalin Design System & Visual Identity (WCAG AA >= 4.5:1).
///
/// Core Palette (HEX):
/// 1. Calm Emerald / Leaf Accent:
///    - Warm Light: `#047857` (selected CTA/icons), `#059669` (focus), `#ECFDF5` (icon surface)
///    - Deep Teal Dark: `#7CC84A` (Connected dot, active toggle, selected CTA), `#F5B82E` (Gold gear)
/// 2. Warm Sunset Accent:   `#FF6B35` (Dark variant: `#FF7A45`) — calorie ring & highlights
/// 3. Warm Gold / Amber:    `#F5B82E` (Settings header gear & streaks)
/// 4. Accessible SnackBar Action Blue: `#1D4ED8` (Light on `#F3EDE4`) / `#60A5FA` (Dark on `#10292F`)
/// 5. Surface Neutrals:
///    - Warm Cream Light: `#FAF7F2` bg, `#FFFFFF` card, `#E5DED3` card border,
///      `#F3F4F6` input fill, `#D1D5DB` input/unselected border,
///      `#111827` headings/values, `#374151` labels, `#6B7280` units/hints
///    - Deep Teal Dark: `#0A1A1F` bg, `#0D2A31` card, `#2C4B52` border/divider,
///      `#10292F` icon/input surface, `#F2F7F7` text, `#9FC0C4` muted text
class AppPalette {
  const AppPalette._();

  // ---- Brand & Semantic Core (HEX, WCAG AA >= 4.5:1) ----
  static const Color primaryLight = Color(0xFF047857); // Calm WCAG AA Emerald (5.48:1)
  static const Color primaryDark = Color(0xFF7CC84A); // Deep Teal Leaf Green (7.34:1)
  static const Color primarySoftDark = Color(0x2E7CC84A);
  static const Color primarySoftLight = Color(0xFFECFDF5);

  static const Color emeraldLight = Color(0xFF047857); // WCAG AA Emerald (5.48:1 with white)
  static const Color emeraldFocus = Color(0xFF059669); // Active input focus border
  static const Color emeraldDark = Color(0xFF7CC84A); // Connected / Active Leaf Green
  static const Color emeraldSoftDark = Color(0x2E7CC84A);
  static const Color emeraldSoftLight = Color(0xFFECFDF5); // Soft emerald icon surface

  static const Color calorieAccentLight = Color(0xFFC2410C); // Warm terracotta (5.18:1)
  static const Color gold = Color(0xFFF5B82E); // Settings header gear & dark highlights
  static const Color amberLight = Color(0xFFB45309); // WCAG AA Warm Amber on light (5.02:1)
  static const Color amber = Color(0xFFF5B82E); // Warm Gold / Amber on dark (8.53:1)
  static const Color amberSoftDark = Color(0x24F5B82E);
  static const Color amberSoftLight = Color(0xFFFEF3C7);

  static const Color danger = Color(0xFFDC2626);
  static const Color dangerSoft = Color(0x1FDC2626);

  // ---- Accessible SnackBar Surfaces & Action Blue (WCAG AA >= 4.5:1) ----
  static const Color snackBarBgLight = Color(0xFFF3EDE4); // Warm light beige
  static const Color snackBarTextLight = Color(0xFF111827); // 15.24:1 on #F3EDE4
  static const Color snackBarActionLight = Color(0xFF1D4ED8); // 5.76:1 bold blue on #F3EDE4
  static const Color snackBarBgDark = Color(0xFF10292F); // Deep Teal elevated bar
  static const Color snackBarTextDark = Color(0xFFF2F7F7); // 14.07:1 on #10292F
  static const Color snackBarActionDark = Color(0xFF60A5FA); // 5.98:1 light blue on #10292F

  // ---- Deep Teal Dark Surfaces ----
  static const Color darkBg = Color(0xFF0A1A1F); // Deep Ocean Teal background
  static const Color darkSurface = Color(0xFF0D2A31); // Card surface
  static const Color darkSurfaceElevated = Color(0xFF10292F); // Circular icon & input bg
  static const Color darkBorder = Color(0xFF2C4B52); // Card border & inset divider
  static const Color darkInputFill = Color(0xFF10292F);
  static const Color darkInputBorder = Color(0xFF2C4B52);
  static const Color darkTextPrimary = Color(0xFFF2F7F7); // 13.95:1 on #0D2A31
  static const Color darkTextSecondary = Color(0xFF9FC0C4); // 7.76:1 on #0D2A31
  static const Color darkTextMuted = Color(0xFF9FC0C4);
  static const Color onPrimaryDark = Color(0xFF0A1A1F); // 8.66:1 on #7CC84A
  static const Color darkToggleOffTrack = Color(0xFF0D2A31);
  static const Color darkToggleOffBorder = Color(0xFF4D6A70);
  static const Color darkToggleKnobOff = Color(0xFFD9E6E6);

  // ---- Warm Beige Light Surfaces (WCAG AA) ----
  static const Color lightBg = Color(0xFFFAF7F2); // Warm Light Beige
  static const Color lightSurface = Color(0xFFFFFFFF); // Pure White Cards
  static const Color lightSurfaceElevated = Color(0xFFF3EDE4); // Warm Elevated Beige
  static const Color lightBorder = Color(0xFFE5DED3); // Warm Card Border
  static const Color lightInputFill = Color(0xFFF3F4F6); // Crisp Input Fill
  static const Color lightInputBorder = Color(0xFFD1D5DB); // Input & Unselected Button Border
  static const Color lightTextPrimary = Color(0xFF111827); // Headings, Back Icon, Input Values
  static const Color lightTextSecondary = Color(0xFF374151); // Labels, Unselected Button Text
  static const Color lightTextMuted = Color(0xFF6B7280); // Units (سم، كجم، سنة) & Hints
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
    required this.inputFill,
    required this.inputBorder,
    required this.focusBorder,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.primary,
    required this.primarySoft,
    required this.onPrimary,
    required this.emerald,
    required this.emeraldSoft,
    required this.onEmerald,
    required this.amber,
    required this.amberSoft,
    required this.danger,
    required this.dangerSoft,
    required this.snackBarBg,
    required this.snackBarText,
    required this.snackBarAction,
  });

  final bool isDark;
  final Color bg;
  final Color surface;
  final Color surfaceElevated;
  final Color border;
  final Color inputFill;
  final Color inputBorder;
  final Color focusBorder;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color primary;
  final Color primarySoft;
  final Color onPrimary;
  final Color emerald;
  final Color emeraldSoft;
  final Color onEmerald;
  final Color amber;
  final Color amberSoft;
  final Color danger;
  final Color dangerSoft;
  final Color snackBarBg;
  final Color snackBarText;
  final Color snackBarAction;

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
                primary.withValues(alpha: 0.10),
                surface,
                emeraldSoft,
              ],
      );

  static const amoledDark = DalinThemeTokens(
    isDark: true,
    bg: AppPalette.darkBg,
    surface: AppPalette.darkSurface,
    surfaceElevated: AppPalette.darkSurfaceElevated,
    border: AppPalette.darkBorder,
    inputFill: AppPalette.darkInputFill,
    inputBorder: AppPalette.darkInputBorder,
    focusBorder: AppPalette.emeraldDark,
    textPrimary: AppPalette.darkTextPrimary,
    textSecondary: AppPalette.darkTextSecondary,
    textMuted: AppPalette.darkTextMuted,
    primary: AppPalette.primaryDark,
    primarySoft: AppPalette.primarySoftDark,
    onPrimary: AppPalette.onPrimaryDark,
    emerald: AppPalette.emeraldDark,
    emeraldSoft: AppPalette.emeraldSoftDark,
    onEmerald: AppPalette.onPrimaryDark,
    amber: AppPalette.amber,
    amberSoft: AppPalette.amberSoftDark,
    danger: AppPalette.danger,
    dangerSoft: AppPalette.dangerSoft,
    snackBarBg: AppPalette.snackBarBgDark,
    snackBarText: AppPalette.snackBarTextDark,
    snackBarAction: AppPalette.snackBarActionDark,
  );

  static const warmLight = DalinThemeTokens(
    isDark: false,
    bg: AppPalette.lightBg,
    surface: AppPalette.lightSurface,
    surfaceElevated: AppPalette.lightSurfaceElevated,
    border: AppPalette.lightBorder,
    inputFill: AppPalette.lightInputFill,
    inputBorder: AppPalette.lightInputBorder,
    focusBorder: AppPalette.emeraldFocus,
    textPrimary: AppPalette.lightTextPrimary,
    textSecondary: AppPalette.lightTextSecondary,
    textMuted: AppPalette.lightTextMuted,
    primary: AppPalette.primaryLight,
    primarySoft: AppPalette.primarySoftLight,
    onPrimary: AppPalette.onPrimaryLight,
    emerald: AppPalette.emeraldLight,
    emeraldSoft: AppPalette.emeraldSoftLight,
    onEmerald: AppPalette.onPrimaryLight,
    amber: AppPalette.amberLight,
    amberSoft: AppPalette.amberSoftLight,
    danger: AppPalette.danger,
    dangerSoft: AppPalette.dangerSoft,
    snackBarBg: AppPalette.snackBarBgLight,
    snackBarText: AppPalette.snackBarTextLight,
    snackBarAction: AppPalette.snackBarActionLight,
  );

  @override
  DalinThemeTokens copyWith({
    bool? isDark,
    Color? bg,
    Color? surface,
    Color? surfaceElevated,
    Color? border,
    Color? inputFill,
    Color? inputBorder,
    Color? focusBorder,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? primary,
    Color? primarySoft,
    Color? onPrimary,
    Color? emerald,
    Color? emeraldSoft,
    Color? onEmerald,
    Color? amber,
    Color? amberSoft,
    Color? danger,
    Color? dangerSoft,
    Color? snackBarBg,
    Color? snackBarText,
    Color? snackBarAction,
  }) {
    return DalinThemeTokens(
      isDark: isDark ?? this.isDark,
      bg: bg ?? this.bg,
      surface: surface ?? this.surface,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      border: border ?? this.border,
      inputFill: inputFill ?? this.inputFill,
      inputBorder: inputBorder ?? this.inputBorder,
      focusBorder: focusBorder ?? this.focusBorder,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      primary: primary ?? this.primary,
      primarySoft: primarySoft ?? this.primarySoft,
      onPrimary: onPrimary ?? this.onPrimary,
      emerald: emerald ?? this.emerald,
      emeraldSoft: emeraldSoft ?? this.emeraldSoft,
      onEmerald: onEmerald ?? this.onEmerald,
      amber: amber ?? this.amber,
      amberSoft: amberSoft ?? this.amberSoft,
      danger: danger ?? this.danger,
      dangerSoft: dangerSoft ?? this.dangerSoft,
      snackBarBg: snackBarBg ?? this.snackBarBg,
      snackBarText: snackBarText ?? this.snackBarText,
      snackBarAction: snackBarAction ?? this.snackBarAction,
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
      inputFill: Color.lerp(inputFill, other.inputFill, t) ?? inputFill,
      inputBorder: Color.lerp(inputBorder, other.inputBorder, t) ?? inputBorder,
      focusBorder: Color.lerp(focusBorder, other.focusBorder, t) ?? focusBorder,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t) ?? textPrimary,
      textSecondary:
          Color.lerp(textSecondary, other.textSecondary, t) ?? textSecondary,
      textMuted: Color.lerp(textMuted, other.textMuted, t) ?? textMuted,
      primary: Color.lerp(primary, other.primary, t) ?? primary,
      primarySoft: Color.lerp(primarySoft, other.primarySoft, t) ?? primarySoft,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t) ?? onPrimary,
      emerald: Color.lerp(emerald, other.emerald, t) ?? emerald,
      emeraldSoft: Color.lerp(emeraldSoft, other.emeraldSoft, t) ?? emeraldSoft,
      onEmerald: Color.lerp(onEmerald, other.onEmerald, t) ?? onEmerald,
      amber: Color.lerp(amber, other.amber, t) ?? amber,
      amberSoft: Color.lerp(amberSoft, other.amberSoft, t) ?? amberSoft,
      danger: Color.lerp(danger, other.danger, t) ?? danger,
      dangerSoft: Color.lerp(dangerSoft, other.dangerSoft, t) ?? dangerSoft,
      snackBarBg: Color.lerp(snackBarBg, other.snackBarBg, t) ?? snackBarBg,
      snackBarText:
          Color.lerp(snackBarText, other.snackBarText, t) ?? snackBarText,
      snackBarAction:
          Color.lerp(snackBarAction, other.snackBarAction, t) ?? snackBarAction,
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
          TargetPlatform.iOS: _SmoothPageTransitionsBuilder(),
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
          side: BorderSide(
            color: t.border,
            width: t.isDark ? 1.5 : 1.0,
          ),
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
        thickness: t.isDark ? 1.5 : 1.0,
        space: 1,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: t.focusBorder,
        selectionHandleColor: t.emerald,
        selectionColor: t.focusBorder.withValues(alpha: 0.22),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: t.snackBarBg,
        contentTextStyle: TextStyle(
          color: t.snackBarText,
          fontSize: 14,
          fontWeight: FontWeight.w500,
          height: 1.4,
          fontFamily: isArabic ? 'Cairo' : null,
        ),
        actionTextColor: t.snackBarAction,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: t.border),
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: t.surface,
        selectedItemColor: t.emerald,
        unselectedItemColor: t.textMuted,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w700),
        elevation: 0,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: t.surface,
        selectedColor: t.emeraldSoft,
        side: BorderSide(color: t.inputBorder),
        labelStyle: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: t.textSecondary,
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
        checkColor: WidgetStatePropertyAll(t.onEmerald),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return Colors.white;
          return t.isDark ? AppPalette.darkToggleKnobOff : t.textSecondary;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return t.emerald;
          return t.isDark ? AppPalette.darkToggleOffTrack : t.inputFill;
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return t.emerald;
          return t.isDark ? AppPalette.darkToggleOffBorder : t.inputBorder;
        }),
        trackOutlineWidth: const WidgetStatePropertyAll(2.0),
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
        labelLarge: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: t.textPrimary,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: t.emerald,
          foregroundColor: t.onEmerald,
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
          foregroundColor: t.textSecondary,
          backgroundColor: t.surface,
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          side: BorderSide(color: t.inputBorder),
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
          foregroundColor: t.emerald,
          minimumSize: const Size(48, 44),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 15,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: t.inputFill,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        labelStyle: TextStyle(
          color: t.textSecondary,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
        hintStyle: TextStyle(
          color: t.textMuted,
          fontSize: 14,
        ),
        suffixStyle: TextStyle(
          color: t.textMuted,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: t.inputBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: t.inputBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: t.focusBorder, width: 2.0),
        ),
      ),
    );
  }
}
