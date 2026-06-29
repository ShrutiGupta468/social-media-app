import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_styles.dart';

class StoryViewerScreen extends StatefulWidget {
  final List<dynamic> stories;
  final int initialIndex;

  const StoryViewerScreen({
    required this.stories,
    required this.initialIndex,
    super.key,
  });

  @override
  State<StoryViewerScreen> createState() => _StoryViewerScreenState();
}

class _StoryViewerScreenState extends State<StoryViewerScreen> with SingleTickerProviderStateMixin {
  late int _currentStoryIndex;
  late AnimationController _progressController;
  Timer? _autoPlayTimer;
  final _replyController = TextEditingController();
  final List<String> _flyingEmojis = [];

  @override
  void initState() {
    super.initState();
    _currentStoryIndex = widget.initialIndex;
    _progressController = AnimationController(vsync: this);
    _startStory();
  }

  void _pauseStory() {
    _progressController.stop();
    _autoPlayTimer?.cancel();
  }

  void _resumeStory() {
    final remainingDuration = const Duration(seconds: 5) * (1.0 - _progressController.value);
    _progressController.forward();
    _autoPlayTimer?.cancel();
    _autoPlayTimer = Timer(remainingDuration, () {
      _nextStory();
    });
  }

  void _sendEmojiReaction(String emoji) {
    setState(() {
      _flyingEmojis.add(emoji);
    });

    Timer(const Duration(milliseconds: 1200), () {
      if (mounted) {
        setState(() {
          _flyingEmojis.removeAt(0);
        });
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Sent reaction: $emoji'),
        duration: const Duration(milliseconds: 800),
      ),
    );
  }

  void _startStory() {
    _progressController.reset();
    _progressController.duration = const Duration(seconds: 5);
    _progressController.forward();

    _autoPlayTimer?.cancel();
    _autoPlayTimer = Timer(const Duration(seconds: 5), () {
      _nextStory();
    });

    _progressController.addListener(() {
      if (mounted) setState(() {});
    });
  }

  void _nextStory() {
    if (_currentStoryIndex < widget.stories.length - 1) {
      setState(() {
        _currentStoryIndex++;
      });
      _startStory();
    } else {
      context.pop();
    }
  }

  void _prevStory() {
    if (_currentStoryIndex > 0) {
      setState(() {
        _currentStoryIndex--;
      });
      _startStory();
    }
  }

  @override
  void dispose() {
    _progressController.dispose();
    _autoPlayTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.stories.isEmpty || _currentStoryIndex >= widget.stories.length) {
      return const Scaffold(body: Center(child: Text('No active stories')));
    }

    final story = widget.stories[_currentStoryIndex];
    final mediaUrl = story.mediaUrl;
    final username = story.creatorUsername;
    final avatar = story.creatorAvatarUrl;

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            // 1. Fullscreen media content
            Positioned.fill(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppStyles.radiusMD),
                child: Image.network(
                  mediaUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const Center(
                    child: Icon(Icons.broken_image_rounded, color: Colors.white, size: 50),
                  ),
                ),
              ),
            ),

            // Tap actions zones: Left (back), Right (next), holding pauses
            Positioned.fill(
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: _prevStory,
                      onLongPress: _pauseStory,
                      onLongPressUp: _resumeStory,
                      onLongPressCancel: _resumeStory,
                      child: Container(color: Colors.transparent),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: _nextStory,
                      onLongPress: _pauseStory,
                      onLongPressUp: _resumeStory,
                      onLongPressCancel: _resumeStory,
                      child: Container(color: Colors.transparent),
                    ),
                  ),
                ],
              ),
            ),

            // 2. Stories Top Segment progress lines indicator
            Positioned(
              top: 12,
              left: 12,
              right: 12,
              child: Column(
                children: [
                  Row(
                    children: List.generate(widget.stories.length, (idx) {
                      double val = 0.0;
                      if (idx < _currentStoryIndex) {
                        val = 1.0;
                      } else if (idx == _currentStoryIndex) {
                        val = _progressController.value;
                      }
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(2),
                            child: LinearProgressIndicator(
                              value: val,
                              minHeight: 3,
                              backgroundColor: Colors.white24,
                              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 12),

                  // User Info header
                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.network(avatar, height: 32, width: 32, fit: BoxFit.cover),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        username,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        '12h',
                        style: TextStyle(color: Colors.white60, fontSize: 11),
                      ),
                      const Spacer(),
                      IconButton(
                        icon: const Icon(Icons.close_rounded, color: Colors.white),
                        onPressed: () => context.pop(),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // 3. Bottom Reply bar
            Positioned(
              left: 16,
              right: 16,
              bottom: 24,
              child: Row(
                children: [
                  Expanded(
                    child: AppStyles.glassCard(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      radius: AppStyles.radiusLG,
                      child: TextField(
                        controller: _replyController,
                        style: const TextStyle(color: Colors.white, fontSize: 14),
                        decoration: const InputDecoration(
                          hintText: 'Send message...',
                          hintStyle: TextStyle(color: Colors.white60),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.white10),
                    child: IconButton(
                      icon: const Icon(Icons.send_rounded, color: Colors.white),
                      onPressed: () {
                        // Send reply animation / notification mock
                        _replyController.clear();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Story reply sent.')),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),

            // Flying emojis animation layer
            ..._flyingEmojis.map((emoji) {
              return Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 140),
                  child: Text(
                    emoji,
                    style: const TextStyle(fontSize: 52),
                  )
                      .animate()
                      .slideY(begin: 0.0, end: -4.5, duration: 1100.ms, curve: Curves.easeOutQuad)
                      .scale(begin: const Offset(0.5, 0.5), end: const Offset(1.5, 1.5), duration: 800.ms)
                      .fadeOut(delay: 700.ms, duration: 400.ms),
                ),
              );
            }),

            // Emoji reactions quick-tray
            Positioned(
              left: 16,
              right: 16,
              bottom: 84,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: ['🔥', '❤️', '😂', '😮', '😢', '👏'].map((emoji) {
                  return GestureDetector(
                    onTap: () => _sendEmojiReaction(emoji),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.black.withOpacity(0.4),
                        border: Border.all(color: Colors.white.withOpacity(0.12)),
                      ),
                      child: Text(
                        emoji,
                        style: const TextStyle(fontSize: 22),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
