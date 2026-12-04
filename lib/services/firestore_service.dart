import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/article_model.dart';
import '../models/bookmark_model.dart';
import '../models/category_model.dart';
import '../models/user_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _usersRef =>
      _db.collection('users');
  CollectionReference<Map<String, dynamic>> get _bookmarksRef =>
      _db.collection('bookmarks');
  CollectionReference<Map<String, dynamic>> get _categoriesRef =>
      _db.collection('categories');

  Future<void> createUserProfile({
    required String userId,
    required String name,
    required String email,
  }) async {
    await _usersRef.doc(userId).set({
      'userId': userId,
      'name': name,
      'email': email,
      'profileImage': '',
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Stream<UserModel?> watchUserProfile(String userId) {
    return _usersRef.doc(userId).snapshots().map((snap) {
      if (!snap.exists || snap.data() == null) return null;
      return UserModel.fromMap(snap.data()!);
    });
  }

  Future<void> updateUserProfileImage(String userId, String imageUrl) async {
    await _usersRef.doc(userId).update({'profileImage': imageUrl});
  }

  Future<void> updateUserName(String userId, String name) async {
    await _usersRef.doc(userId).update({'name': name.trim()});
  }

  String _bookmarkDocId(String userId, String articleUrl) {
    final encoded = base64Url.encode(utf8.encode(articleUrl)).replaceAll('=', '');
    final suffix = encoded.length > 48 ? encoded.substring(0, 48) : encoded;
    return '${userId}_$suffix';
  }

  Stream<List<BookmarkModel>> watchUserBookmarks(String userId) {
    return _bookmarksRef
        .where('userId', isEqualTo: userId)
        .orderBy('savedAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => BookmarkModel.fromFirestore(doc))
              .toList(),
        );
  }

  Future<bool> toggleBookmark({
    required String userId,
    required ArticleModel article,
  }) async {
    final docId = _bookmarkDocId(userId, article.url);
    final docRef = _bookmarksRef.doc(docId);
    final existing = await docRef.get();

    if (existing.exists) {
      await docRef.delete();
      return false;
    } else {
      await docRef.set({
        'userId': userId,
        'articleTitle': article.title,
        'articleImage': article.imageUrl,
        'articleUrl': article.url,
        'articleSource': article.sourceName,
        'articleDescription': article.description,
        'savedAt': FieldValue.serverTimestamp(),
      });
      return true;
    }
  }

  Future<void> removeBookmark(String bookmarkDocId) async {
    await _bookmarksRef.doc(bookmarkDocId).delete();
  }

  Stream<List<CategoryModel>> watchCategories() {
    return _categoriesRef.snapshots().map(
          (snapshot) => snapshot.docs
              .map((doc) => CategoryModel.fromMap(doc.data()))
              .toList(),
        );
  }
}
