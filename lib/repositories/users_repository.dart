import '../services/firestore_service.dart';
import '../models/admin_models.dart';

class UsersRepository {
  UsersRepository(this._firestoreService);
  final FirestoreService _firestoreService;

  Future<List<AppUser>> getUsers() async {
    return await _firestoreService.listUsers();
  }

  Future<AppUser?> getUserById(String id) async {
    return await _firestoreService.getUser(id);
  }

  Future<AppUser> addUser(AppUser user) async {
    return await _firestoreService.createUser(user);
  }

  Future<void> updateUser(AppUser user) async {
    await _firestoreService.updateUser(user);
  }

  Future<void> deleteUser(String id) async {
    await _firestoreService.deleteUser(id);
  }
}
