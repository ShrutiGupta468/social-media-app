import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/audio_playback_controller.dart';
import '../../../../core/theme/app_styles.dart';

class GlobalMiniPlayer extends ConsumerWidget {
  const GlobalMiniPlayer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(audioPlaybackControllerProvider);
    final audio = state.currentAudio;

    if (audio == null) return const SizedBox.shrink();

    final title = audio['title'] ?? 'Unknown Title';
    final subtitle = audio['subtitle'] ?? 'Unknown Artist';
    final coverUrl = audio['coverUrl'] ?? '';
    final progress = state.duration.inMilliseconds > 0
        ? state.position.inMilliseconds / state.duration.inMilliseconds
        : 0.0;

    return Dismissible(
      key: const Key('global_mini_player'),
      direction: DismissDirection.down,
      onDismissed: (_) => ref.read(audioPlaybackControllerProvider.notifier).stop(),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: AppStyles.glassCard(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          radius: AppStyles.radiusSM,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  // Album cover artwork
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppStyles.radiusXS),
                    child: coverUrl.isNotEmpty
                        ? Image.network(coverUrl, height: 40, width: 40, fit: BoxFit.cover)
                        : Container(color: Colors.grey, height: 40, width: 40),
                  ),
                  const SizedBox(width: 12),
                  // Title / subtitle info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 11, color: Colors.white54),
                        ),
                      ],
                    ),
                  ),
                  // Play/Pause action button
                  IconButton(
                    icon: Icon(
                      state.isPlaying ? Icons.pause_circle_filled_rounded : Icons.play_circle_fill_rounded,
                      size: 32,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    onPressed: () {
                      if (state.isPlaying) {
                        ref.read(audioPlaybackControllerProvider.notifier).pause();
                      } else {
                        ref.read(audioPlaybackControllerProvider.notifier).play(
                              audio['url'],
                              title: title,
                              subtitle: subtitle,
                              coverUrl: coverUrl,
                            );
                      }
                    },
                  ),
                  // Stop action button
                  IconButton(
                    icon: const Icon(Icons.close_rounded, size: 20, color: Colors.white60),
                    onPressed: () => ref.read(audioPlaybackControllerProvider.notifier).stop(),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              // Thin progress bar line
              ClipRRect(
                borderRadius: BorderRadius.circular(1),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 2.5,
                  backgroundColor: Colors.white10,
                  valueColor: AlwaysStoppedAnimation<Color>(Theme.of(context).colorScheme.primary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
