import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';

final firebaseInitializationProvider = FutureProvider<FirebaseApp>((ref) async {
  try {
    // If firebase_options.dart is added later, you can pass DefaultFirebaseOptions.currentPlatform
    final app = await Firebase.initializeApp();
    return app;
  } catch (e) {
    // Surface the error so the UI can show a friendly message
    throw Exception('Failed to initialize Firebase: $e');
  }
});


