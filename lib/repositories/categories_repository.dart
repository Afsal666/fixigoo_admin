import '../models/admin_models.dart';
import '../services/firestore_service.dart';

class CategoriesRepository {
  CategoriesRepository(this._firestoreService);
  final FirestoreService _firestoreService;

    Future<List<Category>> getCategories({String? superCategoryId}) async {
      return await _firestoreService.listCategories(superCategoryId: superCategoryId);
  }

  Future<Category?> getCategoryById(String id) async {
    return await _firestoreService.getCategory(id);
  }

  Future<Category> addCategory(Category category) async {
    return await _firestoreService.createCategory(category);
  }

  Future<void> updateCategory(Category category) async {
    await _firestoreService.updateCategory(category);
  }

  Future<void> deleteCategory(String id) async {
    await _firestoreService.deleteCategory(id);
  }
}
