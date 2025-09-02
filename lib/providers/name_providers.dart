import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../controllers/name_cache_controller.dart';

// Generic fetch function
Future<String> _fetchName(String collection, String id, String field) async {
  if (id.isEmpty) return "Unknown";
  final doc = await FirebaseFirestore.instance.collection(collection).doc(id).get();
  if (!doc.exists) return "Unknown";
  return doc.data()?[field] ?? "Unknown";
}

// Providers

final userNameProvider = FutureProvider.family<String, String>((ref, userId) async {
  return ref.read(nameCacheProvider.notifier).getName("Users", userId, "name");
});

final providerNameProvider = FutureProvider.family<String, String>((ref, providerId) async {
  return ref.read(nameCacheProvider.notifier).getName("Providers", providerId, "name");
});

final serviceNameProvider = FutureProvider.family<String, String>((ref, serviceId) async {
  return ref.read(nameCacheProvider.notifier).getName("Services", serviceId, "title");
});

final subcategoryNameProvider = FutureProvider.family<String, String>((ref, subId) async {
  return ref.read(nameCacheProvider.notifier).getName("Subcategories", subId, "title");
});
