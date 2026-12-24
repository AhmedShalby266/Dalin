import 'package:flutter/material.dart';

import '../main.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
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

  @override
  Widget build(BuildContext context) {
    DalinColors.sync(context);
    final state = AppStateScope.of(context);
    final t = AppTheme.tokens(context);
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
      backgroundColor: t.bg,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            if (state.journeys.length > 1)
              Container(
                width: double.infinity,
                padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 8),
                decoration: BoxDecoration(
                  color: t.bg,
                  border: Border(
                    bottom: BorderSide(color: t.border),
                  ),
                ),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      Text(
                        '${s.t('journey')}:',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: t.textSecondary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      ...state.journeys.map((j) {
                        final selected = j.id == journey.id;
                        return Padding(
                          padding: const EdgeInsetsDirectional.only(end: 8),
                          child: ChoiceChip(
                            label: Text(
                              j.name,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: selected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: selected ? t.primary : t.textSecondary,
                              ),
                            ),
                            selected: selected,
                            showCheckmark: false,
                            backgroundColor: t.surface,
                            selectedColor: t.primarySoft,
                            side: BorderSide(
                              color: selected ? t.primary : t.border,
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
          (DalinIcons.home, ar ? 'الرئيسية' : 'Home'),
          (DalinIcons.progress, ar ? 'التقدم' : 'Progress'),
          (DalinIcons.meals, ar ? 'الوجبات' : 'Meals'),
          (DalinIcons.settings, ar ? 'الإعدادات' : 'Settings'),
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

  Widget _item(DalinThemeTokens t, int i) {
    final selected = i == currentIndex;
    final color = selected ? t.primary : t.textMuted;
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
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: selected ? 48 : 34,
                    height: 30,
                    decoration: BoxDecoration(
                      color: selected ? t.primarySoft : Colors.transparent,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    alignment: Alignment.center,
                    child: Icon(items[i].$1, color: color, size: 21),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    items[i].$2,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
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
    final t = AppTheme.tokens(context);
    return Container(
      decoration: BoxDecoration(
        color: t.surface,
        border: Border(top: BorderSide(color: t.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++) _item(t, i),
            ],
          ),
        ),
      ),
    );
  }
}
