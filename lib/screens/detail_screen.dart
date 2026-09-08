import 'package:flutter/material.dart';
import '../models/post.dart';
import '../models/user.dart';
import '../widgets/post_card.dart';

class DetailScreen extends StatelessWidget {
  final Post post;
  final User currentUser;
  const DetailScreen({super.key, required this.post, required this.currentUser});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Post')),
        body: ListView(padding: const EdgeInsets.all(12), children: [PostCard(post: post, currentUser: currentUser)]),
      );
}
