class CommentUser {
  final int id;
  final String username;
  final String fullName;

  const CommentUser({required this.id, required this.username, required this.fullName});

  factory CommentUser.fromJson(Map<String, dynamic> json) => CommentUser(
        id: (json['id'] as num?)?.toInt() ?? 0,
        username: json['username']?.toString() ?? '',
        fullName: json['fullName']?.toString() ?? '',
      );
}

class Comment {
  final int id;
  final String body;
  final int postId;
  final int likes;
  final CommentUser user;

  const Comment({
    required this.id,
    required this.body,
    required this.postId,
    required this.likes,
    required this.user,
  });

  factory Comment.fromJson(Map<String, dynamic> json) => Comment(
        id: (json['id'] as num?)?.toInt() ?? 0,
        body: json['body']?.toString() ?? '',
        postId: (json['postId'] as num?)?.toInt() ?? 0,
        likes: (json['likes'] as num?)?.toInt() ?? 0,
        user: CommentUser.fromJson(
          json['user'] is Map ? Map<String, dynamic>.from(json['user']) : const {},
        ),
      );
}
