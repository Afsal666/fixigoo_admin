import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/admin_models.dart';
import '../repositories/users_repository.dart';

class UsersController extends StateNotifier<AsyncValue<List<AppUser>>> {
  UsersController(this._repository) : super(const AsyncValue.loading()) {
    loadUsers();
  }

  final UsersRepository _repository;

  Future<void> loadUsers() async {
    state = const AsyncValue.loading();
    try {
      final users = await _repository.getUsers();
      state = AsyncValue.data(users);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> addUser(AppUser user) async {
    try {
      final newUser = await _repository.addUser(user);
      state.whenData((users) {
        state = AsyncValue.data([...users, newUser]);
      });
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> updateUser(AppUser user) async {
    try {
      await _repository.updateUser(user);
      state.whenData((users) {
        final updatedUsers = users.map((u) => u.id == user.id ? user : u).toList();
        state = AsyncValue.data(updatedUsers);
      });
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> deleteUser(String id) async {
    try {
      await _repository.deleteUser(id);
      state.whenData((users) {
        final filteredUsers = users.where((u) => u.id != id).toList();
        state = AsyncValue.data(filteredUsers);
      });
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<AppUser?> getUserById(String id) async {
    try {
      return await _repository.getUserById(id);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
      return null;
    }
  }
}
