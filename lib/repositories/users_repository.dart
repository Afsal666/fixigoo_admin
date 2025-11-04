// repositories/users_repository.dart
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/firestore_service.dart';
import '../models/admin_models.dart';

class UsersRepository {
  UsersRepository(this._firestoreService);
  final FirestoreService _firestoreService;

  static const String _cacheKey = 'users_cache';
  static const Duration _cacheDuration = Duration(hours: 1);

  Future<List<AppUser>> getUsers({bool forceRefresh = false}) async {
    if (!forceRefresh) {
      final cached = await _getCachedUsers();
      if (cached != null) return cached;
    }

    final freshData = await _firestoreService.listUsers();
    await _cacheUsers(freshData);
    return freshData;
  }

  Future<List<AppUser>?> _getCachedUsers() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedData = prefs.getString(_cacheKey);

      if (cachedData != null) {
        final cache = json.decode(cachedData);
        final timestamp = DateTime.parse(cache['timestamp']);

        if (DateTime.now().difference(timestamp) < _cacheDuration) {
          final data = cache['users'] as List;
          return data.map((u) => AppUser.fromMap(u['id'], u['data'])).toList();
        } else {
          await prefs.remove(_cacheKey);
        }
      }
    } catch (e) {
      await _clearCache();
    }
    return null;
  }

  Future<void> _cacheUsers(List<AppUser> users) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cacheData = {
        'timestamp': DateTime.now().toIso8601String(),
        'users': users.map((u) => {
          'id': u.id,
          'data': _convertUserToSerializable(u.toMap()),
        }).toList(),
      };
      await prefs.setString(_cacheKey, json.encode(cacheData));
    } catch (e) {
      print('Error caching users: $e');
    }
  }

  Map<String, dynamic> _convertUserToSerializable(Map<String, dynamic> userMap) {
    final serializableMap = Map<String, dynamic>.from(userMap);

    // Convert Timestamp to milliseconds since epoch
    if (serializableMap['createdAt'] != null) {
      if (serializableMap['createdAt'] is DateTime) {
        serializableMap['createdAt'] = (serializableMap['createdAt'] as DateTime).millisecondsSinceEpoch;
      }
    }

    return serializableMap;
  }

  Future<void> _clearCache() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_cacheKey);
  }

  Future<AppUser?> getUserById(String id) async {
    return await _firestoreService.getUser(id);
  }

  Future<AppUser> addUser(AppUser user) async {
    final result = await _firestoreService.createUser(user);
    await _clearCache();
    return result;
  }

  Future<void> updateUser(AppUser user) async {
    await _firestoreService.updateUser(user);
    await _clearCache();
  }

  Future<void> deleteUser(String id) async {
    await _firestoreService.deleteUser(id);
    await _clearCache();
  }

  Future<List<AppUser>> searchUsers(String query) async {
    final users = await getUsers();
    final lowercaseQuery = query.toLowerCase();

    return users.where((user) {
      return user.name.toLowerCase().contains(lowercaseQuery) == true ||
          user.email.toLowerCase().contains(lowercaseQuery) == true ||
          user.phone.toLowerCase().contains(lowercaseQuery) == true;
    }).toList();
  }
}