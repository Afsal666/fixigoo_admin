// controllers/subcategories_controller.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/admin_models.dart';
import '../repositories/subcategories_repository.dart';

class SubcategoriesController extends StateNotifier<AsyncValue<List<Subcategory>>> {
  SubcategoriesController(this._repository) : super(const AsyncValue.loading()) {
    loadSubcategories();
  }

  final SubcategoriesRepository _repository;

  Future<void> loadSubcategories({String? categoryId, bool forceRefresh = false}) async {
    state = const AsyncValue.loading();
    try {
      final subcategories = await _repository.getSubcategories(
          categoryId: categoryId,
          forceRefresh: forceRefresh
      );
      state = AsyncValue.data(subcategories);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> addSubcategory(Subcategory subcategory) async {
    try {
      final newSubcategory = await _repository.addSubcategory(subcategory);
      state.whenData((subcategories) {
        state = AsyncValue.data([...subcategories, newSubcategory]);
      });
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
      rethrow;
    }
  }

  Future<void> updateSubcategory(Subcategory subcategory) async {
    try {
      await _repository.updateSubcategory(subcategory);
      state.whenData((subcategories) {
        final updated = subcategories.map((s) => s.id == subcategory.id ? subcategory : s).toList();
        state = AsyncValue.data(updated);
      });
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
      rethrow;
    }
  }

  Future<void> deleteSubcategory(String id) async {
    try {
      await _repository.deleteSubcategory(id);
      state.whenData((subcategories) {
        final filtered = subcategories.where((s) => s.id != id).toList();
        state = AsyncValue.data(filtered);
      });
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
      rethrow;
    }
  }
}