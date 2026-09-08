import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants.dart';
import '../models/post.dart';

class PostService {
  Future<List<Post>> getPosts({int limit = 30, int skip = 0}) async {
    final uri = Uri.parse('$baseUrl/posts?limit=$limit&skip=$skip');
    final response = await http.get(uri, headers: {'Content-Type': 'application/json'});
    if (response.statusCode != 200) {
      throw Exception('Failed to load posts: ${response.statusCode}');
    }
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return (data['posts'] as List? ?? [])
        .map((p) => Post.fromJson(Map<String, dynamic>.from(p)))
        .toList();
  }

  Future<List<Post>> getPostsByUser(int userId) async {
   
    if (userId < 0) return [];

    final response = await http.get(Uri.parse('$baseUrl/posts/user/$userId'));
    if (response.statusCode != 200) {
      throw Exception('Failed to load user posts (${response.statusCode}).');
    }
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return (data['posts'] as List? ?? [])
        .map((p) => Post.fromJson(Map<String, dynamic>.from(p)))
        .toList();
  }

  Future<Post> addLike(int postId, int currentLikes) async {
   
    final response = await http.patch(
      Uri.parse('$baseUrl/posts/$postId'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'reactions': {'likes': currentLikes + 1}}),
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Failed to like post.');
    }
    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return Post.fromJson({...json, 'reactions': {'likes': currentLikes + 1, 'dislikes': 0}});
  }
}
