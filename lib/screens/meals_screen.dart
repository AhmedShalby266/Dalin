// DALIN-V12: dedicated Meals tab hosting Quick Recipes, Shopping List, Budget Swap Guide, Today's Meals, Portion Counters, and Macro Targets.
import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../data/seed_data.dart';
import '../features/food_db/data/egyptian_foods_data.dart';
import '../features/food_db/presentation/food_search_screen.dart';
import '../logic.dart';
import '../main.dart';
import '../models.dart';
import '../state/app_state.dart';
import '../widgets/widgets.dart';
import 'guide_screen.dart';
import 'quick_recipes_screen.dart';
import 'shopping_list_screen.dart';

class MealsScreen extends StatelessWidget {
  const MealsScreen({super.key});

  static const _tabular = [FontFeature.tabularFigures()];

  Future<bool?> _confirmResetPortions(BuildContext context, bool ar) {
    return showModalBottomSheet<bool>(
      context: context,
      backgroundColor: DalinColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 12, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: DalinColors.border,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                ar ? 'تصفير حصص النهارده؟' : 'Reset today portions?',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: DalinColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                ar
                    ? 'كل الحصص اللي سجّلتها النهارده هترجع لصفر.'
                    : 'All portions logged for today will return to zero.',
                style: TextStyle(
                  fontSize: 14,
                  height: 1.5,
                  color: DalinColors.textSecondary,
                ),
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () => Navigator.pop(sheetContext, true),
                style: FilledButton.styleFrom(
                  backgroundColor: DalinColors.danger,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(48),
                ),
                child: Text(ar ? 'تصفير الحصص' : 'Reset portions'),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () => Navigator.pop(sheetContext, false),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                child: Text(ar ? 'إلغاء' : 'Cancel'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showAddSnackSheet(
    BuildContext context, {
    required bool ar,
    required AppState state,
    required String journeyId,
    required String todayKey,
  }) async {
    final nameCtrl = TextEditingController();
    final proteinCtrl = TextEditingController();
    final kcalCtrl = TextEditingController();

    final presets = ar
        ? const [
            ('زبادي لايت', 10, 110),
            ('2 بيضة مسلوقة', 12, 140),
            ('موزة متوسطة', 1, 105),
            ('حفنة لوز (25 جم)', 6, 150),
            ('جبن قريش (100 جم)', 11, 100),
          ]
        : const [
            ('Low-fat yogurt', 10, 110),
            ('2 boiled eggs', 12, 140),
            ('Medium banana', 1, 105),
            ('Almonds (25 g)', 6, 150),
            ('Cottage cheese (100 g)', 11, 100),
          ];

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: DalinColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(sheetCtx).viewInsets.bottom,
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 12, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: DalinColors.border,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  ar ? 'أضف سناك أو وجبة سريعة' : 'Add quick snack or meal',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: DalinColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  ar
                      ? 'بيتجمع تلقائياً على بروتين وسعرات النهارده'
                      : 'Automatically added to today’s protein & calories',
                  style: TextStyle(
                    fontSize: 13,
                    color: DalinColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: presets.map((p) {
                    return ActionChip(
                      backgroundColor: DalinColors.surfaceElevated,
                      side: BorderSide(color: DalinColors.border),
                      label: Text(
                        ar
                            ? '${p.$1} · ${p.$2}جم / ${p.$3}س'
                            : '${p.$1} · ${p.$2}g / ${p.$3}k',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: DalinColors.textPrimary,
                        ),
                      ),
                      onPressed: () async {
                        await state.addCustomMeal(
                          journeyId,
                          todayKey,
                          name: p.$1,
                          proteinGrams: p.$2,
                          calories: p.$3,
                        );
                        if (sheetCtx.mounted) Navigator.pop(sheetCtx);
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: nameCtrl,
                  decoration: InputDecoration(
                    labelText: ar ? 'اسم الوجبة أو السناك' : 'Meal or snack name',
                    hintText: ar ? 'مثال: تونة + رغيف بلدي' : 'e.g. Tuna sandwich',
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: proteinCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: ar ? 'البروتين (جم)' : 'Protein (g)',
                          hintText: '15',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: kcalCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: ar ? 'السعرات (اختياري)' : 'Calories',
                          hintText: '200',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () async {
                    final name = nameCtrl.text.trim();
                    if (name.isEmpty) return;
                    final p = int.tryParse(proteinCtrl.text.trim()) ?? 0;
                    final k = int.tryParse(kcalCtrl.text.trim()) ?? 0;
                    await state.addCustomMeal(
                      journeyId,
                      todayKey,
                      name: name,
                      proteinGrams: p,
                      calories: k,
                    );
                    if (sheetCtx.mounted) Navigator.pop(sheetCtx);
                  },
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                  child: Text(ar ? 'إضافة لليوم' : 'Add to today'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    nameCtrl.dispose();
    proteinCtrl.dispose();
    kcalCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    DalinColors.sync(context);
    final state = AppStateScope.of(context);
    final s = state.strings;
    final ar = state.language == 'ar';
    final journey = state.currentJourney;
    final todayKey = dateKey(DateTime.now());
    final log = state.dailyLog(journey.id, todayKey);
    final macros = calculateMacros(journey.currentWeight, journey.activity);
    final logged = dailyLoggedNutrition(log);
    final shopItems = state.shoppingList;
    final shopChecked = shopItems.where((e) => e.checked).length;

    Future<void> updateLog(void Function(DailyLog log) fn) async {
      await state.updateDailyLog(journey.id, todayKey, fn);
    }

    MealTemplate? nextMeal;
    for (final m in mealTemplates) {
      if (!(log.completedMeals[m.id] ?? false)) {
        nextMeal = m;
        break;
      }
    }

    Widget toolCard({
      required IconData icon,
      required String title,
      required String subtitle,
      required VoidCallback onTap,
    }) {
      return Expanded(
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: DalinColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: DalinColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: DalinColors.limeSoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: Icon(icon, color: DalinColors.lime, size: 20),
                ),
                const SizedBox(height: 12),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: DalinColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    color: DalinColors.textSecondary,
                    fontFeatures: _tabular,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    Widget macroRow({
      required IconData icon,
      required String label,
      required String hint,
      required String value,
    }) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Icon(icon, size: 18, color: DalinColors.lime),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: DalinColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    hint,
                    style: TextStyle(
                      fontSize: 12,
                      color: DalinColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(
              value,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: DalinColors.textPrimary,
                fontFeatures: _tabular,
              ),
            ),
          ],
        ),
      );
    }

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 24),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ar ? 'الوجبات' : 'Meals',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: DalinColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    ar
                        ? '${logged.calories} سعرة · ب ${logged.proteinGrams}/${macros.proteinMax} جم${logged.carbsGrams > 0 || logged.fatGrams > 0 ? ' · ك ${logged.carbsGrams} · د ${logged.fatGrams}' : ''}'
                        : '${logged.calories} kcal · P ${logged.proteinGrams}/${macros.proteinMax}g${logged.carbsGrams > 0 || logged.fatGrams > 0 ? ' · C ${logged.carbsGrams} · F ${logged.fatGrams}' : ''}',
                    style: TextStyle(
                      fontSize: 13,
                      color: DalinColors.textSecondary,
                      fontFeatures: _tabular,
                    ),
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const GuideScreen()),
              ),
              child: Text(
                ar ? 'دليل البدائل' : 'Swaps guide',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // ---- Egyptian Food Database by the Gram ----
        InkWell(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => EgyptianFoodSearchScreen(dateIso: todayKey),
            ),
          ),
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: AlignmentDirectional.topStart,
                end: AlignmentDirectional.bottomEnd,
                colors: [
                  DalinColors.limeSoft,
                  DalinColors.surface,
                ],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: DalinColors.lime.withValues(alpha: 0.35),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: DalinColors.limeSoft,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    LucideIcons.utensils,
                    color: DalinColors.lime,
                    size: 21,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ar
                            ? 'قاعدة الأطعمة المصرية بالجرام'
                            : 'Egyptian food database (by gram)',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: DalinColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        ar
                            ? '${egyptianFoodsDatabase.length} صنف مصري · احسب السعرات والماكروز بدقة'
                            : '${egyptianFoodsDatabase.length} Egyptian foods · exact gram macros',
                        style: TextStyle(
                          fontSize: 12,
                          color: DalinColors.textSecondary,
                          fontFeatures: _tabular,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  ar ? LucideIcons.chevronLeft : LucideIcons.chevronRight,
                  color: DalinColors.lime,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // ---- Quick Recipes & Shopping List Hub ----
        Row(
          children: [
            toolCard(
              icon: LucideIcons.salad,
              title: ar ? 'وصفات سريعة' : 'Quick recipes',
              subtitle: ar
                  ? '${quickRecipes.length} وصفات عالية البروتين'
                  : '${quickRecipes.length} high-protein',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const QuickRecipesScreen()),
              ),
            ),
            const SizedBox(width: 12),
            toolCard(
              icon: LucideIcons.layoutGrid,
              title: ar ? 'قائمة التسوق' : 'Shopping list',
              subtitle: ar
                  ? '$shopChecked من ${shopItems.length} اتجابوا'
                  : '$shopChecked of ${shopItems.length} bought',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ShoppingListScreen()),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // ---- Today's Meals ----
        Text(
          ar ? 'وجبات النهارده' : 'Today’s meals',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: DalinColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        ...mealTemplates.map((template) {
          final index = log.selectedOptions[template.id] ?? 0;
          return MealCard(
            template: template,
            selectedIndex: index,
            isDone: log.completedMeals[template.id] ?? false,
            strings: s,
            onCycle: () => updateLog((l) {
              l.selectedOptions[template.id] =
                  (index + 1) % template.options.length;
            }),
            onSelectOption: (i) => updateLog((l) {
              l.selectedOptions[template.id] = i;
            }),
            onToggleDone: () => updateLog((l) {
              l.completedMeals[template.id] =
                  !(l.completedMeals[template.id] ?? false);
            }),
          );
        }),
        if (nextMeal != null) ...[
          const SizedBox(height: 4),
          FilledButton.icon(
            onPressed: () async {
              final meal = nextMeal!;
              await updateLog((l) => l.completedMeals[meal.id] = true);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      ar
                          ? 'سجّلت ${meal.titleText('ar')} كمكتملة'
                          : 'Logged ${meal.titleText('en')} as done',
                    ),
                    action: SnackBarAction(
                      label: ar ? 'تراجع' : 'Undo',
                      onPressed: () =>
                          updateLog((l) => l.completedMeals[meal.id] = false),
                    ),
                  ),
                );
              }
            },
            icon: const Icon(LucideIcons.check, size: 18),
            label: Text(
              ar
                  ? 'سجّل ${nextMeal.titleText('ar')}'
                  : 'Log ${nextMeal.titleText('en')}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
        const SizedBox(height: 16),

        // ---- Quick Snacks / Extra Meals ----
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: DalinColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: DalinColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          ar
                              ? 'سناك وأطعمة بالجرام'
                              : 'Snacks & foods by gram',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: DalinColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          ar
                              ? 'أي أكل خارج الخطة بيتجمع مع بروتين وسعرات اليوم'
                              : 'Counted automatically in today’s macros & calories',
                          style: TextStyle(
                            fontSize: 12,
                            color: DalinColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => _showAddSnackSheet(
                      context,
                      ar: ar,
                      state: state,
                      journeyId: journey.id,
                      todayKey: todayKey,
                    ),
                    icon: const Icon(LucideIcons.plus, size: 16),
                    label: Text(ar ? 'يدوي' : 'Manual'),
                  ),
                ],
              ),
              Builder(
                builder: (context) {
                  Theme.of(context);
                  final yCount =
                      state.yesterdayCustomMealsCount(journey.id, todayKey);
                  if (yCount <= 0) return const SizedBox.shrink();
                  return Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final copied = await state.copyYesterdayCustomMeals(
                          journey.id,
                          todayKey,
                        );
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              copied > 0
                                  ? (ar
                                      ? 'تم نسخ $copied أكلات من امبارح لوجبات النهارده'
                                      : 'Copied $copied items from yesterday')
                                  : (ar
                                      ? 'أكلات امبارح مضافة بالفعل النهارده'
                                      : 'Yesterday’s foods are already logged today'),
                            ),
                          ),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        backgroundColor: DalinColors.emeraldSoft,
                        foregroundColor: DalinColors.emerald,
                        side: BorderSide(
                          color: DalinColors.emerald.withValues(alpha: 0.35),
                        ),
                        minimumSize: const Size.fromHeight(42),
                      ),
                      icon: const Icon(LucideIcons.copy, size: 15),
                      label: Text(
                        ar
                            ? 'نسخ أكلات امبارح ($yCount)'
                            : 'Copy yesterday’s foods ($yCount)',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  );
                },
              ),
              if (log.customMeals.isNotEmpty) ...[
                const SizedBox(height: 8),
                Divider(height: 1, color: DalinColors.border),
                ...log.customMeals.map((extra) {
                  final slotText = switch (extra.mealSlot) {
                    'breakfast' => ar ? 'فطار' : 'Breakfast',
                    'lunch' => ar ? 'غداء' : 'Lunch',
                    'dinner' => ar ? 'عشاء' : 'Dinner',
                    _ => ar ? 'سناك' : 'Snack',
                  };
                  final gramsLabel = extra.grams != null
                      ? '${extra.grams!.round()}${ar ? ' جم' : 'g'}'
                      : null;
                  final detailParts = <String>[
                    slotText,
                    if (gramsLabel != null) gramsLabel,
                    ar ? '${extra.calories} سعرة' : '${extra.calories} kcal',
                    ar ? 'ب ${extra.proteinGrams}' : 'P ${extra.proteinGrams}g',
                    if (extra.carbsGrams > 0)
                      ar ? 'ك ${extra.carbsGrams}' : 'C ${extra.carbsGrams}g',
                    if (extra.fatGrams > 0)
                      ar ? 'د ${extra.fatGrams}' : 'F ${extra.fatGrams}g',
                  ];
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                extra.name,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: DalinColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                detailParts.join(' · '),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: DalinColors.textSecondary,
                                  fontFeatures: _tabular,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => state.deleteCustomMeal(
                            journey.id,
                            todayKey,
                            extra.id,
                          ),
                          icon: Icon(
                            LucideIcons.trash2,
                            size: 16,
                            color: DalinColors.textMuted,
                          ),
                          tooltip: ar ? 'حذف' : 'Delete',
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ],
          ),
        ),
        const SizedBox(height: 24),

