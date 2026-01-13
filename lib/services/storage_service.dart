import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:path/path.dart' as p;

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<String?> uploadScannerImage(File file, String userId) async {
    try {
      final extension = p.extension(file.path);
      final fileName = '${DateTime.now().millisecondsSinceEpoch}$extension';
      final ref = _storage.ref().child('users/$userId/scans/$fileName');
      
      final uploadTask = await ref.putFile(file);
      return await uploadTask.ref.getDownloadURL();
    } catch (e) {
      print('Upload error: $e');
      return null;
    }
  }
}
