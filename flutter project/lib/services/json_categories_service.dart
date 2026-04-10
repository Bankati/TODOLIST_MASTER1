/// Consommation des données JSON (catégories) avec mise en cache.
/// Charge depuis assets ou URL, avec cache via SharedPreferences (niveau 3).
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/category_json.dart';
import '../core/constants/app_constants.dart';

class JsonCategoriesService {
  static const String _assetPath = 'assets/data/categories.json';
  static const String _cacheKey = AppConstants.keyJsonCategoriesCache;
  static const String _cacheTimeKey = AppConstants.keyJsonCategoriesCacheTime;

  /// Charge les catégories : d'abord depuis le cache si valide, sinon asset ou réseau.
  Future<List<CategoryJson>> getCategories({String? remoteUrl}) async {
    final prefs = await SharedPreferences.getInstance();
    final cached = prefs.getString(_cacheKey);
    final cacheTime = prefs.getInt(_cacheTimeKey);
    final now = DateTime.now().millisecondsSinceEpoch;
    final maxAge = AppConstants.cacheMaxAgeMinutes * 60 * 1000;

    if (cached != null &&
        cacheTime != null &&
        (now - cacheTime) < maxAge) {
      final list = jsonDecode(cached) as List<dynamic>?;
      return CategoryJson.listFromJson(list);
    }

    List<CategoryJson> list = [];
    if (remoteUrl != null && remoteUrl.isNotEmpty) {
      try {
        final response = await http.get(Uri.parse(remoteUrl)).timeout(
          const Duration(seconds: 10),
        );
        if (response.statusCode == 200) {
          final decoded = jsonDecode(response.body);
          list = CategoryJson.listFromJson(decoded is List ? decoded : null);
        }
      } catch (_) {
        // Fallback sur asset en cas d'erreur réseau
      }
    }
    if (list.isEmpty) {
      final str = await rootBundle.loadString(_assetPath);
      final decoded = jsonDecode(str);
      list = CategoryJson.listFromJson(decoded is List ? decoded : null);
    }

    if (list.isNotEmpty) {
      await prefs.setString(_cacheKey, jsonEncode(list.map((e) => {
            'id': e.id,
            'label': e.label,
            'icon': e.icon,
            'color': e.color,
          }).toList()));
      await prefs.setInt(_cacheTimeKey, now);
    }
    return list;
  }

  /// Invalide le cache (utile pour tests ou refresh manuel).
  Future<void> clearCache() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_cacheKey);
    await prefs.remove(_cacheTimeKey);
  }
}
