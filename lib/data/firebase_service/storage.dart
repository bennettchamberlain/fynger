import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

class StorageMethod {
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  var uid = Uuid().v4();

  Future<String> uploadImageToStorage(String name, dynamic file) async {
    final currentUserId = _auth.currentUser?.uid;
    if (currentUserId == null) {
      throw Exception('User not authenticated. Please log in again.');
    }
    
    Reference ref =
        _storage.ref().child(name).child(currentUserId).child(uid);

    UploadTask uploadTask;

    if (kIsWeb) {
      // On web, file is XFile
      if (file is XFile) {
        final bytes = await file.readAsBytes();
        uploadTask = ref.putData(
          bytes,
          SettableMetadata(contentType: 'image/jpeg'),
        );
      } else {
        throw ArgumentError('On web, file must be an XFile');
      }
    } else {
      // On mobile/desktop, file is File
      if (file is File) {
        uploadTask = ref.putFile(file);
      } else if (file is XFile) {
        // Convert XFile to File for non-web platforms
        uploadTask = ref.putFile(File(file.path));
      } else {
        throw ArgumentError('File must be either File or XFile');
      }
    }

    TaskSnapshot snapshot = await uploadTask;
    String downloadUrl = await snapshot.ref.getDownloadURL();
    return downloadUrl;
  }
}
