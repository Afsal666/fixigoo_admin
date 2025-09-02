import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/admin_models.dart';
import '../repositories/super_category_repository.dart';

class SupercategoriesController extends StateNotifier<AsyncValue<List<SuperCategory>>> {
  SupercategoriesController(this._repository) : super(const AsyncValue.loading()) {
    loadSuperCategories();
  }

  final SuperCategoriesRepository _repository;

  Future<void> loadSuperCategories() async {
    state = const AsyncValue.loading();
    try {
      final superCategories = await _repository.getSuperCategories();
      state = AsyncValue.data(superCategories);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> addSuperCategory(SuperCategory superCategory) async {
    try {
      final newSuperCategory = await _repository.addSuperCategory(superCategory);
      state.whenData((list) {
        state = AsyncValue.data([...list, newSuperCategory]);
      });
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> updateSuperCategory(SuperCategory superCategory) async {
    try {
      await _repository.updateSuperCategory(superCategory);
      state.whenData((list) {
        final updated = list.map((c) => c.id == superCategory.id ? superCategory : c).toList();
        state = AsyncValue.data(updated);
      });
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> deleteSuperCategory(String id) async {
    try {
      await _repository.deleteSuperCategory(id);
      state.whenData((list) {
        final filtered = list.where((c) => c.id != id).toList();
        state = AsyncValue.data(filtered);
      });
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<SuperCategory?> getSuperCategoryById(String id) async {
    try {
      return await _repository.getSuperCategoryById(id);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
      return null;
    }
  }
}
