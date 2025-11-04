import 'dart:typed_data';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';

class StorageService {
  StorageService(this._storage);
  final FirebaseStorage _storage;

  Future<String> uploadBytes({
    required String path,
    required Uint8List data,
    String contentType = 'image/jpeg',
  }) async {
    final ref = FirebaseStorage.instance.ref().child(path);

    final metadata = SettableMetadata(contentType: contentType,);
    TaskSnapshot task = await ref.putData(data, metadata);
    if (kDebugMode) {
      print(task.ref.fullPath);
      print(await task.ref.getDownloadURL());
      print(task.metadata);
      // print(task.ref.);
    }
    return await ref.getDownloadURL();
  }
}

