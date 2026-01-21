import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:io';
import 'package:path/path.dart' as p;

class SupabaseService {
  final supabase = Supabase.instance.client;

  Future<AuthResponse> signUp(
    String email,
    String password,
    String fullName,
  ) async {
    final response = await supabase.auth.signUp(
      email: email,
      password: password,
      data: {'full_name': fullName},
    );
    return response;
  }

  Future<AuthResponse> signIn(String email, String password) async {
    return await supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  Future<void> signOut() async {
    await supabase.auth.signOut();
  }

  User? get currentUser => supabase.auth.currentUser;

  Future<String?> uploadImage(File file, String folder) async {
    try {
      final user = currentUser;
      if (user == null) return null;

      final fileName =
          '${DateTime.now().millisecondsSinceEpoch}${p.extension(file.path)}';
      final path = '${user.id}/$folder/$fileName';

      await supabase.storage.from('post-images').upload(path, file);

      return supabase.storage.from('post-images').getPublicUrl(path);
    } catch (e) {
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> getPosts() async {
    final data = await supabase
        .from('posts')
        .select(
          '*, users:profiles!posts_seller_id_fkey(full_name, profile_image_url)',
        )
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(data);
  }

  Future<void> createPost({
    required String title,
    required String description,
    required double price,
    required String category,
    String? imageUrl,
  }) async {
    final user = currentUser;
    if (user == null) return;

    await _ensureUserProfileExists(user);

    await supabase.from('posts').insert({
      'seller_id': user.id,
      'title': title,
      'description': description,
      'price': price,
      'category': category,
      'image_url': imageUrl,
    });
  }

  Future<void> _ensureUserProfileExists(User user) async {
    final existingUser = await supabase
        .from('profiles')
        .select()
        .eq('id', user.id)
        .maybeSingle();

    if (existingUser == null) {
      await supabase.from('profiles').insert({
        'id': user.id,
        'full_name': user.userMetadata?['full_name'] ?? 'Student User',
        'email': user.email,
      });
    }
  }

  Future<void> deletePost(String postId) async {
    await supabase.from('posts').delete().eq('id', postId);
  }

  Future<void> updatePost({
    required String postId,
    required String title,
    required String description,
    required double price,
    required String category,
    String? imageUrl,
  }) async {
    await supabase
        .from('posts')
        .update({
          'title': title,
          'description': description,
          'price': price,
          'category': category,
          'image_url': imageUrl,
        })
        .eq('id', postId);
  }

  Future<void> updateProfileImage(String imageUrl) async {
    final user = currentUser;
    if (user == null) return;
    await supabase
        .from('profiles')
        .update({'profile_image_url': imageUrl})
        .eq('id', user.id);
  }

  Future<List<Map<String, dynamic>>> getMyPosts() async {
    final userId = currentUser?.id;
    if (userId == null) return [];

    final data = await supabase
        .from('posts')
        .select('*')
        .eq('seller_id', userId)
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(data);
  }

  Future<void> toggleFavorite(String postId, bool isFavorite) async {
    final user = currentUser;
    if (user == null) return;

    await _ensureUserProfileExists(user);

    if (isFavorite) {
      await supabase.from('favorites').insert({
        'user_id': user.id,
        'post_id': postId,
      });
    } else {
      await supabase
          .from('favorites')
          .delete()
          .eq('user_id', user.id)
          .eq('post_id', postId);
    }
  }

  Future<bool> isFavorite(String postId) async {
    final userId = currentUser?.id;
    if (userId == null) return false;

    final data = await supabase
        .from('favorites')
        .select()
        .eq('user_id', userId)
        .eq('post_id', postId)
        .maybeSingle();
    return data != null;
  }
}
