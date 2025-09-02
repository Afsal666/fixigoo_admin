

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:fixigoo_admin/models/admin_models.dart';
import 'package:fixigoo_admin/services/firestore_service.dart';

class SuperCategoriesRepository {
  final FirestoreService _firestoreService;
  SuperCategoriesRepository(this._firestoreService );

  Future<List<SuperCategory>> getSuperCategories()async{
    return await _firestoreService.listSuperCategory();
  }

  Future<SuperCategory?> getSuperCategoryById(String id)async{
    return await _firestoreService.getSuperCategory(id);
  }

  Future<SuperCategory> addSuperCategory(SuperCategory superCategory)async{
    return await _firestoreService.createSuperCategory(superCategory);
  }

  Future<void> updateSuperCategory(SuperCategory superCategory) async {
    await _firestoreService.updateSuperCategory(superCategory);
  }

  Future<void> deleteSuperCategory(String id) async {
    await _firestoreService.deleteSuperCategory(id);
  }

}