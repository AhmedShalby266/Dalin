/// Feature-first domain models & pure-Dart calculator for the Egyptian food database.
/// Zero Flutter imports so it can be tested directly with pure Dart.

enum FoodCategory {
  egyptianBreakfast,
  protein,
  carbsAndBread,
  dairyAndEggs,
  egyptianDishes,
  fruitsAndVeg,
  fatsAndNuts,
}

extension FoodCategoryLabel on FoodCategory {
  String label({required bool ar}) {
    return switch (this) {
      FoodCategory.egyptianBreakfast => ar ? 'فطار مصري' : 'Egyptian breakfast',
      FoodCategory.protein => ar ? 'بروتين' : 'Protein',
      FoodCategory.carbsAndBread => ar ? 'كارب وعيش' : 'Carbs & bread',
      FoodCategory.dairyAndEggs => ar ? 'ألبان وبيض' : 'Dairy & eggs',
      FoodCategory.egyptianDishes => ar ? 'أكلات مصرية' : 'Egyptian dishes',
      FoodCategory.fruitsAndVeg => ar ? 'فاكهة وخضار' : 'Fruits & veg',
      FoodCategory.fatsAndNuts => ar ? 'دهون ومكسرات' : 'Fats & nuts',
    };
  }
}

/// One food item with standard nutrition values per 100 grams, plus an optional
/// common Egyptian household serving shortcut (e.g., 1 baladi loaf = 90 g).
class EgyptianFoodItem {
  const EgyptianFoodItem({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.category,
    required this.caloriesPer100g,
    required this.proteinPer100g,
    required this.carbsPer100g,
    required this.fatPer100g,
    this.servingGrams = 100,
    this.servingLabelAr = '100 جم',
    this.servingLabelEn = '100 g',
    this.aliases = const [],
    this.isFromOpenFoodFacts = false,
  });

  final String id;
  final String nameAr;
  final String nameEn;
  final FoodCategory category;

  final double caloriesPer100g;
  final double proteinPer100g;
  final double carbsPer100g;
  final double fatPer100g;

  /// Handy local household portion in grams (e.g. 90g for 1 baladi bread loaf).
  final int servingGrams;
  final String servingLabelAr;
  final String servingLabelEn;

  /// Extra Egyptian Arabic spelling variants / slang terms for instant matching.
  final List<String> aliases;
  final bool isFromOpenFoodFacts;

  String displayName({required bool ar}) => ar ? nameAr : nameEn;
  String servingLabel({required bool ar}) =>
      ar ? servingLabelAr : servingLabelEn;
}

/// Exact macro breakdown calculated for a specific gram weight of a food item.
class CalculatedFoodMacros {
  const CalculatedFoodMacros({
    required this.grams,
    required this.calories,
    required this.proteinGrams,
    required this.carbsGrams,
    required this.fatGrams,
  });

  final double grams;
  final int calories;
  final int proteinGrams;
  final int carbsGrams;
  final int fatGrams;
}

/// Pure-Dart nutrition calculator and Arabic-aware search engine.
class FoodNutritionCalculator {
  /// Calculates calories, protein, carbs, and fats for [grams] of [food].
  static CalculatedFoodMacros forGrams(EgyptianFoodItem food, double grams) {
    final safeGrams = (!grams.isFinite || grams <= 0) ? 0.0 : grams;
    final factor = safeGrams / 100.0;
    return CalculatedFoodMacros(
      grams: safeGrams,
      calories: (food.caloriesPer100g * factor).round(),
      proteinGrams: (food.proteinPer100g * factor).round(),
      carbsGrams: (food.carbsPer100g * factor).round(),
      fatGrams: (food.fatPer100g * factor).round(),
    );
  }

  /// Normalizes Arabic & English text for forgiving search:
  /// strips diacritics, unifies alef forms (أ إ آ -> ا), taa marbuta (ة -> ه),
  /// and alef maqsura (ى -> ي).
  static String normalizeQuery(String raw) {
    var s = raw.trim().toLowerCase();
    // Remove Arabic tashkeel / harakat.
    s = s.replaceAll(RegExp(r'[\u064B-\u065F\u0670]'), '');
    s = s
        .replaceAll('أ', 'ا')
        .replaceAll('إ', 'ا')
        .replaceAll('آ', 'ا')
        .replaceAll('ة', 'ه')
        .replaceAll('ى', 'ي')
        .replaceAll('ؤ', 'و')
        .replaceAll('ئ', 'ي');
    return s;
  }

  /// Filters [foods] by optional [category] and Arabic/English [query].
  static List<EgyptianFoodItem> search(
    List<EgyptianFoodItem> foods, {
    String query = '',
    FoodCategory? category,
  }) {
    final normQ = normalizeQuery(query);
    return foods.where((item) {
      if (category != null && item.category != category) return false;
      if (normQ.isEmpty) return true;
      if (normalizeQuery(item.nameAr).contains(normQ)) return true;
      if (normalizeQuery(item.nameEn).contains(normQ)) return true;
      for (final alias in item.aliases) {
        if (normalizeQuery(alias).contains(normQ)) return true;
      }
      return false;
    }).toList();
  }
}
