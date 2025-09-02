import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/admin_models.dart';
import '../repositories/categories_repository.dart';

class CategoriesController extends StateNotifier<AsyncValue<List<Category>>> {
  CategoriesController(this._repository) : super(const AsyncValue.loading()) {
    loadCategories();
  }

  final CategoriesRepository _repository;

  Future<void> loadCategories({String? superCategoryId}) async {
    state = const AsyncValue.loading();
    try {
      final categories = await _repository.getCategories(superCategoryId: superCategoryId);
      state = AsyncValue.data(categories);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> addCategory(Category category) async {
    try {
      final newCategory = await _repository.addCategory(category);
      state.whenData((categories) {
        state = AsyncValue.data([...categories, newCategory]);
      });
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> updateCategory(Category category) async {
    try {
      await _repository.updateCategory(category);
      state.whenData((categories) {
        final updatedCategories = categories.map((c) => c.id == category.id ? category : c).toList();
        state = AsyncValue.data(updatedCategories);
      });
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> deleteCategory(String id) async {
    try {
      await _repository.deleteCategory(id);
      state.whenData((categories) {
        final filteredCategories = categories.where((c) => c.id != id).toList();
        state = AsyncValue.data(filteredCategories);
      });
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<Category?> getCategoryById(String id) async {
    try {
      return await _repository.getCategoryById(id);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
      return null;
    }
  }
}
