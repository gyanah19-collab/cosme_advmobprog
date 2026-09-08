import 'package:flutter/material.dart';
import '../models/comment.dart';
import '../models/post.dart';
import '../models/user.dart';
import '../services/comment_service.dart';
import '../services/post_service.dart';
import 'custom_inkwell_button.dart';

class PostCard extends StatefulWidget {
  final Post post;
  final User currentUser;

  final User? author;
  const PostCard({super.key, required this.post, required this.currentUser, this.author});

  @override
  State<PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<PostCard> {
  final _commentsService = CommentService();
  final _postService = PostService();
  final _commentController = TextEditingController();
  List<Comment> _comments = [];
  bool _commentsLoading = false;
  bool _liked = false;
  late int _likes;

  @override
  void initState() {
    super.initState();
    _likes = widget.post.likes;
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _toggleLike() async {
    if (_liked) {
      setState(() {
        _liked = false;
        _likes--;
      });
      return;
    }
    setState(() {
      _liked = true;
      _likes++;
    });
    try {
      await _postService.addLike(widget.post.id, _likes - 1);
    } catch (_) {
      if (mounted) {
        setState(() {
          _liked = false;
          _likes--;
        });
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Like could not be saved.')));
      }
    }
  }

  Future<void> _loadComments() async {
    setState(() => _commentsLoading = true);
    try {
      final comments = await _commentsService.getCommentsByPost(widget.post.id);
      if (mounted) setState(() => _comments = comments);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => _commentsLoading = false);
    }
  }

  Future<void> _addComment() async {
    final body = _commentController.text.trim();
    if (body.isEmpty) return;

    final user = widget.currentUser;
    try {
      Comment comment;
      if (user.id < 0) {

        comment = Comment(
          id: DateTime.now().microsecondsSinceEpoch,
          body: body,
          postId: widget.post.id,
          likes: 0,
          user: CommentUser(id: user.id, username: user.username, fullName: user.fullName),
        );
      } else {
        comment = await _commentsService.addComment(body: body, postId: widget.post.id, userId: user.id);
      }
      _commentController.clear();
      if (mounted) {
        setState(() => _comments = [..._comments, comment]);
        FocusScope.of(context).unfocus();
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            CircleAvatar(
              backgroundColor: scheme.primaryContainer,
              backgroundImage: (widget.author?.image.isNotEmpty ?? false) ? NetworkImage(widget.author!.image) : null,
              child: (widget.author?.image.isNotEmpty ?? false)
                  ? null
                  : Text(
                      widget.author != null
                          ? (widget.author!.firstName.isNotEmpty ? widget.author!.firstName[0].toUpperCase() : '?')
                          : 'U${widget.post.userId}',
                      style: TextStyle(color: scheme.onPrimaryContainer, fontWeight: FontWeight.bold, fontSize: 12),
                    ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.author?.fullName ?? 'User ${widget.post.userId}', style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text('${widget.post.views} views', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.outline)),
                ],
              ),
            ),
          ]),
          const SizedBox(height: 14),
          Text(widget.post.title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text(widget.post.body, style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.4)),
          if (widget.post.tags.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: widget.post.tags
                  .map((tag) => Chip(
                        label: Text('#$tag', style: const TextStyle(fontSize: 12)),
                        visualDensity: VisualDensity.compact,
                        backgroundColor: scheme.secondaryContainer.withValues(alpha: 0.5),
                        side: BorderSide.none,
                      ))
                  .toList(),
            ),
          ],
          const Divider(height: 26),
          Row(children: [
            Expanded(
              child: CustomInkWellButton(
                icon: _liked ? Icons.thumb_up : Icons.thumb_up_outlined,
                label: 'Like $_likes',
                color: _liked ? scheme.primary : null,
                onTap: _toggleLike,
              ),
            ),
            Expanded(
              child: CustomInkWellButton(
                icon: Icons.comment_outlined,
                label: _comments.isEmpty ? 'Comments' : 'Comments (${_comments.length})',
                onTap: _loadComments,
              ),
            ),
          ]),
          if (_commentsLoading) const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator())),
          if (_comments.isNotEmpty) ...[
            const Divider(height: 22),
            ..._comments.map((comment) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    CircleAvatar(
                      radius: 15,
                      backgroundColor: scheme.tertiaryContainer,
                      child: Text(
                        comment.user.fullName.isNotEmpty ? comment.user.fullName[0].toUpperCase() : '?',
                        style: TextStyle(color: scheme.onTertiaryContainer, fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(color: scheme.surfaceContainerHighest, borderRadius: BorderRadius.circular(14)),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(comment.user.fullName.isEmpty ? comment.user.username : comment.user.fullName,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                          const SizedBox(height: 2),
                          Text(comment.body, style: Theme.of(context).textTheme.bodyMedium),
                        ]),
                      ),
                    ),
                  ]),
                )),
          ],
          const SizedBox(height: 10),
          Row(children: [
            CircleAvatar(
              radius: 15,
              backgroundColor: scheme.primaryContainer,
              backgroundImage: widget.currentUser.image.isNotEmpty ? NetworkImage(widget.currentUser.image) : null,
              child: widget.currentUser.image.isEmpty
                  ? Text(
                      widget.currentUser.firstName.isNotEmpty ? widget.currentUser.firstName[0].toUpperCase() : '?',
                      style: TextStyle(color: scheme.onPrimaryContainer, fontSize: 12, fontWeight: FontWeight.bold),
                    )
                  : null,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: _commentController,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _addComment(),
                decoration: InputDecoration(
                  hintText: 'Write a comment...',
                  isDense: true,
                  filled: true,
                  fillColor: scheme.surfaceContainerHighest,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                ),
              ),
            ),
            const SizedBox(width: 6),
            IconButton.filled(onPressed: _addComment, icon: const Icon(Icons.send, size: 18)),
          ]),
        ]),
      ),
    );
  }
}
