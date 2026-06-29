import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:video_player/video_player.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:share_plus/share_plus.dart';
import '../../domain/entities/post_entity.dart';
import '../controllers/feed_controller.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/providers/audio_playback_controller.dart';
import '../../../../core/providers/repository_provider.dart';
import '../../../../core/theme/app_styles.dart';
import '../../../../config/app_theme.dart';
import 'comments_bottom_sheet.dart';

class PostCard extends ConsumerStatefulWidget {
  final PostEntity post;

  const PostCard({required this.post, super.key});

  @override
  ConsumerState<PostCard> createState() => _PostCardState();
}

class _PostCardState extends ConsumerState<PostCard> {
  int _carouselIndex = 0;
  bool _showHeartOverlay = false;
  bool _isCaptionExpanded = false;

  // Video controller variables
  VideoPlayerController? _videoController;
  bool _isVideoInitialized = false;

  @override
  void initState() {
    super.initState();
    if (widget.post.type == PostType.video && widget.post.mediaUrls.isNotEmpty) {
      _initVideo();
    }
  }

  void _initVideo() async {
    _videoController = VideoPlayerController.networkUrl(Uri.parse(widget.post.mediaUrls.first));
    try {
      await _videoController!.initialize();
      await _videoController!.setLooping(true);
      if (mounted) {
        setState(() {
          _isVideoInitialized = true;
        });
      }
    } catch (e) {
      debugPrint("Error loading video card: $e");
    }
  }

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
  }

  void _triggerDoubleTapLike() {
    final me = ref.read(authControllerProvider).value;
    if (me == null) return;

    if (!widget.post.likes.contains(me.id)) {
      ref.read(feedControllerProvider.notifier).toggleLike(widget.post.id);
    }
    setState(() => _showHeartOverlay = true);
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) setState(() => _showHeartOverlay = false);
    });
  }

  void _openComments() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => CommentsBottomSheet(postId: widget.post.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final me = ref.watch(authControllerProvider).value;
    final isLiked = me != null && widget.post.likes.contains(me.id);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkSurface : AppTheme.lightSurface,
        borderRadius: BorderRadius.circular(AppStyles.radiusMD),
        boxShadow: AppStyles.softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Post Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10.0),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(2.0),
                  decoration: AppStyles.avatarRingDecoration(),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Image.network(
                      widget.post.creatorAvatarUrl,
                      height: 36,
                      width: 36,
                      fit: BoxFit.cover,
                    ),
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
                            widget.post.creatorUsername,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                          if (widget.post.isCreatorVerified) ...[
                            const SizedBox(width: 4),
                            Icon(Icons.verified_rounded, size: 14, color: Theme.of(context).colorScheme.primary),
                          ],
                        ],
                      ),
                      if (widget.post.location != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          widget.post.location!,
                          style: const TextStyle(fontSize: 11, color: Colors.grey),
                        ),
                      ],
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.more_vert_rounded, color: Colors.grey),
                  onPressed: () => _showPostOptions(context),
                ),
              ],
            ),
          ),

          // 2. Media Viewport (Handles Double Tap)
          GestureDetector(
            onDoubleTap: _triggerDoubleTapLike,
            child: Stack(
              alignment: Alignment.center,
              children: [
                ClipRRect(
                  child: _buildMediaWidget(context),
                ),

                // Double tap Heart Animation overlay
                if (_showHeartOverlay)
                  const HeartExplosionOverlay(),
              ],
            ),
          ),

          // 3. Post Actions panel (Likes, Comments, Shares, Saves)
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                IconButton(
                  icon: Icon(
                    isLiked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                    color: isLiked ? const Color(0xFFF43F5E) : (isDark ? Colors.white70 : Colors.black87),
                  ),
                  onPressed: () {
                    ref.read(feedControllerProvider.notifier).toggleLike(widget.post.id);
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.mode_comment_outlined),
                  onPressed: _openComments,
                ),
                IconButton(
                  icon: const Icon(Icons.send_outlined),
                  onPressed: () {
                    Share.share('Check out this post by ${widget.post.creatorUsername} on VibeNet! ${widget.post.caption}');
                  },
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.bookmark_border_rounded),
                  onPressed: () {
                    // Save post trigger
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Saved to your collection.')),
                    );
                  },
                ),
              ],
            ),
          ),

          // Likes counter
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14.0),
            child: Text(
              '${widget.post.likes.length} likes',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
          ),

          // Caption layout
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 6.0),
            child: RichText(
              maxLines: _isCaptionExpanded ? null : 2,
              overflow: _isCaptionExpanded ? TextOverflow.visible : TextOverflow.ellipsis,
              text: TextSpan(
                style: TextStyle(color: isDark ? Colors.white.withOpacity(0.87) : Colors.black87, fontSize: 13),
                children: [
                  TextSpan(
                    text: '${widget.post.creatorUsername} ',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  TextSpan(text: widget.post.caption),
                ],
              ),
            ),
          ),
          if (widget.post.caption.length > 80)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14.0),
              child: GestureDetector(
                onTap: () => setState(() => _isCaptionExpanded = !_isCaptionExpanded),
                child: Text(
                  _isCaptionExpanded ? 'less' : 'more',
                  style: const TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
            ),

          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _buildMediaWidget(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    switch (widget.post.type) {
      case PostType.carousel:
        return SizedBox(
          height: width * 1.0,
          child: Stack(
            children: [
              PageView.builder(
                itemCount: widget.post.mediaUrls.length,
                onPageChanged: (idx) => setState(() => _carouselIndex = idx),
                itemBuilder: (context, idx) {
                  return Image.network(widget.post.mediaUrls[idx], fit: BoxFit.cover);
                },
              ),
              // Pager Dot indicator overlay
              Positioned(
                bottom: 12,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(widget.post.mediaUrls.length, (index) {
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      height: 6,
                      width: _carouselIndex == index ? 14 : 6,
                      decoration: BoxDecoration(
                        color: _carouselIndex == index ? Colors.white : Colors.white54,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),
        );

      case PostType.video:
        return AspectRatio(
          aspectRatio: 4 / 5,
          child: Container(
            color: Colors.black,
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (_videoController != null && _isVideoInitialized)
                  VideoPlayer(_videoController!)
                else
                  const Center(child: CircularProgressIndicator()),
                
                // Overlay Play indicator if paused
                if (_videoController != null && !_videoController!.value.isPlaying)
                  IconButton(
                    icon: const Icon(Icons.play_arrow_rounded, size: 50, color: Colors.white54),
                    onPressed: () {
                      setState(() {
                        _videoController!.play();
                      });
                    },
                  )
                else if (_videoController != null)
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _videoController!.pause();
                      });
                    },
                    child: Container(color: Colors.transparent),
                  ),
              ],
            ),
          ),
        );

      case PostType.audio:
        return _buildAudioCardWidget();

      default:
        // Single Image post
        return AspectRatio(
          aspectRatio: 1.0,
          child: Image.network(
            widget.post.mediaUrls.isNotEmpty 
                ? widget.post.mediaUrls.first 
                : 'https://images.unsplash.com/photo-1550684848-fac1c5b4e853?w=600&q=80',
            fit: BoxFit.cover,
          ),
        );
    }
  }

  Widget _buildAudioCardWidget() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      height: 220,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark 
              ? [const Color(0xFF1F1F2E), const Color(0xFF14141F)]
              : [const Color(0xFFE2E2F0), const Color(0xFFF1F1F7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Consumer(
        builder: (context, ref, child) {
          final playbackState = ref.watch(audioPlaybackControllerProvider);
          final isPlayingThis = playbackState.isPlaying && playbackState.currentAudio?['url'] == widget.post.audioUrl;
          final progress = isPlayingThis && playbackState.duration.inMilliseconds > 0
              ? playbackState.position.inMilliseconds / playbackState.duration.inMilliseconds
              : 0.0;

          return Stack(
            children: [
              // Cover thumbnail circle (parallax glow design)
              Positioned(
                top: 24,
                left: 20,
                child: Container(
                  height: 100,
                  width: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
                        blurRadius: 20,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(50),
                    child: Image.network(
                      widget.post.mediaUrls.isNotEmpty
                          ? widget.post.mediaUrls.first
                          : 'https://images.unsplash.com/photo-1511671782779-c97d3d27a1d4?w=400&q=80',
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),

              // Title tags and duration label
              Positioned(
                top: 36,
                left: 140,
                right: 20,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.post.caption.split('#').first.trim(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '@${widget.post.creatorUsername}',
                      style: const TextStyle(color: Colors.grey, fontSize: 13),
                    ),
                  ],
                ),
              ),

              // Responsive Audio waveform visual bars (Interactive Tapping to Seek)
              Positioned(
                bottom: 80,
                left: 20,
                right: 20,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTapDown: (details) {
                        final width = constraints.maxWidth;
                        final tapX = details.localPosition.dx;
                        final ratio = (tapX / width).clamp(0.0, 1.0);
                        
                        if (widget.post.audioUrl != null) {
                          final targetMs = (widget.post.audioDurationSeconds * 1000 * ratio).toInt();
                          
                          if (isPlayingThis) {
                            ref.read(audioPlaybackControllerProvider.notifier).seek(Duration(milliseconds: targetMs));
                          } else {
                            ref.read(audioPlaybackControllerProvider.notifier).play(
                              widget.post.audioUrl!,
                              title: widget.post.caption.split('#').first.trim(),
                              subtitle: '@${widget.post.creatorUsername}',
                              coverUrl: widget.post.mediaUrls.isNotEmpty ? widget.post.mediaUrls.first : 'https://images.unsplash.com/photo-1511671782779-c97d3d27a1d4?w=400&q=80',
                            ).then((_) {
                              Future.delayed(const Duration(milliseconds: 100), () {
                                ref.read(audioPlaybackControllerProvider.notifier).seek(Duration(milliseconds: targetMs));
                              });
                            });
                          }
                        }
                      },
                      child: SizedBox(
                        height: 40,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: List.generate(widget.post.audioWaveform.length, (index) {
                            final val = widget.post.audioWaveform[index];
                            final limitIdx = (widget.post.audioWaveform.length * progress).toInt();
                            final activeBar = isPlayingThis && index <= limitIdx;

                            return Expanded(
                              child: Container(
                                margin: const EdgeInsets.symmetric(horizontal: 1.5),
                                height: 40 * val,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(2),
                                  color: activeBar 
                                      ? Theme.of(context).colorScheme.primary 
                                      : (isDark ? Colors.white24 : Colors.black12),
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                    );
                  }
                ),
              ),

              // Control Actions (Play / Pause button)
              Positioned(
                bottom: 12,
                left: 20,
                right: 20,
                child: Row(
                  children: [
                    IconButton(
                      icon: Icon(
                        isPlayingThis ? Icons.pause_circle_filled_rounded : Icons.play_circle_fill_rounded,
                        size: 48,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      onPressed: () {
                        if (isPlayingThis) {
                          ref.read(audioPlaybackControllerProvider.notifier).pause();
                        } else {
                          ref.read(audioPlaybackControllerProvider.notifier).play(
                                widget.post.audioUrl!,
                                title: widget.post.caption.split('#').first.trim(),
                                subtitle: '@${widget.post.creatorUsername}',
                                coverUrl: widget.post.mediaUrls.first,
                              );
                        }
                      },
                    ),
                    const SizedBox(width: 12),
                    Text(
                      isPlayingThis
                          ? _formatDuration(playbackState.position)
                          : _formatDuration(Duration(seconds: widget.post.audioDurationSeconds)),
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                    const Spacer(),
                    const Icon(Icons.music_note_rounded, size: 16, color: Colors.grey),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }

  void _showPostOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.visibility_off_rounded),
                title: const Text('Hide Post'),
                onTap: () {
                  ref.read(feedControllerProvider.notifier).hidePost(widget.post.id);
                  context.pop();
                },
              ),
              ListTile(
                leading: const Icon(Icons.report_problem_rounded, color: Colors.red),
                title: const Text('Report Content', style: TextStyle(color: Colors.red)),
                onTap: () {
                  ref.read(postRepositoryProvider).reportPost(widget.post.id, 'current_user', 'inappropriate');
                  context.pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Thank you, this post has been reported for moderation review.')),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

// Custom widget for premium flying hearts explosion
class HeartExplosionOverlay extends StatelessWidget {
  const HeartExplosionOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Main central heart scaling up and fading
        Icon(
          Icons.favorite_rounded,
          size: 110,
          color: Colors.white.withOpacity(0.9),
        )
            .animate()
            .scale(duration: 350.ms, curve: Curves.easeOutBack)
            .fadeOut(delay: 250.ms, duration: 200.ms),
        
        // Particle 1 (Top Left)
        Icon(Icons.favorite_rounded, size: 28, color: const Color(0xFFF43F5E).withOpacity(0.95))
            .animate()
            .slide(begin: Offset.zero, end: const Offset(-2.0, -2.0), duration: 450.ms, curve: Curves.easeOutCubic)
            .scale(begin: const Offset(0.2, 0.2), end: const Offset(1.0, 1.0), duration: 200.ms)
            .fadeOut(delay: 200.ms, duration: 250.ms),
        
        // Particle 2 (Top Right)
        Icon(Icons.favorite_rounded, size: 24, color: const Color(0xFFEC4899).withOpacity(0.95))
            .animate()
            .slide(begin: Offset.zero, end: const Offset(2.0, -2.5), duration: 450.ms, curve: Curves.easeOutCubic)
            .scale(begin: const Offset(0.2, 0.2), end: const Offset(1.0, 1.0), duration: 200.ms)
            .fadeOut(delay: 200.ms, duration: 250.ms),
        
        // Particle 3 (Bottom Left)
        Icon(Icons.favorite_rounded, size: 20, color: const Color(0xFF8B5CF6).withOpacity(0.95))
            .animate()
            .slide(begin: Offset.zero, end: const Offset(-2.5, 1.5), duration: 450.ms, curve: Curves.easeOutCubic)
            .scale(begin: const Offset(0.2, 0.2), end: const Offset(1.0, 1.0), duration: 200.ms)
            .fadeOut(delay: 200.ms, duration: 250.ms),
        
        // Particle 4 (Bottom Right)
        Icon(Icons.favorite_rounded, size: 26, color: const Color(0xFFEC4899).withOpacity(0.95))
            .animate()
            .slide(begin: Offset.zero, end: const Offset(2.2, 1.8), duration: 450.ms, curve: Curves.easeOutCubic)
            .scale(begin: const Offset(0.2, 0.2), end: const Offset(1.0, 1.0), duration: 200.ms)
            .fadeOut(delay: 200.ms, duration: 250.ms),
        
        // Particle 5 (Direct Top)
        Icon(Icons.favorite_rounded, size: 22, color: Colors.white.withOpacity(0.95))
            .animate()
            .slide(begin: Offset.zero, end: const Offset(0.0, -3.2), duration: 450.ms, curve: Curves.easeOutCubic)
            .scale(begin: const Offset(0.2, 0.2), end: const Offset(1.0, 1.0), duration: 200.ms)
            .fadeOut(delay: 200.ms, duration: 250.ms),
      ],
    );
  }
}
