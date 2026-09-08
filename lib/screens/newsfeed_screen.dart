import 'package:flutter/material.dart';
import '../models/post.dart';
import '../models/user.dart';
import '../services/post_service.dart';
import '../widgets/post_card.dart';

class NewsfeedScreen extends StatefulWidget {
  final User user;
  const NewsfeedScreen({super.key, required this.user});
  @override
  State<NewsfeedScreen> createState() => _NewsfeedScreenState();
}

class _NewsfeedScreenState extends State<NewsfeedScreen> {
  final _service = PostService();
  late Future<List<Post>> _future;

  @override
  void initState() {
    super.initState();
    _future = _service.getPosts(limit: 30);
  }

  void _refresh() => setState(() => _future = _service.getPosts(limit: 30));

  @override
  Widget build(BuildContext context) => RefreshIndicator(
        onRefresh: () async => _refresh(),
        child: FutureBuilder<List<Post>>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
            if (snapshot.hasError) return Center(child: Padding(padding: const EdgeInsets.all(24), child: Text('Could not load posts.\n${snapshot.error}')));
            final posts = snapshot.data ?? [];
            return ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(12),
              itemCount: posts.length,
              itemBuilder: (_, i) => PostCard(post: posts[i], currentUser: widget.user),
            );
          },
        ),
      );
}
