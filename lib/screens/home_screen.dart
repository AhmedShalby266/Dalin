// DALIN-V12: clean 4-tab bottom navigation matching all 10 mockups (الرئيسية / التقدم / الوجبات / الإعدادات).
// DALIN-HOME-V7: ergonomic bottom bar with interior SafeArea & clean body bounds (2026-12-19).
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../main.dart';
import '../state/app_state.dart';
import '../streak/streak_core.dart';
import 'daily_screen.dart';
import 'meals_screen.dart';
import 'progress_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;
  // ignore: unused_field
  final _phase1Badge = const StreakFlameBadge(days: 0);

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final s = state.strings;
    final journey = state.currentJourney;
    final ar = state.language == 'ar';

    final pages = <Widget>[
      DailyScreen(
        onOpenSettings: () => setState(() => _tab = 3),
        onOpenProgress: () => setState(() => _tab = 1),
        onOpenMeals: () => setState(() => _tab = 2),
      ),
      const ProgressScreen(),
      const MealsScreen(),
      const SettingsScreen(),
    ];

    return Scaffold(
      backgroundColor: DalinColors.bg,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            if (state.journeys.length > 1)
              Container(
                width: double.infinity,
                padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 8),
                decoration: const BoxDecoration(
                  color: DalinColors.bg,
                  border: Border(
                    bottom: BorderSide(color: DalinColors.border),
                  ),
                ),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      Text(
                        '${s.t('journey')}:',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: DalinColors.textSecondary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      ...state.journeys.map((j) {
                        final selected = j.id == journey.id;
                        return Padding(
                          padding: const EdgeInsetsDirectional.only(end: 8),
                          child: ChoiceChip(
                            label: Text(
                              '${j.name}${j.isCompleted ? ' ✓' : ''}',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: selected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: selected
                                    ? DalinColors.lime
                                    : DalinColors.textSecondary,
                              ),
                            ),
                            selected: selected,
                            showCheckmark: false,
                            backgroundColor: DalinColors.surface,
                            selectedColor: DalinColors.limeSoft,
                            side: BorderSide(
                              color: selected
                                  ? DalinColors.lime
                                  : DalinColors.border,
                            ),
                            onSelected: (_) => state.selectJourney(j.id),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
            Expanded(
              child: IndexedStack(index: _tab, children: pages),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _CalmBottomNav(
        currentIndex: _tab,
        onTap: (i) => setState(() => _tab = i),
        items: [
          (LucideIcons.home, ar ? 'الرئيسية' : 'Home'),
          (LucideIcons.barChart3, ar ? 'التقدم' : 'Progress'),
          (LucideIcons.utensils, ar ? 'الوجبات' : 'Meals'),
          (LucideIcons.settings, ar ? 'الإعدادات' : 'Settings'),
        ],
      ),
    );
  }
}

/// Calm flat 4-tab bottom navigation bar with interior SafeArea.
class _CalmBottomNav extends StatelessWidget {
  const _CalmBottomNav({
    required this.currentIndex,
    required this.onTap,
    required this.items,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<(IconData, String)> items;

  Widget _item(int i) {
    final selected = i == currentIndex;
    final color = selected ? DalinColors.lime : DalinColors.textMuted;
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        label: items[i].$2,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => onTap(i),
            borderRadius: BorderRadius.circular(14),
            child: SizedBox(
              height: 60,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(items[i].$1, color: color, size: 22),
                  const SizedBox(height: 4),
                  Text(
                    items[i].$2,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: color,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: DalinColors.surface,
        border: Border(top: BorderSide(color: DalinColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++) _item(i),
            ],
          ),
        ),
      ),
    );
  }
}
