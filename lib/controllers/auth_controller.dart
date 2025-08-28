import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../repositories/auth_repository.dart';

class AuthController extends StateNotifier<AsyncValue<User?>> {
  AuthController(this._repository) : super(const AsyncValue.loading()) {
    _initializeAuth();
  }

  final AuthRepository _repository;

  void _initializeAuth() {
    // Listen to auth state changes
    _repository.currentUser.listen((user) {
      state = AsyncValue.data(user);
    });
  }

  Future<void> signInWithEmailPassword({
    required String email,
    required String password,
  }) async {
    state = const AsyncValue.loading();
    try {
      await _repository.signInWithEmailPassword(
        email: email,
        password: password,
      );
      // State will be updated automatically via the stream listener
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> signOut() async {
    try {
      await _repository.signOut();
      // State will be updated automatically via the stream listener
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  // Get current user synchronously
  User? get currentUser => _repository.currentUserSync;

  // Check if user is signed in
  bool get isSignedIn => _repository.isSignedIn;
}
