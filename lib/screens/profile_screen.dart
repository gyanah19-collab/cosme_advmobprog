import 'package:flutter/material.dart';
import '../models/post.dart';
import '../models/user.dart';
import '../services/post_service.dart';
import '../widgets/post_card.dart';

class ProfileScreen extends StatefulWidget {
  final User user;
  const ProfileScreen({super.key, required this.user});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late Future<List<Post>> _future;

  @override
  void initState() {
    super.initState();
    _future = PostService().getPostsByUser(widget.user.id);
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<List<Post>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          if (snapshot.hasError) return Center(child: Text('Could not load profile posts.\n${snapshot.error}'));
          final posts = snapshot.data ?? [];
          return ListView(
            padding: const EdgeInsets.all(12),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(children: [
                    CircleAvatar(radius: 46, backgroundImage: widget.user.image.isNotEmpty ? NetworkImage(widget.user.image) : null, child: widget.user.image.isEmpty ? const Icon(Icons.person, size: 42) : null),
                    const SizedBox(height: 10),
                    Text(widget.user.fullName, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                    Text('@${widget.user.username}'),
                    const SizedBox(height: 6),
                    Text(widget.user.email),
                  ]),
                ),
              ),
              const SizedBox(height: 12),
              Text('My Posts', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              if (widget.user.id < 0)
                Card(
                  color: Theme.of(context).colorScheme.secondaryContainer.withValues(alpha: 0.4),
                  child: const Padding(
                    padding: EdgeInsets.all(14),
                    child: Row(children: [
                      Icon(Icons.info_outline, size: 20),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          "This is a locally-registered account, so DummyJSON has no real posts for it. "
                          "Sign in with a DummyJSON demo account (e.g. emilys / emilyspass) to see posts-by-userID in action.",
                        ),
                      ),
                    ]),
                  ),
                )
              else if (posts.isEmpty)
                const Padding(padding: EdgeInsets.all(30), child: Center(child: Text('No posts found.'))),
              ...posts.map((post) => PostCard(post: post, currentUser: widget.user, author: widget.user)),
            ],
          );
        },
      );
}
