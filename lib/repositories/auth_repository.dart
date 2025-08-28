import 'package:firebase_auth/firebase_auth.dart';

class AuthRepository {
  AuthRepository(this._auth);
  final FirebaseAuth _auth;

  // Get current user stream
  Stream<User?> get currentUser => _auth.authStateChanges();

  // Get current user synchronously
  User? get currentUserSync => _auth.currentUser;

  // Sign in with email and password
  Future<UserCredential> signInWithEmailPassword({
    required String email,
    required String password,
  }) async {
    return await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  // Sign out
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // Check if user is currently signed in
  bool get isSignedIn => _auth.currentUser != null;
}
