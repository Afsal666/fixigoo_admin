import '../services/firestore_service.dart';
import '../models/admin_models.dart';

class SubcategoriesRepository {
  SubcategoriesRepository(this._firestoreService);
  final FirestoreService _firestoreService;

  Future<List<Subcategory>> getSubcategories({String? categoryId}) async {
    return await _firestoreService.listSubcategories(categoryId: categoryId);
  }

  Future<Subcategory?> getSubcategoryById(String id) async {
    return await _firestoreService.getSubcategory(id);
  }

  Future<Subcategory> addSubcategory(Subcategory subcategory) async {
    return await _firestoreService.createSubcategory(subcategory);
  }

  Future<void> updateSubcategory(Subcategory subcategory) async {
    await _firestoreService.updateSubcategory(subcategory);
  }

  Future<void> deleteSubcategory(String id) async {
    await _firestoreService.deleteSubcategory(id);
  }
}
