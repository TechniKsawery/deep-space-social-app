import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:nav_bars/models/post_model.dart';

class FirestoreService {
  final CollectionReference _postsCollection =
      FirebaseFirestore.instance.collection('posts');
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // Pobieranie postów w czasie rzeczywistym
  Stream<List<PostModel>> getPosts() {
    return _postsCollection
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => PostModel.fromFirestore(doc)).toList();
    });
  }

  // Przesyłanie obrazka do Storage
  Future<String?> uploadImage(File file) async {
    try {
      final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
      final ref = _storage.ref().child('posts/$fileName');
      final uploadTask = await ref.putFile(file);
      return await uploadTask.ref.getDownloadURL();
    } catch (e) {
      return null;
    }
  }

  // Dodawanie nowego posta
  Future<void> addPost({
    required String title,
    required String subtitle,
    required int iconCode,
    required String fontFamily,
    required int colorValue,
    required String authorId,
    required String authorEmail,
    String? imageUrl,
  }) {
    return _postsCollection.add({
      'title': title,
      'subtitle': subtitle,
      'iconCode': iconCode,
      'fontFamily': fontFamily,
      'colorValue': colorValue,
      'authorId': authorId,
      'authorEmail': authorEmail,
      'imageUrl': imageUrl,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // Usuwanie posta (również obrazka jeśli istnieje)
  Future<void> deletePost(String id, String? imageUrl) async {
    if (imageUrl != null) {
      try {
        await _storage.refFromURL(imageUrl).delete();
      } catch (e) {
        // Obrazek mógł zostać już usunięty lub link jest niepoprawny
      }
    }
    return _postsCollection.doc(id).delete();
  }
}

