// DALIN-V12: Quick Recipes screen (high-protein budget recipes) with detail bottom sheet and 1-tap add ingredients to shopping list.
import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../data/seed_data.dart';
import '../logic.dart';
import '../main.dart';
import '../state/app_state.dart';

class QuickRecipesScreen extends StatelessWidget {
  const QuickRecipesScreen({super.key});

  static const _tabular = [FontFeature.tabularFigures()];

  IconData _iconFor(String key) {
    switch (key) {
      case 'chef':
        return Icons.restaurant_menu_outlined;
      case 'salad':
        return LucideIcons.salad;
      case 'egg':
        return LucideIcons.egg;
      case 'apple':
        return LucideIcons.leaf;
      default:
        return LucideIcons.utensils;
    }
  }

  void _openRecipeSheet(BuildContext context, QuickRecipe recipe) {
    final state = AppStateScope.of(context);
    final ar = state.language == 'ar';
    final lang = state.language;
    final ingredients = recipe.ingredientsList(lang);
    final steps = recipe.stepsList(lang);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: DalinColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) => DraggableScrollableSheet(
        initialChildSize: 0.72,
        minChildSize: 0.45,
        maxChildSize: 0.92,
        expand: false,
        builder: (context, scrollController) => SafeArea(
          top: false,
          child: ListView(
            controller: scrollController,
            padding: const EdgeInsetsDirectional.fromSTEB(20, 12, 20, 24),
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
              const SizedBox(height: 18),
              Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: DalinColors.limeSoft,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      _iconFor(recipe.iconKey),
                      color: DalinColors.lime,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          recipe.titleText(lang),
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: DalinColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          ar
                              ? '${recipe.minutes} دقيقة · ${recipe.calories} سعرة · ${recipe.proteinGrams} جم بروتين'
                              : '${recipe.minutes} min · ${recipe.calories} kcal · ${recipe.proteinGrams} g protein',
                          style: const TextStyle(
                            fontSize: 13,
                            color: DalinColors.lime,
                            fontWeight: FontWeight.w600,
                            fontFeatures: _tabular,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                ar ? 'المكونات' : 'Ingredients',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: DalinColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              ...ingredients.map(
                (item) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 5),
                        child: Icon(
                          LucideIcons.check,
                          size: 15,
                          color: DalinColors.lime,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          item,
                          style: const TextStyle(
                            fontSize: 14,
                            height: 1.45,
                            color: DalinColors.body,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                ar ? 'طريقة التحضير' : 'Steps',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: DalinColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              for (var i = 0; i < steps.length; i++)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: DalinColors.surfaceElevated,
                          shape: BoxShape.circle,
                          border: Border.all(color: DalinColors.border),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          '${i + 1}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: DalinColors.lime,
                            fontFeatures: _tabular,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          steps[i],
                          style: const TextStyle(
                            fontSize: 14,
                            height: 1.5,
                            color: DalinColors.body,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 22),
              FilledButton.icon(
                onPressed: () async {
                  await state.addCustomMeal(
                    state.currentJourney.id,
                    dateKey(DateTime.now()),
                    name: recipe.titleText(lang),
                    proteinGrams: recipe.proteinGrams,
                    calories: recipe.calories,
                  );
                  if (sheetCtx.mounted) Navigator.pop(sheetCtx);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          ar
                              ? 'سجّلت "${recipe.titleText('ar')}" النهارده (+${recipe.proteinGrams} جم بروتين · ${recipe.calories} سعرة)'
                              : 'Logged "${recipe.titleText('en')}" today (+${recipe.proteinGrams}g protein · ${recipe.calories} kcal)',
                        ),
                      ),
                    );
                  }
                },
                icon: const Icon(LucideIcons.check, size: 18),
                label: Text(
                  ar ? 'أكلتها النهارده (سجّلها في وجباتي)' : 'I ate this today (log meal)',
                ),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () async {
                  await state.addShoppingItemsBatch(ingredients);
                  if (sheetCtx.mounted) Navigator.pop(sheetCtx);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          ar
                              ? 'تمت إضافة المكونات لقائمة التسوق'
                              : 'Ingredients added to shopping list',
                        ),
                      ),
                    );
                  }
                },
                icon: const Icon(Icons.shopping_cart_outlined, size: 18),
                label: Text(
                  ar
                      ? 'أضف المكونات لقائمة التسوق'
                      : 'Add ingredients to shopping list',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final ar = state.language == 'ar';
    final lang = state.language;
    final featured = quickRecipes.first;

    return Scaffold(
      backgroundColor: DalinColors.bg,
      appBar: AppBar(
        backgroundColor: DalinColors.bg,
        elevation: 0,
      ),
      body: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 4, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                ar ? 'وصفات سريعة' : 'Quick recipes',
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: DalinColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                ar ? 'عالية البروتين' : 'High protein & budget-friendly',
                style: const TextStyle(
                  fontSize: 14,
                  color: DalinColors.textSecondary,
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.separated(
                  physics: const BouncingScrollPhysics(),
                  itemCount: quickRecipes.length,
                  separatorBuilder: (_, __) =>
                      const Divider(color: DalinColors.border, height: 1),
                  itemBuilder: (context, i) {
                    final r = quickRecipes[i];
                    return InkWell(
                      onTap: () => _openRecipeSheet(context, r),
                      borderRadius: BorderRadius.circular(14),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 18,
                          horizontal: 4,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              _iconFor(r.iconKey),
                              color: DalinColors.lime,
                              size: 24,
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    r.titleText(lang),
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: DalinColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    ar
                                        ? '${r.minutes} دقيقة · ${r.calories} سعرة'
                                        : '${r.minutes} min · ${r.calories} kcal',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: DalinColors.textSecondary,
                                      fontFeatures: _tabular,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  ar
                                      ? '${r.proteinGrams} جم'
                                      : '${r.proteinGrams} g',
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                    color: DalinColors.textPrimary,
                                    fontFeatures: _tabular,
                                  ),
                                ),
                                Text(
                                  ar ? 'بروتين' : 'protein',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: DalinColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => _openRecipeSheet(context, featured),
                style: FilledButton.styleFrom(
                  backgroundColor: DalinColors.lime,
                  foregroundColor: DalinColors.onLime,
                  minimumSize: const Size.fromHeight(54),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                child: Text(
                  ar ? 'افتح وصفة الفراخ' : 'Open featured recipe',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                ar ? 'مكوناتها عندك في البيت' : 'Simple everyday ingredients',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  color: DalinColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
