import 'dart:math';
import 'package:flutter/foundation.dart';
import '../../domain/entities/post_entity.dart';
import '../../domain/repositories/post_repository.dart';
import '../../../../config/app_config.dart';

class MockPostRepository implements PostRepository {
  final List<PostEntity> _posts = [];
  final List<StoryEntity> _stories = [];
  final Map<String, List<Map<String, dynamic>>> _comments = {};

  MockPostRepository() {
    _initMockData();
  }

  void _initMockData() {
    // Generate active stories
    _stories.addAll([
      StoryEntity(
        id: 'story_1',
        creatorId: 'user_sara',
        creatorUsername: 'sara_creative',
        creatorAvatarUrl: 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=150&q=80',
        mediaUrl: 'https://images.unsplash.com/photo-1618005182384-a83a8bd57fbe?w=600&q=80',
        type: StoryType.image,
        createdAt: DateTime.now(),
        expiresAt: DateTime.now().add(const Duration(hours: 24)),
      ),
      StoryEntity(
        id: 'story_2',
        creatorId: 'user_marcus',
        creatorUsername: 'marcus_beats',
        creatorAvatarUrl: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=150&q=80',
        mediaUrl: 'https://assets.mixkit.co/videos/preview/mixkit-girl-in-neon-sign-nightclub-42244-large.mp4',
        type: StoryType.video,
        createdAt: DateTime.now(),
        expiresAt: DateTime.now().add(const Duration(hours: 24)),
      ),
      StoryEntity(
        id: 'story_3',
        creatorId: 'user_elena',
        creatorUsername: 'elena_travels',
        creatorAvatarUrl: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=150&q=80',
        mediaUrl: 'https://images.unsplash.com/photo-1506929562872-bb421503ef21?w=600&q=80',
        type: StoryType.image,
        createdAt: DateTime.now(),
        expiresAt: DateTime.now().add(const Duration(hours: 24)),
      ),
    ]);

    // Initial mock posts
    _posts.addAll([
      // Carousel images post
      PostEntity(
        id: 'post_1',
        creatorId: 'user_sara',
        creatorUsername: 'sara_creative',
        creatorAvatarUrl: 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=150&q=80',
        isCreatorVerified: true,
        caption: 'Exploration in typography and layout design. Modern gradients are here to stay! #graphicdesign #uiux #inspiration',
        mediaUrls: [
          'https://images.unsplash.com/photo-1550684848-fac1c5b4e853?w=600&q=80',
          'https://images.unsplash.com/photo-1618005182384-a83a8bd57fbe?w=600&q=80',
          'https://images.unsplash.com/photo-1579546929518-9e396f3cc809?w=600&q=80',
        ],
        type: PostType.carousel,
        likes: ['current_user_123', 'user_marcus'],
        commentsCount: 3,
        location: 'San Francisco, CA',
        hashtags: ['graphicdesign', 'uiux', 'inspiration'],
        createdAt: DateTime.now().subtract(const Duration(hours: 3)),
      ),
      // Video Reel post 1
      PostEntity(
        id: 'reel_1',
        creatorId: 'user_marcus',
        creatorUsername: 'marcus_beats',
        creatorAvatarUrl: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=150&q=80',
        isCreatorVerified: false,
        caption: 'Late night sessions in the studio. Testing the new modular synth rig! 🎹🔊 #musicproducer #synthwave #synthesizer',
        mediaUrls: [
          'https://assets.mixkit.co/videos/preview/mixkit-man-dancing-under-neon-lights-42245-large.mp4',
        ],
        type: PostType.video,
        likes: ['user_sara', 'user_elena'],
        commentsCount: 14,
        location: 'Studio C',
        hashtags: ['musicproducer', 'synthwave', 'synthesizer'],
        createdAt: DateTime.now().subtract(const Duration(hours: 6)),
      ),
      // Audio stream post
      PostEntity(
        id: 'post_audio_1',
        creatorId: 'user_marcus',
        creatorUsername: 'marcus_beats',
        creatorAvatarUrl: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=150&q=80',
        caption: 'Listen to this ambient demo stream. Releasing the full album next week! Let me know your thoughts.',
        mediaUrls: [
          'https://images.unsplash.com/photo-1511671782779-c97d3d27a1d4?w=400&q=80',
        ],
        type: PostType.audio,
        audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3',
        audioDurationSeconds: 372,
        audioWaveform: List.generate(40, (i) => Random().nextDouble() * 0.8 + 0.2),
        likes: ['current_user_123', 'user_elena', 'user_sara'],
        commentsCount: 2,
        hashtags: ['ambient', 'chill', 'electronic'],
        createdAt: DateTime.now().subtract(const Duration(hours: 12)),
      ),
      // Single photo post
      PostEntity(
        id: 'post_2',
        creatorId: 'user_elena',
        creatorUsername: 'elena_travels',
        creatorAvatarUrl: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=150&q=80',
        isCreatorVerified: true,
        caption: 'Waking up to this view in Bali makes all the flights worth it. 🌴☀️ #travelblog #wanderlust #bali',
        mediaUrls: [
          'https://images.unsplash.com/photo-1506929562872-bb421503ef21?w=600&q=80',
        ],
        type: PostType.image,
        likes: ['user_sara', 'user_marcus'],
        commentsCount: 22,
        location: 'Ubud, Bali',
        hashtags: ['travelblog', 'wanderlust', 'bali'],
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
      // Video Reel post 2
      PostEntity(
        id: 'reel_2',
        creatorId: 'user_elena',
        creatorUsername: 'elena_travels',
        creatorAvatarUrl: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=150&q=80',
        isCreatorVerified: true,
        caption: 'Cyberpunk tunnels and urban neon. Tokyo at night hits different. 🌃🇯🇵 #tokyo #cyberpunk #aesthetic',
        mediaUrls: [
          'https://assets.mixkit.co/videos/preview/mixkit-neon-light-from-a-tunnel-in-a-futuristic-city-43951-large.mp4',
        ],
        type: PostType.video,
        likes: ['current_user_123', 'user_sara', 'user_marcus'],
        commentsCount: 8,
        location: 'Shinjuku, Tokyo',
        hashtags: ['tokyo', 'cyberpunk', 'aesthetic'],
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
      ),
    ]);

    // Initial mock comments
    _comments['post_1'] = [
      {
        'id': 'comment_11',
        'senderId': 'user_marcus',
        'senderName': 'Marcus Beats',
        'senderAvatar': 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=150&q=80',
        'content': 'This layout is super clean! Love the gradient overlay.',
        'createdAt': DateTime.now().subtract(const Duration(hours: 2)).toIso8601String(),
        'likesCount': 4,
        'replies': [],
      },
      {
        'id': 'comment_12',
        'senderId': 'user_elena',
        'senderName': 'Elena Travels',
        'senderAvatar': 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=150&q=80',
        'content': 'Can you share the colors palette specs?',
        'createdAt': DateTime.now().subtract(const Duration(hours: 1)).toIso8601String(),
        'likesCount': 2,
        'replies': [
          {
            'id': 'reply_121',
            'senderId': 'user_sara',
            'senderName': 'Sara Creative',
            'senderAvatar': 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=150&q=80',
            'content': 'Sure! It uses Rose (#F43F5E) shifting into Indigo (#8B5CF6).',
            'createdAt': DateTime.now().subtract(const Duration(minutes: 45)).toIso8601String(),
          }
        ],
      }
    ];

    _comments['reel_1'] = [
      {
        'id': 'comment_r1',
        'senderId': 'user_sara',
        'senderName': 'Sara Creative',
        'senderAvatar': 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=150&q=80',
        'content': 'The drop is insane! 🔥🙌',
        'createdAt': DateTime.now().subtract(const Duration(hours: 5)).toIso8601String(),
        'likesCount': 8,
        'replies': [],
      }
    ];
  }

  @override
  Future<List<PostEntity>> getFeedPosts({int limit = 10, String? startAfterPostId}) async {
    await Future.delayed(AppConfig.mockDelay);
    // Return sorted feed (newest first)
    final sorted = List<PostEntity>.from(_posts)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return sorted;
  }

  @override
  Future<List<PostEntity>> getUserPosts(String userId) async {
    await Future.delayed(const Duration(milliseconds: 200));
    return _posts.where((p) => p.creatorId == userId).toList();
  }

  @override
  Future<List<PostEntity>> getSavedPosts(String userId) async {
    await Future.delayed(const Duration(milliseconds: 200));
    // Simulate saved posts (return post_1 and post_audio_1)
    return _posts.where((p) => p.id == 'post_1' || p.id == 'post_audio_1').toList();
  }

  @override
  Future<List<PostEntity>> getReels({int limit = 10, String? startAfterPostId}) async {
    await Future.delayed(AppConfig.mockDelay);
    return _posts.where((p) => p.type == PostType.video).toList();
  }

  @override
  Future<PostEntity> createPost(
    PostEntity post, {
    List<String>? localMediaPaths,
    String? localAudioPath,
  }) async {
    await Future.delayed(const Duration(seconds: 2)); // Simulate uploading delay

    final newPost = PostEntity(
      id: 'post_${DateTime.now().millisecondsSinceEpoch}',
      creatorId: post.creatorId,
      creatorUsername: post.creatorUsername,
      creatorAvatarUrl: post.creatorAvatarUrl,
      caption: post.caption,
      mediaUrls: localMediaPaths ?? post.mediaUrls,
      type: post.type,
      audioUrl: localAudioPath ?? post.audioUrl,
      audioDurationSeconds: post.audioDurationSeconds,
      audioWaveform: post.audioWaveform.isNotEmpty 
          ? post.audioWaveform 
          : List.generate(40, (i) => Random().nextDouble()),
      likes: const [],
      commentsCount: 0,
      location: post.location,
      hashtags: post.hashtags,
      createdAt: DateTime.now(),
    );

    _posts.insert(0, newPost);
    return newPost;
  }

  @override
  Future<void> deletePost(String postId) async {
    await Future.delayed(AppConfig.mockDelay);
    _posts.removeWhere((p) => p.id == postId);
  }

  @override
  Future<void> toggleLikePost(String postId, String userId) async {
    final idx = _posts.indexWhere((p) => p.id == postId);
    if (idx != -1) {
      final p = _posts[idx];
      final likes = List<String>.from(p.likes);
      if (likes.contains(userId)) {
        likes.remove(userId);
      } else {
        likes.add(userId);
      }
      _posts[idx] = p.copyWith(likes: likes);
    }
  }

  @override
  Future<List<StoryEntity>> getActiveStories() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _stories.where((s) => !s.isExpired).toList();
  }

