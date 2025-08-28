import 'dart:typed_data';
import 'package:firebase_storage/firebase_storage.dart';

class StorageService {
  StorageService(this._storage);
  final FirebaseStorage _storage;

  Future<String> uploadBytes({required String path, required Uint8List data, String? contentType}) async {
    final ref = _storage.ref(path);
    final metadata = contentType == null ? null : SettableMetadata(contentType: contentType);
    final task = await ref.putData(data, metadata);
    return task.ref.getDownloadURL();
  }
}


