import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../repositories/auth_repository.dart';
import '../controllers/auth_controller.dart';

// Auth repository provider
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(FirebaseAuth.instance);
});

// Auth controller provider
  final authControllerProvider = StateNotifierProvider<AuthController, AsyncValue<User?>>((ref) {
    return AuthController(ref.read(authRepositoryProvider));
  });

// Convenience providers for common auth states
final currentUserProvider = Provider<User?>((ref) {
  return ref.watch(authControllerProvider).value;
});

final isSignedInProvider = Provider<bool>((ref) {
  return ref.watch(authControllerProvider).value != null;
});


