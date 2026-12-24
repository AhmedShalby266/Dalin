import 'dart:convert';
import 'dart:io';

import '../domain/food_item.dart';

/// Lightweight, zero-dependency Open Food Facts v2 search client using Dart's
/// built-in [HttpClient], inspired by Open Food Facts official Flutter conventions.
/// Used optionally when the user searches for packaged supermarket products
/// not present in the offline Egyptian database.
class OpenFoodFactsClient {
  static Future<List<EgyptianFoodItem>> searchProducts(
    String query, {
    int pageSize = 10,
  }) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return const [];

    final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
    try {
      final uri = Uri.https(
        'world.openfoodfacts.org',
        '/cgi/search.pl',
        <String, String>{
          'search_terms': trimmed,
          'search_simple': '1',
          'action': 'process',
          'json': '1',
          'page_size': '$pageSize',
          'fields': 'code,product_name,product_name_ar,brands,nutriments',
        },
      );
      final req = await client.getUrl(uri);
      req.headers.set(
        HttpHeaders.userAgentHeader,
        'DalinNutritionTracker/1.2 (Android; Flutter)',
      );
      final resp = await req.close().timeout(const Duration(seconds: 10));
      if (resp.statusCode != 200) return const [];
      final body = await resp.transform(utf8.decoder).join();
      final decoded = jsonDecode(body);
      if (decoded is! Map<String, dynamic>) return const [];
      final products = decoded['products'];
      if (products is! List) return const [];

      final results = <EgyptianFoodItem>[];
      for (final raw in products) {
        if (raw is! Map) continue;
        final map = Map<String, dynamic>.from(raw);
        final nutriments = map['nutriments'] is Map
            ? Map<String, dynamic>.from(map['nutriments'] as Map)
            : const <String, dynamic>{};

        final kcal = _num(nutriments['energy-kcal_100g']) ??
            ((_num(nutriments['energy_100g']) ?? 0) / 4.184);
        final protein = _num(nutriments['proteins_100g']) ?? 0;
        final carbs = _num(nutriments['carbohydrates_100g']) ?? 0;
        final fat = _num(nutriments['fat_100g']) ?? 0;
        if (kcal <= 0 && protein <= 0 && carbs <= 0 && fat <= 0) continue;

        final nameAr = (map['product_name_ar'] as String?)?.trim();
        final nameGeneric = (map['product_name'] as String?)?.trim();
        final brand = (map['brands'] as String?)?.trim();
        final baseName = (nameAr != null && nameAr.isNotEmpty)
            ? nameAr
            : (nameGeneric ?? '');
        if (baseName.isEmpty) continue;

        final fullLabel = (brand != null && brand.isNotEmpty)
            ? '$baseName ($brand)'
            : baseName;

        results.add(
          EgyptianFoodItem(
            id: 'off_${map['code'] ?? results.length}',
            nameAr: fullLabel,
            nameEn: (nameGeneric != null && nameGeneric.isNotEmpty)
                ? ((brand != null && brand.isNotEmpty)
                    ? '$nameGeneric ($brand)'
                    : nameGeneric)
                : fullLabel,
            category: FoodCategory.egyptianDishes,
            caloriesPer100g: kcal,
            proteinPer100g: protein,
            carbsPer100g: carbs,
            fatPer100g: fat,
            servingGrams: 100,
            servingLabelAr: '100 جم',
            servingLabelEn: '100 g',
            isFromOpenFoodFacts: true,
          ),
        );
      }
      return results;
    } catch (_) {
      return const [];
    } finally {
      client.close(force: true);
    }
  }

  static double? _num(dynamic v) {
    if (v is num && v.isFinite) return v.toDouble();
    if (v is String) return double.tryParse(v);
    return null;
  }
}
