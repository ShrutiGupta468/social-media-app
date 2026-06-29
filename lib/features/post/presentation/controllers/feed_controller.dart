import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/post_entity.dart';
import '../../../../core/providers/repository_provider.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';

class FeedController extends StateNotifier<AsyncValue<List<PostEntity>>> {
  final Ref _ref;
  bool _hasMore = true;
  bool _isLoadingMore = false;

  FeedController(this._ref) : super(const AsyncValue.loading()) {
    loadFeed();
  }

  bool get hasMore => _hasMore;
  bool get isLoadingMore => _isLoadingMore;

  Future<void> loadFeed({bool refresh = false}) async {
    if (refresh) {
      _hasMore = true;
      _isLoadingMore = false;
      state = const AsyncValue.loading();
    }

    if (!_hasMore) return;

    try {
      final currentList = state.value ?? [];
      final lastId = currentList.isNotEmpty ? currentList.last.id : null;

      final newPosts = await _ref.read(postRepositoryProvider).getFeedPosts(
            limit: 10,
            startAfterPostId: refresh ? null : lastId,
          );

      if (newPosts.length < 10) {
        _hasMore = false;
      }

      if (refresh) {
        state = AsyncValue.data(newPosts);
      } else {
        state = AsyncValue.data([...currentList, ...newPosts]);
      }
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> loadMore() async {
    if (_isLoadingMore || !_hasMore) return;
    _isLoadingMore = true;
    try {
      await loadFeed();
    } finally {
      _isLoadingMore = false;
    }
  }

  /// Optimistic Like update for responsive UI response
  Future<void> toggleLike(String postId) async {
    final currentUser = _ref.read(authControllerProvider).value;
    if (currentUser == null) return;

    final currentPosts = state.value;
    if (currentPosts == null) return;

    final updatedPosts = currentPosts.map((post) {
      if (post.id == postId) {
        final likes = List<String>.from(post.likes);
        if (likes.contains(currentUser.id)) {
          likes.remove(currentUser.id);
        } else {
          likes.add(currentUser.id);
        }
        return post.copyWith(likes: likes);
      }
      return post;
    }).toList();

    // Set state immediately (Optimistic)
    state = AsyncValue.data(updatedPosts);

    try {
      await _ref.read(postRepositoryProvider).toggleLikePost(postId, currentUser.id);
    } catch (e) {
      // Revert if error occurs
      state = AsyncValue.data(currentPosts);
    }
  }

  Future<void> addNewPost(PostEntity post) async {
    final current = state.value ?? [];
    state = AsyncValue.data([post, ...current]);
  }

  Future<void> deletePost(String postId) async {
    final current = state.value ?? [];
    state = AsyncValue.data(current.where((p) => p.id != postId).toList());
    await _ref.read(postRepositoryProvider).deletePost(postId);
  }

  Future<void> hidePost(String postId) async {
    final current = state.value ?? [];
    state = AsyncValue.data(current.where((p) => p.id != postId).toList());
    final me = _ref.read(authControllerProvider).value;
    if (me != null) {
      await _ref.read(postRepositoryProvider).hidePost(postId, me.id);
    }
  }
}

// Providers
final feedControllerProvider = StateNotifierProvider<FeedController, AsyncValue<List<PostEntity>>>((ref) {
  return FeedController(ref);
});

final reelsControllerProvider = FutureProvider<List<PostEntity>>((ref) async {
  return await ref.read(postRepositoryProvider).getReels();
});

final activeStoriesProvider = FutureProvider<List<StoryEntity>>((ref) async {
  return await ref.read(postRepositoryProvider).getActiveStories();
});

final userPostsProvider = FutureProvider.family<List<PostEntity>, String>((ref, userId) async {
  return await ref.read(postRepositoryProvider).getUserPosts(userId);
});

final savedPostsProvider = FutureProvider.family<List<PostEntity>, String>((ref, userId) async {
  return await ref.read(postRepositoryProvider).getSavedPosts(userId);
});

final postCommentsProvider = FutureProvider.family<List<Map<String, dynamic>>, String>((ref, postId) async {
  return await ref.read(postRepositoryProvider).getComments(postId);
});
