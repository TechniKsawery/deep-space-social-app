import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:nav_bars/models/post_model.dart';

class SupabaseService {
  final _supabase = Supabase.instance.client;

  // --- AUTH ---
  Future<AuthResponse> signIn(String email, String password) {
    return _supabase.auth.signInWithPassword(email: email, password: password);
  }

  Future<AuthResponse> signUp(String email, String password) {
    return _supabase.auth.signUp(email: email, password: password);
  }

  Future<void> signOut() {
    return _supabase.auth.signOut();
  }

  User? get currentUser => _supabase.auth.currentUser;

  // --- DATABASE (POSTS) ---
  Stream<List<PostModel>> getPosts() {
    return _supabase
        .from('posts')
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: false)
        .map((data) => data.map((json) => PostModel.fromJson(json)).toList());
  }

  Future<void> addPost({
    required String title,
    required String subtitle,
    required int iconCode,
    required String fontFamily,
    required int colorValue,
    required String authorId,
    required String authorEmail,
    String? imageUrl,
  }) async {
    await _supabase.from('posts').insert({
      'title': title,
      'subtitle': subtitle,
      'icon_code': iconCode,
      'font_family': fontFamily,
      'color_value': colorValue,
      'author_id': authorId,
      'author_email': authorEmail,
      'image_url': imageUrl,
    });
  }

  Future<void> deletePost(String id, String? imageUrl) async {
    if (imageUrl != null) {
      try {
        final uri = Uri.parse(imageUrl);
        final path = uri.pathSegments.last;
        await _supabase.storage.from('posts').remove([path]);
      } catch (e) {
        // Ignorujemy błędy przy usuwaniu zdjęcia
      }
    }
    await _supabase.from('posts').delete().eq('id', id);
  }

  // --- STORAGE ---
  Future<String?> uploadImage(File file, {String bucket = 'posts'}) async {
    try {
      final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
      await _supabase.storage.from(bucket).upload(
            fileName,
            file,
            fileOptions: const FileOptions(cacheControl: '3600', upsert: false),
          );
      return _supabase.storage.from(bucket).getPublicUrl(fileName);
    } catch (e) {
      return null;
    }
  }

  Future<void> updateProfile({String? avatarUrl, String? displayName}) async {
    final data = <String, dynamic>{};
    if (avatarUrl != null) data['avatar_url'] = avatarUrl;
    if (displayName != null) data['display_name'] = displayName;
    
    await _supabase.auth.updateUser(
      UserAttributes(data: data),
    );
  }

  // --- LIKES ---
  Future<void> toggleLike(String postId) async {
    final userId = currentUser?.id;
    if (userId == null) return;

    try {
      final response = await _supabase
          .from('likes')
          .select()
          .eq('post_id', postId)
          .eq('user_id', userId)
          .maybeSingle();

      if (response == null) {
        await _supabase.from('likes').insert({
          'post_id': postId,
          'user_id': userId,
        });
      } else {
        await _supabase
            .from('likes')
            .delete()
            .eq('post_id', postId)
            .eq('user_id', userId);
      }
    } catch (e) {
      debugPrint('Error toggling like: $e');
    }
  }

  Stream<int> getLikesCount(String postId) {
    return _supabase
        .from('likes')
        .stream(primaryKey: ['id'])
        .eq('post_id', postId)
        .map((data) => data.length);
  }

  Stream<bool> isPostLiked(String postId) {
    final userId = currentUser?.id;
    if (userId == null) return Stream.value(false);
    return _supabase
        .from('likes')
        .stream(primaryKey: ['id'])
        .eq('post_id', postId)
        .map((data) => data.any((like) => like['user_id'] == userId));
  }
}
