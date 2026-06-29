import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../post/presentation/controllers/feed_controller.dart';
import '../../../post/domain/entities/post_entity.dart';
import '../../../../core/theme/app_styles.dart';
import '../../../../core/providers/theme_provider.dart';
import '../../../../core/providers/repository_provider.dart';

class ProfileScreen extends ConsumerWidget {
  final String? userId;

  const ProfileScreen({this.userId, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(authControllerProvider).value;
    
    // Resolve target profile details
    final isMe = userId == null || userId == me?.id;
    final targetId = isMe ? (me?.id ?? '') : userId!;

    final userFuture = ref.watch(profileUserProvider(targetId));

    return Scaffold(
      body: userFuture.when(
        data: (user) {
          if (user == null) {
            return const Center(child: Text('User profile not found.'));
          }

          final postsFuture = ref.watch(userPostsProvider(user.id));
          final savedFuture = ref.watch(savedPostsProvider(user.id));
          final isDark = Theme.of(context).brightness == Brightness.dark;

          return DefaultTabController(
            length: isMe ? 3 : 2,
            child: NestedScrollView(
              headerSliverBuilder: (context, innerBoxIsScrolled) {
                return [
                  SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 1. Cover & Avatar overlapping segment
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            // Cover banner
                            Image.network(
                              user.coverUrl.isNotEmpty
                                  ? user.coverUrl
                                  : 'https://images.unsplash.com/photo-1579546929518-9e396f3cc809?w=600&q=80',
                              height: 180,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                            // Frosted dark overlay for contrast
                            Container(
                              height: 180,
                              color: Colors.black26,
                            ),
                            // Back button if external
                            if (!isMe)
                              Positioned(
                                top: 40,
                                left: 16,
                                child: Container(
                                  decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.black38),
                                  child: IconButton(
                                    icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                                    onPressed: () => context.pop(),
                                  ),
                                ),
                              ),
                            // Avatar overlay placement
                            Positioned(
                              bottom: -45,
                              left: 20,
                              child: Container(
                                padding: const EdgeInsets.all(4.0),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Theme.of(context).scaffoldBackgroundColor,
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(40),
                                  child: Image.network(
                                    user.avatarUrl,
                                    height: 80,
                                    width: 80,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 54),

                        // 2. User info text fields
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    user.fullName,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
                                  ),
                                  if (user.isVerified) ...[
                                    const SizedBox(width: 6),
                                    Icon(Icons.verified_rounded, size: 18, color: Theme.of(context).colorScheme.primary),
                                  ]
                                ],
                              ),
                              Text(
                                '@${user.username}',
                                style: const TextStyle(color: Colors.grey, fontSize: 13),
                              ),
                              if (user.profession.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Theme.of(context).colorScheme.primary.withOpacity(0.08),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    user.profession,
                                    style: TextStyle(
                                      color: Theme.of(context).colorScheme.primary,
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                              if (user.bio.isNotEmpty) ...[
                                const SizedBox(height: 12),
                                Text(
                                  user.bio,
                                  style: const TextStyle(fontSize: 13, height: 1.4),
                                ),
                              ],
                              if (user.location.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    const Icon(Icons.location_on_outlined, size: 14, color: Colors.grey),
                                    const SizedBox(width: 4),
                                    Text(user.location, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),

                        const SizedBox(height: 20),

                        // 3. User stats counters (Followers, posts with animated numbers)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              AnimatedCounter(targetValue: user.postsCount, label: 'Posts'),
                              AnimatedCounter(targetValue: user.followersCount, label: 'Followers'),
                              AnimatedCounter(targetValue: user.followingCount, label: 'Following'),
                            ],
                          ),
                        ),

                        const SizedBox(height: 20),

                        // 4. Follow Actions Toggles
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20.0),
                          child: isMe
                              ? Row(
                                  children: [
                                    Expanded(
                                      child: OutlinedButton(
                                        onPressed: () => context.push('/edit-profile'),
                                        style: OutlinedButton.styleFrom(
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppStyles.radiusSM)),
                                        ),
                                        child: const Text('Edit Profile'),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    IconButton(
                                      icon: Icon(
                                        ref.watch(themeModeProvider) == ThemeMode.dark
                                            ? Icons.light_mode_outlined
                                            : Icons.dark_mode_outlined,
                                      ),
                                      onPressed: () {
                                        ref.read(themeModeProvider.notifier).toggleTheme();
                                      },
                                    ),
                                    const SizedBox(width: 8),
                                    IconButton(
                                      icon: const Icon(Icons.settings_outlined),
                                      onPressed: () => context.push('/privacy-settings'),
                                    ),
                                  ],
                                )
                              : Row(
                                  children: [
                                    Expanded(
                                      child: ElevatedButton(
                                        onPressed: () {
                                          if (me != null) {
                                            ref.read(authRepositoryProvider).toggleFollow(me.id, user.id);
                                            ref.invalidate(profileUserProvider(targetId));
                                          }
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Theme.of(context).colorScheme.primary,
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppStyles.radiusSM)),
                                        ),
                                        child: const Text('Follow', style: TextStyle(color: Colors.white)),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    OutlinedButton(
                                      onPressed: () {
                                        context.push('/chat/${user.id}?name=${user.fullName}&isGroup=false');
                                      },
                                      style: OutlinedButton.styleFrom(
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppStyles.radiusSM)),
                                      ),
                                      child: const Text('Message'),
                                    ),
                                  ],
                                ),
                        ),
                        const SizedBox(height: 16),

                        // 4. Story Highlights Section (Horizontally scrollable circles)
                        Padding(
                          padding: const EdgeInsets.only(left: 20.0, bottom: 16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Highlights',
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.grey),
                              ),
                              const SizedBox(height: 8),
                              SizedBox(
                                height: 80,
                                child: ListView(
                                  scrollDirection: Axis.horizontal,
                                  shrinkWrap: true,
                                  children: [
                                    _buildHighlightCircle('Beats 🎵', 'https://images.unsplash.com/photo-1598488035139-bdbb2231ce04?w=150&q=80'),
                                    _buildHighlightCircle('Vibes ✨', 'https://images.unsplash.com/photo-1618005182384-a83a8bd57fbe?w=150&q=80'),
                                    _buildHighlightCircle('Studio 🎙️', 'https://images.unsplash.com/photo-1511671782779-c97d3d27a1d4?w=150&q=80'),
                                    _buildHighlightCircle('FAQ ❓', 'https://images.unsplash.com/photo-1506929562872-bb421503ef21?w=150&q=80'),
                                    _buildHighlightCircle('Live 🔴', 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=150&q=80'),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  SliverPersistentHeader(
                    pinned: true,
                    delegate: _SliverTabHeaderDelegate(
                      TabBar(
                        indicatorColor: Theme.of(context).colorScheme.primary,
                        labelColor: Theme.of(context).colorScheme.primary,
                        unselectedLabelColor: Colors.grey,
                        tabs: [
                          const Tab(icon: Icon(Icons.grid_on_rounded)),
                          const Tab(icon: Icon(Icons.video_library_rounded)),
                          if (isMe) const Tab(icon: Icon(Icons.bookmark_border_rounded)),
                        ],
                      ),
                      isDark: isDark,
                    ),
                  ),
                ];
              },
              body: TabBarView(
                children: [
                  // Posts Grid View
                  _buildGridList(postsFuture),
                  // Reels grid View
                  _buildGridList(postsFuture, reelsOnly: true),
                  // Saved items view
                  if (isMe) _buildGridList(savedFuture),
                ],
              ),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Profile error: $err')),
      ),
    );
  }

  Widget _buildHighlightCircle(String label, String imageUrl) {
    return Padding(
      padding: const EdgeInsets.only(right: 16.0),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(2.0),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.grey.withOpacity(0.3), width: 1.5),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Image.network(
                imageUrl,
                height: 48,
                width: 48,
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _buildGridList(AsyncValue<List<PostEntity>> postsVal, {bool reelsOnly = false}) {
    return postsVal.when(
      data: (posts) {
        final list = reelsOnly ? posts.where((p) => p.type == PostType.video).toList() : posts;
        if (list.isEmpty) {
          return const Center(child: Text('No media items to display here.'));
        }
        return GridView.builder(
          padding: const EdgeInsets.all(4),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 4,
            mainAxisSpacing: 4,
          ),
          itemCount: list.length,
          itemBuilder: (context, idx) {
            final p = list[idx];
            return Container(
              color: Colors.grey[300],
              child: Image.network(
                p.mediaUrls.isNotEmpty 
                    ? p.mediaUrls.first 
                    : 'https://images.unsplash.com/photo-1550684848-fac1c5b4e853?w=300&q=80',
                fit: BoxFit.cover,
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Center(child: Text('Error: $err')),
    );
  }
}

class _SliverTabHeaderDelegate extends SliverPersistentHeaderDelegate {
  final TabBar _tabBar;
  final bool isDark;

  _SliverTabHeaderDelegate(this._tabBar, {required this.isDark});

  @override
  double get minExtent => _tabBar.preferredSize.height;
  @override
  double get maxExtent => _tabBar.preferredSize.height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: isDark ? const Color(0xFF0F0F14) : const Color(0xFFFAFAFC),
      child: _tabBar,
    );
  }

  @override
  bool shouldRebuild(_SliverTabHeaderDelegate oldDelegate) {
    return false;
  }
}

// Stateful Counter widget for counting metrics animation
class AnimatedCounter extends StatefulWidget {
  final int targetValue;
  final String label;

  const AnimatedCounter({
    required this.targetValue,
    required this.label,
    super.key,
  });

  @override
  State<AnimatedCounter> createState() => _AnimatedCounterState();
}

class _AnimatedCounterState extends State<AnimatedCounter> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _animation = Tween<double>(begin: 0.0, end: widget.targetValue.toDouble()).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
    _controller.forward();
  }

  @override
  void didUpdateWidget(covariant AnimatedCounter oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.targetValue != widget.targetValue) {
      _animation = Tween<double>(
        begin: _animation.value,
        end: widget.targetValue.toDouble(),
      ).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
      );
      _controller.reset();
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        final val = _animation.value.toInt();
        return Column(
          children: [
            Text(
              '$val',
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 18,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              widget.label,
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        );
      },
    );
  }
}
