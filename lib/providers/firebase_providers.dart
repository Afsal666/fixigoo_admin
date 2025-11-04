import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';

final firebaseInitializationProvider = FutureProvider<FirebaseApp>((ref) async {
  try {
    final app = await Firebase.initializeApp();
    return app;
  } catch (e) {
    throw Exception('Failed to initialize Firebase: $e');
  }
});


