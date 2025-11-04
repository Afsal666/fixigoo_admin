// repositories/providers_repository.dart
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/firestore_service.dart';
import '../models/admin_models.dart';

class ProvidersRepository {
  ProvidersRepository(this._firestoreService);
  final FirestoreService _firestoreService;

  static const String _cacheKey = 'providers_cache';
  static const Duration _cacheDuration = Duration(hours: 1);

  Future<List<ServiceProvider>> getProviders({String? status, bool forceRefresh = false}) async {
    if (!forceRefresh) {
      final cached = await _getCachedProviders(status);
      if (cached != null) return cached;
    }

    final freshData = await _firestoreService.listPartner(status: status);
    await _cacheProviders(freshData, status);
    return freshData;
  }

  Future<List<ServiceProvider>?> _getCachedProviders(String? status) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cacheKey = status != null ? '${_cacheKey}_$status' : _cacheKey;
      final cachedData = prefs.getString(cacheKey);

      if (cachedData != null) {
        final cache = json.decode(cachedData);
        final timestamp = DateTime.parse(cache['timestamp']);

        if (DateTime.now().difference(timestamp) < _cacheDuration) {
          final data = cache['providers'] as List;
          return data.map((p) => ServiceProvider.fromMap(p['id'], p['data'])).toList();
        } else {
          await prefs.remove(cacheKey);
        }
      }
    } catch (e) {
      await _clearCache(status);
    }
    return null;
  }

  Future<void> _cacheProviders(List<ServiceProvider> providers, String? status) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cacheKey = status != null ? '${_cacheKey}_$status' : _cacheKey;
      final cacheData = {
        'timestamp': DateTime.now().toIso8601String(),
        'providers': providers.map((p) => {
          'id': p.id,
          'data': _convertProviderToSerializable(p.toMap()),
        }).toList(),
      };
      await prefs.setString(cacheKey, json.encode(cacheData));
    } catch (e) {
      print('Error caching providers: $e');
    }
  }

  Map<String, dynamic> _convertProviderToSerializable(Map<String, dynamic> providerMap) {
    final serializableMap = Map<String, dynamic>.from(providerMap);

    // Convert Timestamp to milliseconds since epoch
    if (serializableMap['createdAt'] != null) {
      if (serializableMap['createdAt'] is DateTime) {
        serializableMap['createdAt'] = (serializableMap['createdAt'] as DateTime).millisecondsSinceEpoch;
      }
    }

    return serializableMap;
  }

  Future<void> _clearCache([String? status]) async {
    final prefs = await SharedPreferences.getInstance();
    if (status != null) {
      await prefs.remove('${_cacheKey}_$status');
    } else {
      final keys = prefs.getKeys().where((key) => key.startsWith(_cacheKey)).toList();
      for (final key in keys) {
        await prefs.remove(key);
      }
    }
  }

  Future<ServiceProvider?> getProviderById(String id) async {
    return await _firestoreService.getPartner(id);
  }

  Future<ServiceProvider> addProvider(ServiceProvider provider) async {
    final result = await _firestoreService.createPartner(provider);
    await _clearCache();
    return result;
  }

  Future<void> updateProvider(ServiceProvider provider) async {
    await _firestoreService.updatePartner(provider);
    await _clearCache();
  }

  Future<void> deleteProvider(String id) async {
    await _firestoreService.deletePartner(id);
    await _clearCache();
  }
}