  @override
  Future<void> createStory(StoryEntity story, {String? localMediaPath}) async {
    await Future.delayed(const Duration(seconds: 1));
    final newStory = StoryEntity(
      id: 'story_${DateTime.now().millisecondsSinceEpoch}',
      creatorId: story.creatorId,
      creatorUsername: story.creatorUsername,
      creatorAvatarUrl: story.creatorAvatarUrl,
      mediaUrl: localMediaPath ?? story.mediaUrl,
      type: story.type,
      textContent: story.textContent,
      createdAt: DateTime.now(),
      expiresAt: DateTime.now().add(const Duration(hours: 24)),
    );
    _stories.insert(0, newStory);
  }

  @override
  Future<void> viewStory(String storyId, String userId) async {
    final idx = _stories.indexWhere((s) => s.id == storyId);
    if (idx != -1) {
      final s = _stories[idx];
      if (!s.viewers.contains(userId)) {
        final viewers = List<String>.from(s.viewers)..add(userId);
        _stories[idx] = StoryEntity(
          id: s.id,
          creatorId: s.creatorId,
          creatorUsername: s.creatorUsername,
          creatorAvatarUrl: s.creatorAvatarUrl,
          mediaUrl: s.mediaUrl,
          type: s.type,
          textContent: s.textContent,
          createdAt: s.createdAt,
          expiresAt: s.expiresAt,
          viewers: viewers,
        );
      }
    }
  }

