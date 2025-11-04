// repositories/subcategories_repository.dart
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/firestore_service.dart';
import '../models/admin_models.dart';

class SubcategoriesRepository {
  SubcategoriesRepository(this._firestoreService);
  final FirestoreService _firestoreService;

  static const String _cacheKey = 'subcategories_cache';
  static const Duration _cacheDuration = Duration(hours: 1);

  Future<List<Subcategory>> getSubcategories({String? categoryId, bool forceRefresh = false}) async {
    if (!forceRefresh) {
      final cached = await _getCachedSubcategories(categoryId);
      if (cached != null) return cached;
    }

    final freshData = await _firestoreService.listSubcategories(categoryId: categoryId);
    await _cacheSubcategories(freshData, categoryId);
    return freshData;
  }

  Future<List<Subcategory>?> _getCachedSubcategories(String? categoryId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cacheKey = categoryId != null ? '${_cacheKey}_$categoryId' : _cacheKey;
      final cachedData = prefs.getString(cacheKey);

      if (cachedData != null) {
        final cache = json.decode(cachedData);
        final timestamp = DateTime.parse(cache['timestamp']);

        if (DateTime.now().difference(timestamp) < _cacheDuration) {
          final data = cache['subcategories'] as List;
          return data.map((s) => Subcategory.fromMap(s['id'], s['data'])).toList();
        } else {
          await prefs.remove(cacheKey);
        }
      }
    } catch (e) {
      await _clearCache(categoryId);
    }
    return null;
  }

  Future<void> _cacheSubcategories(List<Subcategory> subcategories, String? categoryId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cacheKey = categoryId != null ? '${_cacheKey}_$categoryId' : _cacheKey;
      final cacheData = {
        'timestamp': DateTime.now().toIso8601String(),
        'subcategories': subcategories.map((s) => {
          'id': s.id,
          'data': _convertSubcategoryToSerializable(s.toMap()),
        }).toList(),
      };
      await prefs.setString(cacheKey, json.encode(cacheData));
    } catch (e) {
      print('Error caching subcategories: $e');
    }
  }

  Map<String, dynamic> _convertSubcategoryToSerializable(Map<String, dynamic> subcategoryMap) {
    // Subcategories don't have timestamp fields, so just return as-is
    return Map<String, dynamic>.from(subcategoryMap);
  }

  Future<void> _clearCache([String? categoryId]) async {
    final prefs = await SharedPreferences.getInstance();
    if (categoryId != null) {
      await prefs.remove('${_cacheKey}_$categoryId');
    } else {
      final keys = prefs.getKeys().where((key) => key.startsWith(_cacheKey)).toList();
      for (final key in keys) {
        await prefs.remove(key);
      }
    }
  }

  Future<Subcategory> addSubcategory(Subcategory subcategory) async {
    final result = await _firestoreService.createSubcategory(subcategory);
    await _clearCache();
    return result;
  }

  Future<void> updateSubcategory(Subcategory subcategory) async {
    await _firestoreService.updateSubcategory(subcategory);
    await _clearCache();
  }

  Future<void> deleteSubcategory(String id) async {
    await _firestoreService.deleteSubcategory(id);
    await _clearCache();
  }

  Future<Subcategory?> getSubcategoryById(String id) async {
    return await _firestoreService.getSubcategory(id);
  }
}