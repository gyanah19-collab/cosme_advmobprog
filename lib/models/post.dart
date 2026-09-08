class Post {
  final int id;
  final int postId;
  final int userId;
  final String title;
  final String body;
  final int likes;
  final int dislikes;
  final List<String> tags;
  final int views;

  const Post({
    required this.id,
    required this.postId,
    required this.userId,
    required this.title,
    required this.body,
    required this.likes,
    required this.dislikes,
    required this.tags,
    required this.views,
  });

  factory Post.fromJson(Map<String, dynamic> json) {
    final reactions = json['reactions'] is Map
        ? Map<String, dynamic>.from(json['reactions'] as Map)
        : <String, dynamic>{};

    return Post(
      id: (json['id'] as num?)?.toInt() ?? 0,
      postId: (json['postId'] as num?)?.toInt() ?? (json['id'] as num?)?.toInt() ?? 0,
      userId: (json['userId'] as num?)?.toInt() ?? 0,
      title: json['title']?.toString() ?? '',
      body: json['body']?.toString() ?? '',
      likes: (reactions['likes'] as num?)?.toInt() ?? (json['likes'] as num?)?.toInt() ?? 0,
      dislikes: (reactions['dislikes'] as num?)?.toInt() ?? (json['dislikes'] as num?)?.toInt() ?? 0,
      tags: (json['tags'] as List?)?.map((e) => e.toString()).toList() ?? const [],
      views: (json['views'] as num?)?.toInt() ?? 0,
    );
  }

  Post copyWith({int? likes}) => Post(
        id: id,
        postId: postId,
        userId: userId,
        title: title,
        body: body,
        likes: likes ?? this.likes,
        dislikes: dislikes,
        tags: tags,
        views: views,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'postId': postId,
        'userId': userId,
        'body': body,
        'reactions': {'likes': likes, 'dislikes': dislikes},
        'title': title,
        'tags': tags,
        'views': views,
      };
}
