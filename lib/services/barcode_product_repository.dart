import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class BarcodeProduct {
  final String barcode, name, servingLabel;
  final String? brand, imageUrl;
  final int calories, protein, carbs, fats;
  const BarcodeProduct({
    required this.barcode,
    required this.name,
    required this.servingLabel,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fats,
    this.brand,
    this.imageUrl,
  });
  Map<String, dynamic> toJson() => {
    'barcode': barcode,
    'name': name,
    'servingLabel': servingLabel,
    'calories': calories,
    'protein': protein,
    'carbs': carbs,
    'fats': fats,
    'brand': brand,
    'imageUrl': imageUrl,
  };
  factory BarcodeProduct.fromJson(Map<String, dynamic> json) => BarcodeProduct(
    barcode: json['barcode'] as String,
    name: json['name'] as String,
    servingLabel: json['servingLabel'] as String,
    calories: json['calories'] as int,
    protein: json['protein'] as int,
    carbs: json['carbs'] as int,
    fats: json['fats'] as int,
    brand: json['brand'] as String?,
    imageUrl: json['imageUrl'] as String?,
  );
}

/// Flutter equivalent of Android BarcodeProductRepository: a small local cache
/// backed by Open Food Facts for nutrition products scanned by barcode.
class BarcodeProductRepository {
  static const _cacheKey = 'barcode_products_v1';
  Future<BarcodeProduct?> find(String barcode) async {
    final prefs = await SharedPreferences.getInstance();
    final cache = Map<String, dynamic>.from(
      jsonDecode(prefs.getString(_cacheKey) ?? '{}') as Map,
    );
    if (cache[barcode] is Map) {
      return BarcodeProduct.fromJson(
        Map<String, dynamic>.from(cache[barcode] as Map),
      );
    }
    try {
      final response = await http
          .get(
            Uri.parse(
              'https://world.openfoodfacts.org/api/v2/product/$barcode.json',
            ),
            headers: const {'User-Agent': 'CaloLens/1.0'},
          )
          .timeout(const Duration(seconds: 12));
      if (response.statusCode < 200 || response.statusCode > 299) return null;
      final root = jsonDecode(response.body) as Map<String, dynamic>;
      if (root['status'] != 1 || root['product'] is! Map) return null;
      final product = _parse(
        barcode,
        Map<String, dynamic>.from(root['product'] as Map),
      );
      if (product != null) {
        cache[barcode] = product.toJson();
        await prefs.setString(_cacheKey, jsonEncode(cache));
      }
      return product;
    } catch (_) {
      return null;
    }
  }

  BarcodeProduct? _parse(String barcode, Map<String, dynamic> product) {
    final name = ('${product['product_name'] ?? ''}').trim().isNotEmpty
        ? '${product['product_name']}'.trim()
        : '${product['product_name_en'] ?? ''}'.trim();
    if (name.isEmpty || product['nutriments'] is! Map) return null;
    final nutrients = Map<String, dynamic>.from(product['nutriments'] as Map);
    final quantity = _number(product['serving_quantity']);
    final factor = (quantity ?? 100) / 100;
    int nutrient(String serving, String per100) =>
        (_number(nutrients[serving]) ??
                ((_number(nutrients[per100]) ?? 0) * factor))
            .round()
            .clamp(0, 100000);
    final calories =
        nutrients.containsKey('energy-kcal_serving') ||
            nutrients.containsKey('energy-kcal_100g')
        ? nutrient('energy-kcal_serving', 'energy-kcal_100g')
        : (nutrient('energy_serving', 'energy_100g') / 4.184).round();
    if (calories <= 0) return null;
    return BarcodeProduct(
      barcode: barcode,
      name: name,
      brand: '${product['brands'] ?? ''}'.trim().isEmpty
          ? null
          : '${product['brands']}'.trim(),
      imageUrl:
          '${product['image_front_url'] ?? product['image_url'] ?? ''}'
              .trim()
              .isEmpty
          ? null
          : '${product['image_front_url'] ?? product['image_url']}'.trim(),
      servingLabel: '${product['serving_size'] ?? ''}'.trim().isNotEmpty
          ? '${product['serving_size']}'.trim()
          : '${quantity?.round() ?? 100} g',
      calories: calories,
      protein: nutrient('proteins_serving', 'proteins_100g'),
      carbs: nutrient('carbohydrates_serving', 'carbohydrates_100g'),
      fats: nutrient('fat_serving', 'fat_100g'),
    );
  }

  double? _number(Object? value) =>
      value is num ? value.toDouble() : double.tryParse('$value');
}
