import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../repositories/super_category_repository.dart';
import '../services/firestore_service.dart';
import '../repositories/categories_repository.dart';
import '../repositories/subcategories_repository.dart';
import '../repositories/providers_repository.dart';
import '../repositories/banners_repository.dart';
import '../repositories/bookings_repository.dart';
import '../repositories/users_repository.dart';

// Firestore service provider
final firestoreServiceProvider = Provider<FirestoreService>((ref) {
  return FirestoreService(FirebaseFirestore.instance);
});

// Repository providers

final supercategoriesRepositoryProvider = Provider<SuperCategoriesRepository>((ref) {
  return SuperCategoriesRepository(ref.read(firestoreServiceProvider));
});

final categoriesRepositoryProvider = Provider<CategoriesRepository>((ref) {
  return CategoriesRepository(ref.read(firestoreServiceProvider));
});

final subcategoriesRepositoryProvider = Provider<SubcategoriesRepository>((ref) {
  return SubcategoriesRepository(ref.read(firestoreServiceProvider));
});

final providersRepositoryProvider = Provider<ProvidersRepository>((ref) {
  return ProvidersRepository(ref.read(firestoreServiceProvider)); 
});

final bannersRepositoryProvider = Provider<BannersRepository>((ref) {
  return BannersRepository(ref.read(firestoreServiceProvider));
});

final bookingsRepositoryProvider = Provider<BookingsRepository>((ref) {
  return BookingsRepository(ref.read(firestoreServiceProvider));
});

final usersRepositoryProvider = Provider<UsersRepository>((ref) {
  return UsersRepository(ref.read(firestoreServiceProvider));
});
