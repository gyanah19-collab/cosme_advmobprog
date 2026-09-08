import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants.dart';
import '../models/comment.dart';

class CommentService {
  Future<List<Comment>> getCommentsByPost(int postId) async {
    final response = await http.get(Uri.parse('$baseUrl/comments/post/$postId'));
    if (response.statusCode != 200) throw Exception('Failed to load comments.');
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return (data['comments'] as List? ?? [])
        .map((c) => Comment.fromJson(Map<String, dynamic>.from(c)))
        .toList();
  }

  Future<Comment> addComment({
    required String body,
    required int postId,
    required int userId,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/comments/add'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'body': body, 'postId': postId, 'userId': userId}),
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Failed to add comment (${response.statusCode}): ${response.body}');
    }
    return Comment.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }
}
