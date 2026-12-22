/// Persisted visual preferences: ThemeMode (AMOLED Dark / Warm Light / System),
/// card corner style, accent color, and optional photo background.
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum DalinStyle { classic, minimal, express }

class ThemePrefs extends ChangeNotifier {
  DalinStyle style = DalinStyle.express;
  ThemeMode themeMode = ThemeMode.dark; // AMOLED pure black (#000000) default
  Color accent = const Color(0xFFFF7A45); // Sunset Coral-Orange default
  String? backgroundPath;

  bool get isDarkMode => themeMode == ThemeMode.dark;

  double get cardRadius => switch (style) {
        DalinStyle.classic => 20,
        DalinStyle.minimal => 14,
        DalinStyle.express => 24,
      };

  Future<void> setThemeMode(ThemeMode mode) async {
    if (themeMode == mode) return;
    themeMode = mode;
    await save();
  }

  Future<void> toggleThemeMode() async {
    themeMode = themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    await save();
  }

  static Future<ThemePrefs> load() async {
    final p = await SharedPreferences.getInstance();
    final t = ThemePrefs();
    t.style = DalinStyle.values.firstWhere(
      (e) => e.name == p.getString('streak_style'),
      orElse: () => DalinStyle.express,
    );
    final rawMode = p.getString('dalin_theme_mode');
    t.themeMode = switch (rawMode) {
      'light' => ThemeMode.light,
      'system' => ThemeMode.system,
      _ => ThemeMode.dark,
    };
    final a = p.getInt('streak_accent');
    if (a != null) t.accent = Color(a);
    t.backgroundPath = p.getString('streak_bg');
    return t;
  }

  Future<void> save() async {
    final p = await SharedPreferences.getInstance();
    await p.setString('streak_style', style.name);
    await p.setString('dalin_theme_mode', themeMode.name);
    await p.setInt('streak_accent', accent.toARGB32());
    if (backgroundPath == null) {
      await p.remove('streak_bg');
    } else {
      await p.setString('streak_bg', backgroundPath!);
    }
    notifyListeners();
  }
}
