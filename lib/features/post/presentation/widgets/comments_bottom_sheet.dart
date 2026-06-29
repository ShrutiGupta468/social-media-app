import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../controllers/feed_controller.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../../core/theme/app_styles.dart';
import '../../../../core/providers/repository_provider.dart';

class CommentsBottomSheet extends ConsumerStatefulWidget {
  final String postId;

  const CommentsBottomSheet({required this.postId, super.key});

  @override
  ConsumerState<CommentsBottomSheet> createState() => _CommentsBottomSheetState();
}

class _CommentsBottomSheetState extends ConsumerState<CommentsBottomSheet> {
  final _commentController = TextEditingController();
  String? _replyToCommentId;
  String? _replyToUsername;

  void _onPostComment() async {
    final text = _commentController.text.trim();
    if (text.isEmpty) return;

    final me = ref.read(authControllerProvider).value;
    if (me == null) return;

    final commentId = const Uuid().v4();
    
    // Call repository to save comment
    await ref.read(postRepositoryProvider).addComment(
          postId: widget.postId,
          commentId: commentId,
          senderId: me.id,
          senderName: me.fullName,
          senderAvatar: me.avatarUrl,
          content: text,
          replyToId: _replyToCommentId,
        );

    // Refresh comments stream/future
    ref.invalidate(postCommentsProvider(widget.postId));

    _commentController.clear();
    setState(() {
      _replyToCommentId = null;
      _replyToUsername = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final commentsFuture = ref.watch(postCommentsProvider(widget.postId));
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      maxChildSize: 0.9,
      minChildSize: 0.5,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF16161D) : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(AppStyles.radiusLG)),
          ),
          child: Column(
            children: [
              // Top drag indicator handle
              const SizedBox(height: 12),
              Container(
                width: 40,
                height: 4.5,
                decoration: BoxDecoration(
                  color: isDark ? Colors.white24 : Colors.black12,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Comments',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 12),
              const Divider(height: 1),

              // Comments lists builder
              Expanded(
                child: commentsFuture.when(
                  data: (comments) {
                    if (comments.isEmpty) {
                      return const Center(child: Text('No comments yet. Start the conversation!'));
                    }
                    return ListView.builder(
                      controller: scrollController,
                      padding: AppStyles.paddingMD,
                      itemCount: comments.length,
                      itemBuilder: (context, idx) {
                        final comment = comments[idx];
                        // If it's a sub-reply, skip direct render since we draw them underneath parent comment
                        if (comment['replyToId'] != null) return const SizedBox.shrink();

                        final replies = List<Map<String, dynamic>>.from(comment['replies'] ?? []);

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildCommentTile(comment),
                            // Nested Replies Indent
                            if (replies.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(left: 44.0),
                                child: Column(
                                  children: replies.map((reply) => _buildCommentTile(reply, isReply: true)).toList(),
                                ),
                              ),
                            const Divider(height: 16, thickness: 0.3),
                          ],
                        );
                      },
                    );
                  },
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (err, _) => Center(child: Text('Error loading comments: $err')),
                ),
              ),

              // Typing prompt bar
              if (_replyToUsername != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.08),
                  child: Row(
                    children: [
                      Text(
                        'Replying to @$_replyToUsername',
                        style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w600),
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: () => setState(() {
                          _replyToCommentId = null;
                          _replyToUsername = null;
                        }),
                        child: const Icon(Icons.close_rounded, size: 16),
                      ),
                    ],
                  ),
                ),

              // Input chat composer
              SafeArea(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1C1C24) : Colors.grey[50],
                    border: Border(top: BorderSide(color: isDark ? Colors.white10 : Colors.black12)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _commentController,
                          decoration: const InputDecoration(
                            hintText: 'Add a comment...',
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.send_rounded),
                        color: Theme.of(context).colorScheme.primary,
                        onPressed: _onPostComment,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCommentTile(Map<String, dynamic> comment, {bool isReply = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.network(
              comment['senderAvatar'] ?? '',
              height: isReply ? 28 : 34,
              width: isReply ? 28 : 34,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      comment['senderName'] ?? '',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      '• 2h',
                      style: TextStyle(color: Colors.grey, fontSize: 11),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  comment['content'] ?? '',
                  style: const TextStyle(fontSize: 13, height: 1.3),
                ),
                const SizedBox(height: 6),
                if (!isReply)
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _replyToCommentId = comment['id'];
                        _replyToUsername = comment['senderName'];
                      });
                    },
                    child: const Text(
                      'Reply',
                      style: TextStyle(color: Colors.grey, fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                  ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.favorite_border_rounded, size: 16, color: Colors.grey),
            onPressed: () {
              // Toggle comment liking
            },
          ),
        ],
      ),
    );
  }
}
