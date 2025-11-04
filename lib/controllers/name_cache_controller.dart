  // import 'dart:convert';
  // import 'package:flutter_riverpod/flutter_riverpod.dart';
  // import 'package:cloud_firestore/cloud_firestore.dart';
  // import 'package:shared_preferences/shared_preferences.dart';
  //
  // class NameCacheController extends StateNotifier<Map<String, String>> {
  //   NameCacheController() : super({}) {
  //     _loadCache();
  //   }
  //
  //   static const _cacheKey = "nameCache";
  //
  //   Future<void> _loadCache() async {
  //     final prefs = await SharedPreferences.getInstance();
  //     final jsonString = prefs.getString(_cacheKey);
  //     if (jsonString != null) {
  //       final decoded = Map<String, dynamic>.from(json.decode(jsonString));
  //       // Cast values to String
  //       state = decoded.map((key, value) => MapEntry(key, value.toString()));
  //     }
  //   }
  //
  //
  //   Future<void> _saveCache() async {
  //     final prefs = await SharedPreferences.getInstance();
  //     await prefs.setString(_cacheKey, json.encode(state));
  //   }
  //
  //   Future<String> getName(String collection, String id, String field) async {
  //     if (id.isEmpty) return "Unknown";
  //
  //     // 1. Check memory cache
  //     if (state.containsKey("$collection-$id")) {
  //       return state["$collection-$id"]!;
  //     }
  //
  //     // 2. Fetch from Firestore
  //     final doc = await FirebaseFirestore.instance.collection(collection).doc(id).get();
  //     final name = (doc.exists ? (doc.data()?[field] ?? "Unknown") : "Unknown");
  //
  //     // 3. Save in memory + disk
  //     final newState = {
  //       ...state,
  //       "$collection-$id": name.toString(),
  //     };
  //     state = newState;
  //     await _saveCache();
  //
  //     return name;
  //   }
  // }
  //
  // final nameCacheProvider =
  // StateNotifierProvider<NameCacheController, Map<String, String>>((ref) {
  //   return NameCacheController();
  // });
  //
  //
  // final userNameProvider = FutureProvider.family<String, String>((ref, userId) async {
  //   return ref.read(nameCacheProvider.notifier).getName("users", userId, "name");
  // });
  //
  // final providerNameProvider = FutureProvider.family<String, String>((ref, providerId) async {
  //   return ref.read(nameCacheProvider.notifier).getName("providers", providerId, "name");
  // });
  //
  // final serviceNameProvider = FutureProvider.family<String, String>((ref, serviceId) async {
  //   return ref.read(nameCacheProvider.notifier).getName("services", serviceId, "title");
  // });
  //
  // final subcategoryNameProvider = FutureProvider.family<String, String>((ref, subId) async {
  //   return ref.read(nameCacheProvider.notifier).getName("subcategories", subId, "title");
  // });