  @override
  Future<List<Map<String, dynamic>>> getComments(String postId) async {
    await Future.delayed(const Duration(milliseconds: 200));
    return _comments[postId] ?? [];
  }

  @override
  Future<void> addComment({
    required String postId,
    required String commentId,
    required String senderId,
    required String senderName,
    required String senderAvatar,
    required String content,
    String? replyToId,
  }) async {
    await Future.delayed(const Duration(milliseconds: 300));
    
    final postIdx = _posts.indexWhere((p) => p.id == postId);
    if (postIdx != -1) {
      final p = _posts[postIdx];
      _posts[postIdx] = p.copyWith(commentsCount: p.commentsCount + 1);
    }

    final commentList = _comments[postId] ?? [];
    
    if (replyToId != null) {
      final parentIdx = commentList.indexWhere((c) => c['id'] == replyToId);
      if (parentIdx != -1) {
        final parent = commentList[parentIdx];
        final replies = List<Map<String, dynamic>>.from(parent['replies'] ?? []);
        replies.add({
          'id': commentId,
          'senderId': senderId,
          'senderName': senderName,
          'senderAvatar': senderAvatar,
          'content': content,
          'createdAt': DateTime.now().toIso8601String(),
        });
        parent['replies'] = replies;
      }
    } else {
      commentList.add({
        'id': commentId,
        'senderId': senderId,
        'senderName': senderName,
        'senderAvatar': senderAvatar,
        'content': content,
        'createdAt': DateTime.now().toIso8601String(),
        'likesCount': 0,
        'replies': <Map<String, dynamic>>[],
      });
    }

    _comments[postId] = commentList;
  }

