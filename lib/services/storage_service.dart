import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:uuid/uuid.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<String> uploadFile({
    required String uid,
    required File file,
    required String type, // 'images' ou 'pdfs'
  }) async {
    final ext      = file.path.split('.').last;
    final fileName = '${const Uuid().v4()}.$ext';
    final ref      = _storage.ref().child('users/$uid/$type/$fileName');

    final task = await ref.putFile(file);
    return await task.ref.getDownloadURL();
  }
}