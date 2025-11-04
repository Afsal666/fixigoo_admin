// repositories/banners_repository.dart
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/firestore_service.dart';
import '../models/admin_models.dart';

class BannersRepository {
  BannersRepository(this._firestoreService);
  final FirestoreService _firestoreService;

  static const String _cacheKey = 'banners_cache';
  static const Duration _cacheDuration = Duration(hours: 1);

  Future<List<BannerItem>> getBanners({bool forceRefresh = false}) async {
    if (!forceRefresh) {
      final cachedBanners = await _getCachedBanners();
      if (cachedBanners != null) {
        return cachedBanners;
      }
    }

    final freshBanners = await _firestoreService.listBanners();
    await _cacheBanners(freshBanners);

    return freshBanners;
  }

  Future<List<BannerItem>?> _getCachedBanners() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedData = prefs.getString(_cacheKey);

      if (cachedData != null) {
        final cache = json.decode(cachedData);
        final timestamp = DateTime.parse(cache['timestamp']);

        if (DateTime.now().difference(timestamp) < _cacheDuration) {
          final bannersData = cache['banners'] as List;
          return bannersData.map((b) => BannerItem.fromMap(b['id'], b['data'])).toList();
        } else {
          await prefs.remove(_cacheKey);
        }
      }
    } catch (e) {
      print('Error reading cache: $e');
      await _clearCache();
    }
    return null;
  }

  Future<void> _cacheBanners(List<BannerItem> banners) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cacheData = {
        'timestamp': DateTime.now().toIso8601String(),
        'banners': banners.map((banner) => {
          'id': banner.id,
          'data': banner.toMap(),
        }).toList(),
      };
      await prefs.setString(_cacheKey, json.encode(cacheData));
    } catch (e) {
      print('Error caching banners: $e');
    }
  }

  Future<void> _clearCache() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_cacheKey);
  }

  Future<BannerItem> addBanner(BannerItem banner) async {
    final result = await _firestoreService.createBanner(banner);
    await _clearCache();
    return result;
  }

  Future<void> updateBanner(BannerItem banner) async {
    await _firestoreService.updateBanner(banner);
    await _clearCache();
  }

  Future<void> deleteBanner(String id) async {
    await _firestoreService.deleteBanner(id);
    await _clearCache();
  }
}