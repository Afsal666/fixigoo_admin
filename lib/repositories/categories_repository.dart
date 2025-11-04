// repositories/categories_repository.dart
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/firestore_service.dart';
import '../models/admin_models.dart';

class CategoriesRepository {
  CategoriesRepository(this._firestoreService);
  final FirestoreService _firestoreService;

  static const String _cacheKey = 'categories_cache';
  static const Duration _cacheDuration = Duration(hours: 1);

  Future<List<Category>> getCategories({String? superCategoryId, bool forceRefresh = false}) async {
    if (!forceRefresh) {
      final cached = await _getCachedCategories(superCategoryId);
      if (cached != null) return cached;
    }

    final freshData = await _firestoreService.listCategories(superCategoryId: superCategoryId);
    await _cacheCategories(freshData, superCategoryId);
    return freshData;
  }

  Future<List<Category>?> _getCachedCategories(String? superCategoryId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cacheKey = superCategoryId != null ? '${_cacheKey}_$superCategoryId' : _cacheKey;
      final cachedData = prefs.getString(cacheKey);

      if (cachedData != null) {
        final cache = json.decode(cachedData);
        final timestamp = DateTime.parse(cache['timestamp']);

        if (DateTime.now().difference(timestamp) < _cacheDuration) {
          final data = cache['categories'] as List;
          return data.map((c) => Category.fromMap(c['id'], c['data'])).toList();
        } else {
          await prefs.remove(cacheKey);
        }
      }
    } catch (e) {
      await _clearCache(superCategoryId);
    }
    return null;
  }

  Future<void> _cacheCategories(List<Category> categories, String? superCategoryId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cacheKey = superCategoryId != null ? '${_cacheKey}_$superCategoryId' : _cacheKey;
      final cacheData = {
        'timestamp': DateTime.now().toIso8601String(),
        'categories': categories.map((c) => {
          'id': c.id,
          'data': _convertCategoryToSerializable(c.toMap()),
        }).toList(),
      };
      await prefs.setString(cacheKey, json.encode(cacheData));
    } catch (e) {
      print('Error caching categories: $e');
    }
  }

  Map<String, dynamic> _convertCategoryToSerializable(Map<String, dynamic> categoryMap) {
    // Categories don't have timestamp fields, so just return as-is
    return Map<String, dynamic>.from(categoryMap);
  }

  Future<void> _clearCache([String? superCategoryId]) async {
    final prefs = await SharedPreferences.getInstance();
    if (superCategoryId != null) {
      await prefs.remove('${_cacheKey}_$superCategoryId');
    } else {
      final keys = prefs.getKeys().where((key) => key.startsWith(_cacheKey)).toList();
      for (final key in keys) {
        await prefs.remove(key);
      }
    }
  }

  Future<Category?> getCategoryById(String id) async {
    return await _firestoreService.getCategory(id);
  }

  Future<Category> addCategory(Category category) async {
    final result = await _firestoreService.createCategory(category);
    await _clearCache();
    return result;
  }

  Future<void> updateCategory(Category category) async {
    await _firestoreService.updateCategory(category);
    await _clearCache();
  }

  Future<void> deleteCategory(String id) async {
    await _firestoreService.deleteCategory(id);
    await _clearCache();
  }
}