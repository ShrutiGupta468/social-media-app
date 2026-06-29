import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../../domain/entities/post_entity.dart';
import '../../domain/repositories/post_repository.dart';
import '../models/post_model.dart';

class FirebasePostRepository implements PostRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  @override
  Future<List<PostEntity>> getFeedPosts({int limit = 10, String? startAfterPostId}) async {
    Query query = _firestore
        .collection('posts')
        .orderBy('createdAt', descending: true)
        .limit(limit);

    if (startAfterPostId != null) {
      final startDoc = await _firestore.collection('posts').doc(startAfterPostId).get();
      if (startDoc.exists) {
        query = query.startAfterDocument(startDoc);
      }
    }

    final snapshot = await query.get();
    return snapshot.docs
        .map((doc) => PostModel.fromJson(doc.data() as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<PostEntity>> getUserPosts(String userId) async {
    final snapshot = await _firestore
        .collection('posts')
        .where('creatorId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .get();

    return snapshot.docs
        .map((doc) => PostModel.fromJson(doc.data() as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<PostEntity>> getSavedPosts(String userId) async {
    final savedSnapshot = await _firestore
        .collection('users')
        .doc(userId)
        .collection('saved')
        .get();

    if (savedSnapshot.docs.isEmpty) return [];

    final postIds = savedSnapshot.docs.map((doc) => doc.id).toList();
    final List<PostEntity> posts = [];

    // Firestore `whereIn` limit is 10 items. Query in chunks if needed.
    for (var i = 0; i < postIds.length; i += 10) {
      final chunk = postIds.sublist(i, i + 10 > postIds.length ? postIds.length : i + 10);
      final postSnapshot = await _firestore
          .collection('posts')
          .where(FieldPath.documentId, whereIn: chunk)
          .get();
      
      posts.addAll(
        postSnapshot.docs.map((doc) => PostModel.fromJson(doc.data() as Map<String, dynamic>)),
      );
    }

    return posts;
  }

  @override
  Future<List<PostEntity>> getReels({int limit = 10, String? startAfterPostId}) async {
    Query query = _firestore
        .collection('posts')
        .where('type', isEqualTo: PostType.video.name)
        .orderBy('createdAt', descending: true)
        .limit(limit);

    if (startAfterPostId != null) {
      final startDoc = await _firestore.collection('posts').doc(startAfterPostId).get();
      if (startDoc.exists) {
        query = query.startAfterDocument(startDoc);
      }
    }

    final snapshot = await query.get();
    return snapshot.docs
        .map((doc) => PostModel.fromJson(doc.data() as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<PostEntity> createPost(
    PostEntity post, {
    List<String>? localMediaPaths,
    String? localAudioPath,
  }) async {
    final postId = _firestore.collection('posts').doc().id;
    final List<String> mediaUrls = [];
    String? audioUrl;

    // 1. Upload files to Storage
    if (localMediaPaths != null) {
      for (int i = 0; i < localMediaPaths.length; i++) {
        final path = localMediaPaths[i];
        final ref = _storage.ref().child('posts/$postId/images/media_$i.jpg');
        await ref.putFile(File(path));
        final url = await ref.getDownloadURL();
        mediaUrls.add(url);
      }
    }

    if (localAudioPath != null) {
      final ref = _storage.ref().child('posts/$postId/audio/track.mp3');
      await ref.putFile(File(localAudioPath));
      audioUrl = await ref.getDownloadURL();
    }

    final newPostModel = PostModel(
      id: postId,
      creatorId: post.creatorId,
      creatorUsername: post.creatorUsername,
      creatorAvatarUrl: post.creatorAvatarUrl,
      caption: post.caption,
      mediaUrls: mediaUrls.isNotEmpty ? mediaUrls : post.mediaUrls,
      type: post.type,
      audioUrl: audioUrl ?? post.audioUrl,
      audioDurationSeconds: post.audioDurationSeconds,
      audioWaveform: post.audioWaveform,
      likes: const [],
      commentsCount: 0,
      location: post.location,
      hashtags: post.hashtags,
      createdAt: DateTime.now(),
    );

    // 2. Save document to Firestore
    await _firestore.collection('posts').doc(postId).set(newPostModel.toJson());

    // 3. Update postsCount in user Profile doc
    await _firestore.collection('users').doc(post.creatorId).update({
      'postsCount': FieldValue.increment(1),
    });

    return newPostModel;
  }

  @override
  Future<void> deletePost(String postId) async {
    final doc = await _firestore.collection('posts').doc(postId).get();
    if (doc.exists) {
      final data = doc.data()!;
      final creatorId = data['creatorId'];

      await _firestore.collection('posts').doc(postId).delete();
      await _firestore.collection('users').doc(creatorId).update({
        'postsCount': FieldValue.increment(-1),
      });

      // Storage cleanup is usually handled by Firebase functions or triggers,
      // but you can clean references here as well.
    }
  }

  @override
  Future<void> toggleLikePost(String postId, String userId) async {
    final ref = _firestore.collection('posts').doc(postId);
    
    // Use transaction to prevent race conditions on like arrays
    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(ref);
      if (snapshot.exists) {
        final data = snapshot.data() as Map<String, dynamic>;
        final likes = List<String>.from(data['likes'] ?? []);
        
        if (likes.contains(userId)) {
          likes.remove(userId);
        } else {
          likes.add(userId);
        }
        transaction.update(ref, {'likes': likes});
      }
    });
  }

  @override
  Future<List<StoryEntity>> getActiveStories() async {
    final now = DateTime.now().toIso8601String();
    final snapshot = await _firestore
        .collection('stories')
        .where('expiresAt', isGreaterThan: now)
        .get();

    return snapshot.docs
        .map((doc) => StoryModel.fromJson(doc.data() as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> createStory(StoryEntity story, {String? localMediaPath}) async {
    final storyId = _firestore.collection('stories').doc().id;
    String mediaUrl = story.mediaUrl;

    if (localMediaPath != null) {
      final ref = _storage.ref().child('stories/$storyId/media.jpg');
      await ref.putFile(File(localMediaPath));
      mediaUrl = await ref.getDownloadURL();
    }

    final newStoryModel = StoryModel(
      id: storyId,
      creatorId: story.creatorId,
      creatorUsername: story.creatorUsername,
      creatorAvatarUrl: story.creatorAvatarUrl,
      mediaUrl: mediaUrl,
      type: story.type,
      textContent: story.textContent,
      createdAt: DateTime.now(),
      expiresAt: DateTime.now().add(const Duration(hours: 24)),
    );

    await _firestore.collection('stories').doc(storyId).set(newStoryModel.toJson());
  }

  @override
  Future<void> viewStory(String storyId, String userId) async {
    await _firestore.collection('stories').doc(storyId).update({
      'viewers': FieldValue.arrayUnion([userId]),
    });
  }

  @override
  Future<List<Map<String, dynamic>>> getComments(String postId) async {
    final snapshot = await _firestore
        .collection('posts')
        .doc(postId)
        .collection('comments')
        .orderBy('createdAt', descending: false)
        .get();

    return snapshot.docs.map((doc) => doc.data()).toList();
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
    final ref = _firestore.collection('posts').doc(postId);
    final batch = _firestore.batch();

    final commentRef = ref.collection('comments').doc(commentId);
    final commentData = {
      'id': commentId,
      'senderId': senderId,
      'senderName': senderName,
      'senderAvatar': senderAvatar,
      'content': content,
      'createdAt': DateTime.now().toIso8601String(),
      'likesCount': 0,
      'replyToId': replyToId,
    };

    batch.set(commentRef, commentData);
    batch.update(ref, {'commentsCount': FieldValue.increment(1)});

    await batch.commit();
  }

  @override
  Future<void> deleteComment(String postId, String commentId) async {
    final ref = _firestore.collection('posts').doc(postId);
    final batch = _firestore.batch();

    batch.delete(ref.collection('comments').doc(commentId));
    batch.update(ref, {'commentsCount': FieldValue.increment(-1)});

    await batch.commit();
  }

  @override
  Future<void> toggleLikeComment(String postId, String commentId, String userId) async {
    // Basic increment operation
    await _firestore
        .collection('posts')
        .doc(postId)
        .collection('comments')
        .doc(commentId)
        .update({'likesCount': FieldValue.increment(1)});
  }

  @override
  Future<List<PostEntity>> searchPosts(String query) async {
    if (query.isEmpty) return [];

    final snapshot = await _firestore
        .collection('posts')
        .where('hashtags', arrayContains: query.toLowerCase())
        .limit(20)
        .get();

    return snapshot.docs
        .map((doc) => PostModel.fromJson(doc.data() as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> reportPost(String postId, String userId, String reason) async {
    await _firestore.collection('reports').add({
      'postId': postId,
      'reportedBy': userId,
      'reason': reason,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> hidePost(String postId, String userId) async {
    // Hide a post locally by creating a reference under hidden collection
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('hiddenPosts')
        .doc(postId)
        .set({'hiddenAt': FieldValue.serverTimestamp()});
  }
}
