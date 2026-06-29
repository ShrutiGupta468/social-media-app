import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shimmer/shimmer.dart';
import 'package:go_router/go_router.dart';
import '../controllers/feed_controller.dart';
import '../widgets/post_card.dart';
import '../widgets/story_circle.dart';
import '../../../../core/theme/app_styles.dart';
import '../../../activity/presentation/controllers/activity_controller.dart';

class FeedScreen extends ConsumerStatefulWidget {
  const FeedScreen({super.key});

  @override
  ConsumerState<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends ConsumerState<FeedScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 400) {
      ref.read(feedControllerProvider.notifier).loadMore();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final feedState = ref.watch(feedControllerProvider);
    final storiesState = ref.watch(activeStoriesProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'VIBENET',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w900,
            letterSpacing: 2.0,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        actions: [
          // Admin shortcuts
          IconButton(
            icon: const Icon(Icons.admin_panel_settings_outlined),
            onPressed: () => context.push('/admin'),
          ),
          // Activity/Notifications Bell Badge
          Consumer(
            builder: (context, ref, child) {
              final unreadCount = ref.watch(activityUnreadCountProvider);
              return Stack(
                alignment: Alignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.notifications_none_rounded),
                    onPressed: () => context.push('/activity'),
                  ),
                  if (unreadCount > 0)
                    Positioned(
                      right: 4,
                      top: 4,
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: const BoxDecoration(
                          color: Color(0xFFF43F5E), // Rose red
                          shape: BoxShape.circle,
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 16,
                          minHeight: 16,
                        ),
                        child: Text(
                          '$unreadCount',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w900,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          // Direct Chat Inbox
          IconButton(
            icon: const Icon(Icons.forum_outlined),
            onPressed: () => context.push('/chat-list'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(feedControllerProvider.notifier).loadFeed(refresh: true),
        child: CustomScrollView(
          controller: _scrollController,
          slivers: [
            // 1. Stories Carousel Segment
            SliverToBoxAdapter(
              child: SizedBox(
                height: 110,
                child: storiesState.when(
                  data: (stories) {
                    if (stories.isEmpty) return const SizedBox.shrink();
                    return ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      itemCount: stories.length,
                      itemBuilder: (context, idx) {
                        final story = stories[idx];
                        return StoryCircle(
                          story: story,
                          onTap: () {
                            context.push(
                              '/story-view',
                              extra: {'stories': stories, 'initialIndex': idx},
                            );
                          },
                        );
                      },
                    );
                  },
                  loading: () => _buildStoriesShimmer(),
                  error: (_, __) => const SizedBox.shrink(),
                ),
              ),
            ),
            
            // Thin divider
            const SliverToBoxAdapter(
              child: Divider(height: 1, thickness: 0.5),
            ),

            // 2. Feed Posts Segment
            feedState.when(
              data: (posts) {
                if (posts.isEmpty) {
                  return const SliverFillRemaining(
                    child: Center(child: Text('No posts found. Start sharing!')),
                  );
                }
                return SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, idx) {
                      if (idx == posts.length) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 24.0),
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }
                      return PostCard(post: posts[idx]);
                    },
                    childCount: posts.length + (ref.read(feedControllerProvider.notifier).hasMore ? 1 : 0),
                  ),
                );
              },
              loading: () => SliverFillRemaining(
                child: _buildFeedShimmer(),
              ),
              error: (err, _) => SliverFillRemaining(
                child: Center(child: Text('Error loading feed: $err')),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStoriesShimmer() {
    return ListView.builder(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      itemCount: 5,
      itemBuilder: (context, idx) {
        return Shimmer.fromColors(
          baseColor: Colors.grey[300]!,
          highlightColor: Colors.grey[100]!,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Column(
              children: [
                Container(
                  height: 56,
                  width: 56,
                  decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.white),
                ),
                const SizedBox(height: 8),
                Container(height: 10, width: 40, color: Colors.white),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildFeedShimmer() {
    return ListView.builder(
      padding: AppStyles.paddingMD,
      itemCount: 2,
      itemBuilder: (context, idx) {
        return Shimmer.fromColors(
          baseColor: Colors.grey[300]!,
          highlightColor: Colors.grey[100]!,
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 12),
            height: 350,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppStyles.radiusMD),
            ),
          ),
        );
      },
    );
  }
}
