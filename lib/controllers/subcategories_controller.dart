import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/admin_models.dart';
import '../repositories/subcategories_repository.dart';

class SubcategoriesController extends StateNotifier<AsyncValue<List<Subcategory>>> {
  SubcategoriesController(this._repository) : super(const AsyncValue.loading()) {
    loadSubcategories();
  }

  final SubcategoriesRepository _repository;

  Future<void> loadSubcategories({String? categoryId}) async {
    state = const AsyncValue.loading();
    try {
      final subcategories = await _repository.getSubcategories(categoryId: categoryId);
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
    }
  }

  Future<void> updateSubcategory(Subcategory subcategory) async {
    try {
      await _repository.updateSubcategory(subcategory);
      state.whenData((subcategories) {
        final updatedSubcategories = subcategories.map((s) => s.id == subcategory.id ? subcategory : s).toList();
        state = AsyncValue.data(updatedSubcategories);
      });
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> deleteSubcategory(String id) async {
    try {
      await _repository.deleteSubcategory(id);
      state.whenData((subcategories) {
        final filteredSubcategories = subcategories.where((s) => s.id != id).toList();
        state = AsyncValue.data(filteredSubcategories);
      });
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<Subcategory?> getSubcategoryById(String id) async {
    try {
      return await _repository.getSubcategoryById(id);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
      return null;
    }
  }
}