  @override
  Future<void> deleteComment(String postId, String commentId) async {
    final commentList = _comments[postId];
    if (commentList != null) {
      final lengthBefore = commentList.length;
      commentList.removeWhere((c) => c['id'] == commentId);
      
      // Also check sub-replies
      for (var c in commentList) {
        final replies = List<Map<String, dynamic>>.from(c['replies'] ?? []);
        replies.removeWhere((r) => r['id'] == commentId);
        c['replies'] = replies;
      }

      final postIdx = _posts.indexWhere((p) => p.id == postId);
      if (postIdx != -1) {
        final p = _posts[postIdx];
        _posts[postIdx] = p.copyWith(commentsCount: max(0, p.commentsCount - (lengthBefore - commentList.length)));
      }
    }
  }

  @override
  Future<void> toggleLikeComment(String postId, String commentId, String userId) async {
    final commentList = _comments[postId];
    if (commentList != null) {
      final idx = commentList.indexWhere((c) => c['id'] == commentId);
      if (idx != -1) {
        final c = commentList[idx];
        final currentLikes = c['likesCount'] as int? ?? 0;
        // Simple toggle simulation
        c['likesCount'] = currentLikes + 1; // Simulated increment
      }
    }
  }

  @override
  Future<List<PostEntity>> searchPosts(String query) async {
    await Future.delayed(const Duration(milliseconds: 300));
    if (query.isEmpty) return _posts;
    return _posts
        .where((p) =>
            p.caption.toLowerCase().contains(query.toLowerCase()) ||
            p.hashtags.any((tag) => tag.toLowerCase().contains(query.toLowerCase())))
        .toList();
  }

  @override
  Future<void> reportPost(String postId, String userId, String reason) async {
    debugPrint("Post $postId reported by $userId for: $reason");
  }

  @override
  Future<void> hidePost(String postId, String userId) async {
    _posts.removeWhere((p) => p.id == postId);
  }
}
