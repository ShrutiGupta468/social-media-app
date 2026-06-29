import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:video_player/video_player.dart';
import '../../../post/presentation/controllers/feed_controller.dart';
import '../../../post/presentation/widgets/comments_bottom_sheet.dart';
import '../../../../core/theme/app_styles.dart';

class ReelsScreen extends ConsumerStatefulWidget {
  const ReelsScreen({super.key});

  @override
  ConsumerState<ReelsScreen> createState() => _ReelsScreenState();
}

class _ReelsScreenState extends ConsumerState<ReelsScreen> {
  final PageController _pageController = PageController();
  int _currentPageIndex = 0;

  @override
  Widget build(BuildContext context) {
    final reelsState = ref.watch(reelsControllerProvider);

    return Scaffold(
      backgroundColor: Colors.black,
      body: reelsState.when(
        data: (reels) {
          if (reels.isEmpty) {
            return const Center(child: Text('No reels active right now.', style: TextStyle(color: Colors.white)));
          }
          return PageView.builder(
            controller: _pageController,
            scrollDirection: Axis.vertical,
            itemCount: reels.length,
            onPageChanged: (idx) {
              setState(() {
                _currentPageIndex = idx;
              });
            },
            itemBuilder: (context, idx) {
              final reel = reels[idx];
              final isCurrent = idx == _currentPageIndex;
              return ReelPlayerItem(
                videoUrl: reel.mediaUrls.first,
                caption: reel.caption,
                creatorUsername: reel.creatorUsername,
                creatorAvatar: reel.creatorAvatarUrl,
                likesCount: reel.likes.length,
                commentsCount: reel.commentsCount,
                postId: reel.id,
                isCurrent: isCurrent,
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator(color: Colors.white)),
        error: (err, _) => Center(child: Text('Error loading Reels: $err', style: const TextStyle(color: Colors.white))),
      ),
    );
  }
}

class ReelPlayerItem extends StatefulWidget {
  final String videoUrl;
  final String caption;
  final String creatorUsername;
  final String creatorAvatar;
  final int likesCount;
  final int commentsCount;
  final String postId;
  final bool isCurrent;

  const ReelPlayerItem({
    required this.videoUrl,
    required this.caption,
    required this.creatorUsername,
    required this.creatorAvatar,
    required this.likesCount,
    required this.commentsCount,
    required this.postId,
    required this.isCurrent,
    super.key,
  });

  @override
  State<ReelPlayerItem> createState() => _ReelPlayerItemState();
}

class _ReelPlayerItemState extends State<ReelPlayerItem> {
  VideoPlayerController? _controller;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _initController();
  }

  void _initController() async {
    _controller = VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl));
    try {
      await _controller!.initialize();
      await _controller!.setLooping(true);
      if (mounted) {
        setState(() {
          _isInitialized = true;
        });
        if (widget.isCurrent) {
          _controller!.play();
        }
      }
    } catch (e) {
      debugPrint("Error loading reel video: $e");
    }
  }

  @override
  void didUpdateWidget(covariant ReelPlayerItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_controller != null && _isInitialized) {
      if (widget.isCurrent) {
        _controller!.play();
      } else {
        _controller!.pause();
      }
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  void _openReelComments() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => CommentsBottomSheet(postId: widget.postId),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // 1. Vertical Fullscreen Video Player
        if (_controller != null && _isInitialized)
          GestureDetector(
            onTap: () {
              setState(() {
                if (_controller!.value.isPlaying) {
                  _controller!.pause();
                } else {
                  _controller!.play();
                }
              });
            },
            child: SizedBox.expand(
              child: FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(
                  width: _controller!.value.size.width,
                  height: _controller!.value.size.height,
                  child: VideoPlayer(_controller!),
                ),
              ),
            ),
          )
        else
          const Center(child: CircularProgressIndicator(color: Colors.white24)),

        // Dark dim gradient overlay
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.black54, Colors.transparent, Colors.transparent, Colors.black54],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),

        // 2. Right Side Activity Actions panel (likes, comment details)
        Positioned(
          bottom: 100,
          right: 12,
          child: Column(
            children: [
              _buildActionButton(Icons.favorite_rounded, '${widget.likesCount}'),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: _openReelComments,
                child: _buildActionButton(Icons.mode_comment_rounded, '${widget.commentsCount}'),
              ),
              const SizedBox(height: 16),
              _buildActionButton(Icons.send_rounded, 'Share'),
              const SizedBox(height: 16),
              _buildActionButton(Icons.bookmark_rounded, 'Save'),
            ],
          ),
        ),

        // 3. User Details Profile bottom overlay
        Positioned(
          bottom: 24,
          left: 16,
          right: 80,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: Image.network(widget.creatorAvatar, height: 36, width: 36, fit: BoxFit.cover),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    widget.creatorUsername,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  const SizedBox(width: 12),
                  // Custom Follow Button design
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.white54),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'Follow',
                      style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Caption details
              Text(
                widget.caption,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white, fontSize: 13, height: 1.3),
              ),
              const SizedBox(height: 8),
              // Music scroll tag line
              const Row(
                children: [
                  Icon(Icons.music_note_rounded, color: Colors.white54, size: 14),
                  SizedBox(width: 6),
                  Text(
                    'Original Audio track • marcus_beats',
                    style: TextStyle(color: Colors.white70, fontSize: 11),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton(IconData icon, String label) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white12,
          ),
          child: Icon(icon, color: Colors.white, size: 24),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }
}