        // ---- Portion Counters ----
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              ar ? 'عدّاد الحصص النهارده' : s.t('portionsToday'),
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 18,
                color: DalinColors.textPrimary,
              ),
            ),
            TextButton(
              onPressed: () async {
                final ok = await _confirmResetPortions(context, ar);
                if (ok == true) {
                  await updateLog((l) => l.portions.updateAll((k, v) => 0));
                }
              },
              style: TextButton.styleFrom(
                foregroundColor: DalinColors.textSecondary,
                minimumSize: const Size(48, 44),
              ),
              child: Text(
                s.t('reset'),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        PortionCounter(
          label: s.t('proteinPortions'),
          icon: LucideIcons.egg,
          iconColor: DalinColors.lime,
          hint: s.t('proteinPortionsHint'),
          value: log.portions['protein'] ?? 0,
          onChanged: (v) => updateLog((l) => l.portions['protein'] = v),
        ),
        PortionCounter(
          label: s.t('carbPortions'),
          icon: LucideIcons.wheat,
          iconColor: DalinColors.textSecondary,
          hint: s.t('carbPortionsHint'),
          value: log.portions['carb'] ?? 0,
          onChanged: (v) => updateLog((l) => l.portions['carb'] = v),
        ),
        PortionCounter(
          label: s.t('fatPortions'),
          icon: LucideIcons.droplets,
          iconColor: DalinColors.lime,
          hint: s.t('fatPortionsHint'),
          value: log.portions['fat'] ?? 0,
          onChanged: (v) => updateLog((l) => l.portions['fat'] = v),
        ),
        const SizedBox(height: 16),

        // ---- Daily Macro Targets ----
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: DalinColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: DalinColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                s.t('dailyNeeds'),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: DalinColors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                s.t('noCalorieObsession'),
                style: TextStyle(
                  fontSize: 12,
                  color: DalinColors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              macroRow(
                icon: LucideIcons.egg,
                label: s.t('protein'),
                hint: s.t('proteinHint'),
                value: macros.proteinLabel,
              ),
              Divider(height: 1, color: DalinColors.border),
              macroRow(
                icon: LucideIcons.droplets,
                label: s.t('naturalFat'),
                hint: s.t('fatHint'),
                value: macros.fatLabel,
              ),
              Divider(height: 1, color: DalinColors.border),
              macroRow(
                icon: LucideIcons.wheat,
                label: s.t('naturalCarb'),
                hint: s.t('carbHint'),
                value: macros.carbLabel,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
