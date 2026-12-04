import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'firestore_service.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final FirestoreService _firestoreService;

  StorageService(this._firestoreService);

  Future<String> uploadProfileImage({
    required String userId,
    required File imageFile,
  }) async {
    final ref = _storage.ref().child('profile_images/$userId/avatar.jpg');
    final uploadTask = await ref.putFile(
      imageFile,
      SettableMetadata(contentType: 'image/jpeg'),
    );
    final downloadUrl = await uploadTask.ref.getDownloadURL();
    await _firestoreService.updateUserProfileImage(userId, downloadUrl);
    return downloadUrl;
  }
}
