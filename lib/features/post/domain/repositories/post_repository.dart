import '../entities/post_entity.dart';

abstract class PostRepository {
  /// Fetch paginated general feed posts
  Future<List<PostEntity>> getFeedPosts({int limit = 10, String? startAfterPostId});

  /// Fetch posts for a specific profile
  Future<List<PostEntity>> getUserPosts(String userId);

  /// Fetch posts saved by the user
  Future<List<PostEntity>> getSavedPosts(String userId);

  /// Fetch vertical video Reels only
  Future<List<PostEntity>> getReels({int limit = 10, String? startAfterPostId});

  /// Create and upload a new post
  Future<PostEntity> createPost(
    PostEntity post, {
    List<String>? localMediaPaths,
    String? localAudioPath,
  });

  /// Delete a post
  Future<void> deletePost(String postId);

  /// Like/Unlike operation
  Future<void> toggleLikePost(String postId, String userId);

  /// Fetch active unexpired stories for feed header
  Future<List<StoryEntity>> getActiveStories();

  /// Share a new story
  Future<void> createStory(StoryEntity story, {String? localMediaPath});

  /// Log a viewer view to a story
  Future<void> viewStory(String storyId, String userId);

  /// Fetch comments list for a post
  Future<List<Map<String, dynamic>>> getComments(String postId);

  /// Add a comment/reply
  Future<void> addComment({
    required String postId,
    required String commentId,
    required String senderId,
    required String senderName,
    required String senderAvatar,
    required String content,
    String? replyToId,
  });

  /// Delete a comment
  Future<void> deleteComment(String postId, String commentId);

  /// Like/Unlike a comment
  Future<void> toggleLikeComment(String postId, String commentId, String userId);

  /// Search for posts containing hashtag/query text
  Future<List<PostEntity>> searchPosts(String query);

  /// Report/Hide a post
  Future<void> reportPost(String postId, String userId, String reason);
  Future<void> hidePost(String postId, String userId);
}
