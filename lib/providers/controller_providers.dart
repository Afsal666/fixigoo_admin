import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/super_category_controller.dart';
import '../models/admin_models.dart';
import '../controllers/categories_controller.dart';
import '../controllers/subcategories_controller.dart';
import '../controllers/providers_controller.dart';
import '../controllers/banners_controller.dart';
import '../controllers/bookings_controller.dart';
import '../controllers/users_controller.dart';
import 'repository_providers.dart';

// Controller providers

final superCategoriesControllerProvider =
StateNotifierProvider<SupercategoriesController, AsyncValue<List<SuperCategory>>>((ref) {
  return SupercategoriesController(ref.read(superCategoriesRepositoryProvider));
});

final categoriesControllerProvider = StateNotifierProvider<CategoriesController, AsyncValue<List<Category>>>((ref) {
  return CategoriesController(ref.read(categoriesRepositoryProvider));
});

final subcategoriesControllerProvider = StateNotifierProvider<SubcategoriesController, AsyncValue<List<Subcategory>>>((ref) {
  return SubcategoriesController(ref.read(subcategoriesRepositoryProvider));
});

final providersControllerProvider = StateNotifierProvider<ProvidersController, AsyncValue<List<ServiceProvider>>>((ref) {
  return ProvidersController(ref.read(providersRepositoryProvider));
});


final pendingProvidersControllerProvider = StateNotifierProvider<ProvidersController, AsyncValue<List<ServiceProvider>>>((ref) {
  final controller = ProvidersController(ref.read(providersRepositoryProvider));
  // Set filter to pending status immediately
  WidgetsBinding.instance.addPostFrameCallback((_) {
    controller.setFilter('pending'); // or 'false' depending on your data
  });
  return controller;
});


final bannersControllerProvider = StateNotifierProvider<BannersController, AsyncValue<List<BannerItem>>>((ref) {
  return BannersController(ref.read(bannersRepositoryProvider));
});

final bookingsControllerProvider = StateNotifierProvider<BookingsController, AsyncValue<List<Booking>>>((ref) {
  return BookingsController(ref.read(bookingsRepositoryProvider));
});

final usersControllerProvider = StateNotifierProvider<UsersController, AsyncValue<List<AppUser>>>((ref) {
  return UsersController(ref.read(usersRepositoryProvider));
});
