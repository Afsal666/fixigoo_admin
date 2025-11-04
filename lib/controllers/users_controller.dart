// controllers/users_controller.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/admin_models.dart';
import '../repositories/users_repository.dart';

class UsersController extends StateNotifier<AsyncValue<List<AppUser>>> {
  UsersController(this._repository) : super(const AsyncValue.loading()) {
    loadUsers();
  }

  final UsersRepository _repository;
  String? _currentSearch;

  Future<void> loadUsers({bool forceRefresh = false}) async {
    state = const AsyncValue.loading();
    try {
      final users = await _repository.getUsers(forceRefresh: forceRefresh);
      state = AsyncValue.data(users);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> searchUsers(String query) async {
    if (query.isEmpty) {
      await loadUsers();
      return;
    }

    state = const AsyncValue.loading();
    try {
      final users = await _repository.searchUsers(query);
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
      rethrow;
    }
  }

  Future<void> updateUser(AppUser user) async {
    try {
      await _repository.updateUser(user);
      state.whenData((users) {
        final updated = users.map((u) => u.id == user.id ? user : u).toList();
        state = AsyncValue.data(updated);
      });
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
      rethrow;
    }
  }

  Future<void> deleteUser(String id) async {
    try {
      await _repository.deleteUser(id);
      state.whenData((users) {
        final filtered = users.where((u) => u.id != id).toList();
        state = AsyncValue.data(filtered);
      });
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
      rethrow;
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