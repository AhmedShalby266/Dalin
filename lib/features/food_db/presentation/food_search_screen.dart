import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../logic.dart';
import '../../../state/app_state.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/dalin_ui.dart';
import '../data/egyptian_foods_data.dart';
import '../data/open_food_facts_client.dart';
import '../domain/food_item.dart';

/// Interactive Egyptian food database with Arabic-normalized search, category
/// & favorites filters, optional Open Food Facts online lookup, and exact gram calculator.
class EgyptianFoodSearchScreen extends StatefulWidget {
  const EgyptianFoodSearchScreen({
    super.key,
    this.dateIso,
    this.initialMealSlot = 'lunch',
  });

  final String? dateIso;
  final String initialMealSlot;

  @override
  State<EgyptianFoodSearchScreen> createState() =>
      _EgyptianFoodSearchScreenState();
}

class _EgyptianFoodSearchScreenState extends State<EgyptianFoodSearchScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  FoodCategory? _selectedCategory;
  bool _favoritesOnly = false;
  bool _loadingOnline = false;
  bool _onlineSearched = false;
  List<EgyptianFoodItem> _onlineResults = const [];

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _searchOpenFoodFacts() async {
    final q = _searchCtrl.text.trim();
    if (q.length < 2 || _loadingOnline) return;
    setState(() {
      _loadingOnline = true;
      _onlineSearched = true;
    });
    final items = await OpenFoodFactsClient.searchProducts(q, pageSize: 10);
    if (!mounted) return;
    setState(() {
      _loadingOnline = false;
      _onlineResults = items;
    });
  }

  String _mealSlotLabel(String slot, {required bool ar}) {
    return switch (slot) {
      'breakfast' => ar ? 'فطار' : 'Breakfast',
      'lunch' => ar ? 'غداء' : 'Lunch',
      'dinner' => ar ? 'عشاء' : 'Dinner',
      _ => ar ? 'سناك' : 'Snack',
    };
  }

  String _fmtGramNumber(double g) {
    final fixed = g.toStringAsFixed(1);
    return fixed.endsWith('.0') ? fixed.substring(0, fixed.length - 2) : fixed;
  }

  Future<void> _openGramSheet(
    BuildContext context, {
    required EgyptianFoodItem food,
    required AppState state,
    required bool ar,
  }) async {
    final t = AppTheme.tokens(context);
    final initialGrams =
        food.servingGrams > 0 ? food.servingGrams.toDouble() : 100.0;
    final gramsCtrl = TextEditingController(text: _fmtGramNumber(initialGrams));
    var currentGrams = initialGrams;
    var selectedSlot = widget.initialMealSlot;
    final targetDate = widget.dateIso ?? dateKey(DateTime.now());
    final journeyId = state.currentJourney.id;

    final standardPresets = [50, 100, 150, 200]
        .where((g) => g != food.servingGrams)
        .toList();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: t.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (sheetCtx, setSheetState) {
            final st = AppTheme.tokens(sheetCtx);
            final calc = FoodNutritionCalculator.forGrams(food, currentGrams);

            void applyGrams(double next) {
              final clamped = next.clamp(5.0, 2000.0);
              setSheetState(() {
                currentGrams = clamped;
                gramsCtrl.text = _fmtGramNumber(clamped);
              });
            }

            Widget macroCell({
              required String label,
              required String value,
              Color? valueColor,
            }) {
              return Expanded(
                child: Column(
                  children: [
                    Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: valueColor ?? st.textPrimary,
                        fontFeatures: DalinFormat.tabular,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        color: st.textSecondary,
                      ),
                    ),
                  ],
                ),
              );
            }

            return Padding(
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
                      const DalinSheetHandle(),
                      const SizedBox(height: 16),
                      Text(
                        food.displayName(ar: ar),
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          color: st.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        ar
                            ? 'لكل 100 جم: ${food.caloriesPer100g.round()} سعرة · بروتين ${food.proteinPer100g.toStringAsFixed(1)} · كارب ${food.carbsPer100g.toStringAsFixed(1)} · دهون ${food.fatPer100g.toStringAsFixed(1)}'
                            : 'Per 100 g: ${food.caloriesPer100g.round()} kcal · P ${food.proteinPer100g.toStringAsFixed(1)} · C ${food.carbsPer100g.toStringAsFixed(1)} · F ${food.fatPer100g.toStringAsFixed(1)}',
                        style: TextStyle(
                          fontSize: 12,
                          color: st.textSecondary,
                          fontFeatures: DalinFormat.tabular,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Meal slot picker
                      Text(
                        ar ? 'توقيت الوجبة' : 'Meal slot',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: st.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: ['breakfast', 'lunch', 'dinner', 'snack']
                            .map((slot) {
                          final active = selectedSlot == slot;
                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 3),
                              child: InkWell(
                                onTap: () =>
                                    setSheetState(() => selectedSlot = slot),
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  height: 38,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: active
                                        ? st.primarySoft
                                        : st.surfaceElevated,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: active ? st.primary : st.border,
                                    ),
                                  ),
                                  child: Text(
                                    _mealSlotLabel(slot, ar: ar),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: active
                                          ? st.primary
                                          : st.textPrimary,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 16),

                      // Quick portion & gram shortcuts
                      Text(
                        ar ? 'الكمية بالجرام' : 'Weight in grams',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: st.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          ChoiceChip(
                            selected:
                                (currentGrams - food.servingGrams).abs() < 0.5,
                            selectedColor: st.primarySoft,
                            backgroundColor: st.surfaceElevated,
                            side: BorderSide(
                              color:
                                  (currentGrams - food.servingGrams).abs() < 0.5
                                      ? st.primary
                                      : st.border,
                            ),
                            label: Text(
                              food.servingLabel(ar: ar),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: (currentGrams - food.servingGrams)
                                            .abs() <
                                        0.5
                                    ? st.primary
                                    : st.textPrimary,
                              ),
                            ),
                            onSelected: (_) =>
                                applyGrams(food.servingGrams.toDouble()),
                          ),
                          for (final g in standardPresets)
                            ChoiceChip(
                              selected: (currentGrams - g).abs() < 0.5,
                              selectedColor: st.primarySoft,
                              backgroundColor: st.surfaceElevated,
                              side: BorderSide(
                                color: (currentGrams - g).abs() < 0.5
                                    ? st.primary
                                    : st.border,
                              ),
                              label: Text(
                                ar ? '$g جم' : '$g g',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: (currentGrams - g).abs() < 0.5
                                      ? st.primary
                                      : st.textPrimary,
                                  fontFeatures: DalinFormat.tabular,
                                ),
                              ),
                              onSelected: (_) => applyGrams(g.toDouble()),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Numeric gram input + steppers
                      Row(
                        children: [
                          IconButton(
                            onPressed: () => applyGrams(currentGrams - 25),
                            style: IconButton.styleFrom(
                              backgroundColor: st.surfaceElevated,
                              minimumSize: const Size(46, 46),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                                side: BorderSide(color: st.border),
                              ),
                            ),
                            icon: Icon(
                              LucideIcons.minus,
                              size: 18,
                              color: st.textPrimary,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: gramsCtrl,
                              textAlign: TextAlign.center,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: st.textPrimary,
                                fontFeatures: DalinFormat.tabular,
                              ),
                              decoration: InputDecoration(
                                suffixText: ar ? 'جم' : 'g',
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                              ),
                              onChanged: (raw) {
                                final parsed = double.tryParse(
                                  raw.trim().replaceAll(',', '.'),
                                );
                                setSheetState(() {
                                  currentGrams =
                                      (parsed != null && parsed > 0)
                                          ? parsed
                                          : 0;
                                });
                              },
                            ),
                          ),
                          const SizedBox(width: 10),
                          IconButton(
                            onPressed: () => applyGrams(currentGrams + 25),
                            style: IconButton.styleFrom(
                              backgroundColor: st.primarySoft,
                              minimumSize: const Size(46, 46),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                                side: BorderSide(
                                  color: st.primary.withValues(alpha: 0.4),
                                ),
                              ),
                            ),
                            icon: Icon(
                              LucideIcons.plus,
                              size: 18,
                              color: st.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Live 4-macro calculation strip
                      Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 14,
                          horizontal: 8,
                        ),
                        decoration: BoxDecoration(
                          color: st.surfaceElevated,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: IntrinsicHeight(
                          child: Row(
                            children: [
                              macroCell(
                                label: ar ? 'سعرة' : 'kcal',
                                value: '${calc.calories}',
                                valueColor: st.primary,
                              ),
                              VerticalDivider(width: 1, color: st.border),
                              macroCell(
                                label: ar ? 'بروتين' : 'Protein',
                                value: '${calc.proteinGrams}${ar ? ' جم' : 'g'}',
                                valueColor: st.emerald,
                              ),
                              VerticalDivider(width: 1, color: st.border),
                              macroCell(
                                label: ar ? 'كارب' : 'Carbs',
                                value: '${calc.carbsGrams}${ar ? ' جم' : 'g'}',
                                valueColor: st.amber,
                              ),
                              VerticalDivider(width: 1, color: st.border),
                              macroCell(
                                label: ar ? 'دهون' : 'Fat',
                                value: '${calc.fatGrams}${ar ? ' جم' : 'g'}',
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),

                      FilledButton.icon(
                        onPressed: currentGrams <= 0
                            ? null
                            : () async {
                                await state.addCustomMeal(
                                  journeyId,
                                  targetDate,
                                  name: food.displayName(ar: ar),
                                  proteinGrams: calc.proteinGrams,
                                  carbsGrams: calc.carbsGrams,
                                  fatGrams: calc.fatGrams,
                                  calories: calc.calories,
                                  grams: currentGrams,
                                  mealSlot: selectedSlot,
                                );
                                if (!sheetCtx.mounted) return;
                                Navigator.pop(sheetCtx);
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        ar
                                            ? 'أضفت ${food.displayName(ar: true)} (${_fmtGramNumber(currentGrams)} جم · ${calc.calories} سعرة)'
                                            : 'Logged ${food.displayName(ar: false)} (${_fmtGramNumber(currentGrams)} g · ${calc.calories} kcal)',
                                      ),
                                    ),
                                  );
                                }
                              },
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(52),
                        ),
                        icon: const Icon(LucideIcons.check, size: 18),
                        label: Text(
                          ar
                              ? 'إضافة لـ ${_mealSlotLabel(selectedSlot, ar: true)}'
                              : 'Add to ${_mealSlotLabel(selectedSlot, ar: false)}',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    gramsCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final t = AppTheme.tokens(context);
    final ar = state.language == 'ar';
    final query = _searchCtrl.text;

    var localMatches = FoodNutritionCalculator.search(
      egyptianFoodsDatabase,
      query: query,
      category: _selectedCategory,
    );
    if (_favoritesOnly) {
      localMatches =
          localMatches.where((f) => state.isFavoriteFood(f.id)).toList();
    }

    final allShown = <EgyptianFoodItem>[
      ...localMatches,
      if (!_favoritesOnly && _onlineResults.isNotEmpty) ..._onlineResults,
    ];

    return Scaffold(
      backgroundColor: t.bg,
      appBar: AppBar(
        backgroundColor: t.bg,
        elevation: 0,
        title: Text(
          ar ? 'الأطعمة المصرية' : 'Egyptian foods',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: t.textPrimary,
          ),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DalinPageHeader(
                  title: ar
                      ? 'قاعدة الأطعمة بالجرام'
                      : 'Egyptian food database',
                  subtitle: ar
                      ? '${egyptianFoodsDatabase.length} صنف مصري بقيم دقيقة لكل 100 جم · يعمل بدون إنترنت'
                      : '${egyptianFoodsDatabase.length} Egyptian foods per 100 g · works offline',
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _searchCtrl,
                  onChanged: (_) => setState(() {
                    if (_searchCtrl.text.trim().isEmpty) {
                      _onlineResults = const [];
                      _onlineSearched = false;
                    }
                  }),
                  decoration: InputDecoration(
                    hintText: ar
                        ? 'ابحث: فول، عيش بلدي، كشري، فراخ، جبن قريش...'
                        : 'Search: foul, baladi bread, koshary, chicken...',
                    prefixIcon: Icon(
                      LucideIcons.utensils,
                      color: t.textSecondary,
                      size: 18,
                    ),
                    suffixIcon: query.isEmpty
                        ? null
                        : IconButton(
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() {
                                _onlineResults = const [];
                                _onlineSearched = false;
                              });
                            },
                            icon: Icon(
                              LucideIcons.trash2,
                              size: 17,
                              color: t.textSecondary,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),

          // Category & Favorites chips
          SizedBox(
            height: 42,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: ChoiceChip(
                    selected: _favoritesOnly,
                    selectedColor: t.emeraldSoft,
                    backgroundColor: t.surface,
                    side: BorderSide(
                      color: _favoritesOnly ? t.emerald : t.border,
                    ),
                    label: Text(
                      ar
                          ? 'المفضلة (${state.favoriteFoodIds.length})'
                          : 'Favorites (${state.favoriteFoodIds.length})',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: _favoritesOnly ? t.emerald : t.textPrimary,
                      ),
                    ),
                    onSelected: (_) => setState(() {
                      _favoritesOnly = !_favoritesOnly;
                      if (_favoritesOnly) _selectedCategory = null;
                    }),
                  ),
                ),
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: ChoiceChip(
                    selected: !_favoritesOnly && _selectedCategory == null,
                    selectedColor: t.primarySoft,
                    backgroundColor: t.surface,
                    side: BorderSide(
                      color: !_favoritesOnly && _selectedCategory == null
                          ? t.primary
                          : t.border,
                    ),
                    label: Text(
                      ar ? 'الكل (${egyptianFoodsDatabase.length})' : 'All',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: !_favoritesOnly && _selectedCategory == null
                            ? t.primary
                            : t.textPrimary,
                      ),
                    ),
                    onSelected: (_) => setState(() {
                      _favoritesOnly = false;
                      _selectedCategory = null;
                    }),
                  ),
                ),
                for (final cat in FoodCategory.values)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: ChoiceChip(
                      selected: !_favoritesOnly && _selectedCategory == cat,
                      selectedColor: t.primarySoft,
                      backgroundColor: t.surface,
                      side: BorderSide(
                        color: !_favoritesOnly && _selectedCategory == cat
                            ? t.primary
                            : t.border,
                      ),
                      label: Text(
                        cat.label(ar: ar),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: !_favoritesOnly && _selectedCategory == cat
                              ? t.primary
                              : t.textPrimary,
                        ),
                      ),
                      onSelected: (_) => setState(() {
                        _favoritesOnly = false;
                        _selectedCategory =
                            _selectedCategory == cat ? null : cat;
                      }),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Optional online Open Food Facts lookup for packaged products
          if (query.trim().length >= 2)
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 8),
              child: OutlinedButton.icon(
                onPressed: _loadingOnline ? null : _searchOpenFoodFacts,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(42),
                ),
                icon: _loadingOnline
                    ? SizedBox(
                        width: 15,
                        height: 15,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: t.primary,
                        ),
                      )
                    : Icon(
                        LucideIcons.zap,
                        size: 16,
                        color: t.primary,
                      ),
                label: Text(
                  ar
                      ? 'بحث أونلاين في Open Food Facts عن منتجات السوبرماركت'
                      : 'Search online in Open Food Facts for packaged items',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ),

          // Food list
          Expanded(
            child: allShown.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            LucideIcons.utensils,
                            size: 34,
                            color: t.textMuted,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            ar
                                ? (_favoritesOnly
                                    ? 'مفيش أكلات مفضلة لسه — اضغط علامة التثبيت جنب أي أكلة'
                                    : (_onlineSearched
                                        ? 'مفيش نتائج مطابقة محلياً أو أونلاين'
                                        : 'مفيش نتيجة محلية — جرّب البحث أونلاين فوق'))
                                : (_favoritesOnly
                                    ? 'No favorite foods yet — tap the pin icon on any food'
                                    : (_onlineSearched
                                        ? 'No matching foods found offline or online'
                                        : 'No local match — try online search above')),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              color: t.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.separated(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 16, 24),
                    itemCount: allShown.length,
                    separatorBuilder: (_, __) =>
                        Divider(height: 1, color: t.border),
                    itemBuilder: (context, index) {
                      final item = allShown[index];
                      final isFav = state.isFavoriteFood(item.id);
                      return InkWell(
                        onTap: () => _openGramSheet(
                          context,
                          food: item,
                          state: state,
                          ar: ar,
                        ),
                        borderRadius: BorderRadius.circular(14),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: 14,
                            horizontal: 4,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Flexible(
                                          child: Text(
                                            item.displayName(ar: ar),
                                            style: TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w700,
                                              color: t.textPrimary,
                                            ),
                                          ),
                                        ),
                                        if (item.isFromOpenFoodFacts) ...[
                                          const SizedBox(width: 6),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: t.surfaceElevated,
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              'OFF',
                                              style: TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.w700,
                                                color: t.primary,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      ar
                                          ? '100 جم · ${item.caloriesPer100g.round()} سعرة · ب ${item.proteinPer100g.toStringAsFixed(1)} · ك ${item.carbsPer100g.toStringAsFixed(1)} · د ${item.fatPer100g.toStringAsFixed(1)}'
                                          : '100g · ${item.caloriesPer100g.round()} kcal · P ${item.proteinPer100g.toStringAsFixed(1)} · C ${item.carbsPer100g.toStringAsFixed(1)} · F ${item.fatPer100g.toStringAsFixed(1)}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: t.textSecondary,
                                        fontFeatures: DalinFormat.tabular,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      ar
                                          ? 'الحصة الشائعة: ${item.servingLabel(ar: true)}'
                                          : 'Typical serving: ${item.servingLabel(ar: false)}',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: t.textMuted,
                                        fontFeatures: DalinFormat.tabular,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (!item.isFromOpenFoodFacts) ...[
                                IconButton(
                                  onPressed: () =>
                                      state.toggleFavoriteFood(item.id),
                                  tooltip: ar
                                      ? (isFav ? 'إزالة من المفضلة' : 'حفظ في المفضلة')
                                      : (isFav ? 'Remove favorite' : 'Favorite'),
                                  icon: Icon(
                                    isFav
                                        ? LucideIcons.checkCircle2
                                        : LucideIcons.circle,
                                    size: 19,
                                    color: isFav ? t.emerald : t.textMuted,
                                  ),
                                ),
                              ],
                              Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: t.primarySoft,
                                  borderRadius: BorderRadius.circular(11),
                                ),
                                alignment: Alignment.center,
                                child: Icon(
                                  LucideIcons.plus,
                                  size: 18,
                                  color: t.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
