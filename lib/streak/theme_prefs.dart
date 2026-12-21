/// Phase 2: Streak-style themes (Classic/Minimal/Express), accent color,
/// and optional photo background. Persisted locally; no data touched.
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum DalinStyle { classic, minimal, express }

class ThemePrefs extends ChangeNotifier {
  DalinStyle style = DalinStyle.express;
  Color accent = const Color(0xFFD4AF37); // dark-luxury gold default
  String? backgroundPath;
  double get cardRadius => switch (style) {
        DalinStyle.classic => 20,
        DalinStyle.minimal => 12,
        DalinStyle.express => 28,
      };
  static Future<ThemePrefs> load() async {
    final p = await SharedPreferences.getInstance();
    final t = ThemePrefs();
    t.style = DalinStyle.values.firstWhere(
        (e) => e.name == p.getString('streak_style'),
        orElse: () => DalinStyle.express);
    final a = p.getInt('streak_accent');
    if (a != null) t.accent = Color(a);
    t.backgroundPath = p.getString('streak_bg');
    return t;
  }
  Future<void> save() async {
    final p = await SharedPreferences.getInstance();
    await p.setString('streak_style', style.name);
    await p.setInt('streak_accent', accent.toARGB32());
    if (backgroundPath == null) {
      await p.remove('streak_bg');
    } else {
      await p.setString('streak_bg', backgroundPath!);
    }
    notifyListeners();
  }
}
