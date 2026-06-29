import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../post/domain/entities/post_entity.dart';
import '../../../post/presentation/controllers/feed_controller.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../../core/providers/repository_provider.dart';
import '../../../../core/theme/app_styles.dart';

class CreatePostScreen extends ConsumerStatefulWidget {
  const CreatePostScreen({super.key});

  @override
  ConsumerState<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends ConsumerState<CreatePostScreen> {
  PostType _selectedType = PostType.image;
  final _captionController = TextEditingController();
  final _locationController = TextEditingController();
  final _hashtagController = TextEditingController();

  // Media picking simulation
  String? _pickedFilePath;
  bool _isUploading = false;
  double _uploadProgress = 0.0;

  // Sound recording simulation variables
  bool _isRecording = false;
  int _recordSeconds = 0;
  Timer? _recordTimer;
  List<double> _mockWaveform = [];

  void _onPickMedia() async {
    final mediaService = ref.read(mediaServiceProvider);
    String? path;

    if (_selectedType == PostType.image) {
      // Pick Image
      final selected = await mediaService.pickImage(Theme.of(context).platform == TargetPlatform.android || Theme.of(context).platform == TargetPlatform.iOS
          ? const ImageSourceDialog().source // dummy or dialog. Fallback simple gallery pick:
          : Map.from({}).containsKey('camera') ? ImageSource.camera : ImageSource.gallery
      );
      if (selected != null) {
        path = await mediaService.cropImage(selected);
      }
    } else if (_selectedType == PostType.video) {
      // Pick Video
      path = await mediaService.pickVideo();
      if (path != null) {
        path = await mediaService.compressVideo(path);
      }
    }

    if (path != null) {
      setState(() {
        _pickedFilePath = path;
      });
    }
  }

  void _startRecording() {
    setState(() {
      _isRecording = true;
      _recordSeconds = 0;
      _mockWaveform = [];
    });
    _recordTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _recordSeconds++;
        _mockWaveform.add(Random().nextDouble() * 0.8 + 0.2);
      });
    });
  }

  void _stopRecording() {
    _recordTimer?.cancel();
    setState(() {
      _isRecording = false;
      _pickedFilePath = "mock_audio_record_${DateTime.now().millisecondsSinceEpoch}.mp3";
    });
  }

  void _onSharePost() async {
    final me = ref.read(authControllerProvider).value;
    if (me == null) return;

    if (_pickedFilePath == null && _selectedType != PostType.audio) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select an image/video or record audio first.')),
      );
      return;
    }

    setState(() {
      _isUploading = true;
      _uploadProgress = 0.0;
    });

    // Simulate progress ticks
    Timer.periodic(const Duration(milliseconds: 200), (timer) async {
      setState(() {
        _uploadProgress += 0.1;
      });

      if (_uploadProgress >= 1.0) {
        timer.cancel();

        // 1. Build Post entity
        final post = PostEntity(
          id: '',
          creatorId: me.id,
          creatorUsername: me.username,
          creatorAvatarUrl: me.avatarUrl,
          caption: _captionController.text.trim(),
          mediaUrls: _selectedType == PostType.audio
              ? ['https://images.unsplash.com/photo-1511671782779-c97d3d27a1d4?w=400&q=80']
              : [_pickedFilePath!],
          type: _selectedType,
          audioUrl: _selectedType == PostType.audio
              ? 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-2.mp3'
              : null,
          audioDurationSeconds: _recordSeconds > 0 ? _recordSeconds : 180,
          audioWaveform: _mockWaveform,
          likes: const [],
          location: _locationController.text.isEmpty ? null : _locationController.text,
          hashtags: _hashtagController.text.split(' ').where((x) => x.startsWith('#')).toList(),
          createdAt: DateTime.now(),
        );

        // 2. Upload and save post
        final savedPost = await ref.read(postRepositoryProvider).createPost(
              post,
              localMediaPaths: _selectedType == PostType.audio ? null : [_pickedFilePath!],
              localAudioPath: _selectedType == PostType.audio ? _pickedFilePath : null,
            );

        // 3. Update active Feed list
        ref.read(feedControllerProvider.notifier).addNewPost(savedPost);

        if (mounted) {
          setState(() => _isUploading = false);
          context.go('/feed');
        }
      }
    });
  }

  @override
  void dispose() {
    _recordTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Post', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          TextButton(
            onPressed: _isUploading ? null : _onSharePost,
            child: const Text('Share', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
      body: _isUploading ? _buildUploadProgressView() : _buildComposerForm(isDark),
    );
  }

  Widget _buildUploadProgressView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            value: _uploadProgress,
            strokeWidth: 6,
          ),
          const SizedBox(height: 24),
          Text(
            'Uploading Media... ${( _uploadProgress * 100).toInt()}%',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildComposerForm(bool isDark) {
    return SingleChildScrollView(
      padding: AppStyles.paddingMD,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Post type selector segmented bar
          Row(
            children: [
              _buildSegmentButton(PostType.image, 'Photo', Icons.photo_outlined),
              _buildSegmentButton(PostType.video, 'Reel', Icons.play_circle_outline_rounded),
              _buildSegmentButton(PostType.audio, 'Audio', Icons.mic_none_rounded),
            ],
          ),
          const SizedBox(height: 24),

          // Picked file review area
          if (_selectedType == PostType.audio)
            _buildAudioRecorderSection(isDark)
          else
            _buildMediaPickerSection(isDark),

          const SizedBox(height: 24),

          // Caption compose box
          TextField(
            controller: _captionController,
            maxLines: 4,
            decoration: InputDecoration(
              hintText: 'Write a caption...',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppStyles.radiusMD)),
            ),
          ),
          const SizedBox(height: 16),

          // Hashtag tagging
          TextField(
            controller: _hashtagController,
            decoration: InputDecoration(
              labelText: 'Tags (e.g. #vibe #music)',
              prefixIcon: const Icon(Icons.tag_rounded),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppStyles.radiusMD)),
            ),
          ),
          const SizedBox(height: 16),

          // Location Tagging
          TextField(
            controller: _locationController,
            decoration: InputDecoration(
              labelText: 'Location Tag',
              prefixIcon: const Icon(Icons.location_on_outlined),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppStyles.radiusMD)),
            ),
          ),
          const SizedBox(height: 80), // bottom safe cushion
        ],
      ),
    );
  }

  Widget _buildSegmentButton(PostType type, String label, IconData icon) {
    final active = _selectedType == type;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() {
          _selectedType = type;
          _pickedFilePath = null;
        }),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: active ? Theme.of(context).colorScheme.primary.withOpacity(0.1) : Colors.transparent,
            borderRadius: BorderRadius.circular(AppStyles.radiusMD),
            border: active ? Border.all(color: Theme.of(context).colorScheme.primary) : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: active ? Theme.of(context).colorScheme.primary : Colors.grey, size: 18),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  color: active ? Theme.of(context).colorScheme.primary : Colors.grey,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMediaPickerSection(bool isDark) {
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: GestureDetector(
        onTap: _onPickMedia,
        child: Container(
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1C1C24) : Colors.grey[200],
            borderRadius: BorderRadius.circular(AppStyles.radiusMD),
            border: Border.all(color: isDark ? Colors.white10 : Colors.black12),
          ),
          child: _pickedFilePath != null
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(AppStyles.radiusMD),
                  child: _selectedType == PostType.image
                      ? Image.network(_pickedFilePath!, fit: BoxFit.cover)
                      : const Center(
                          child: Icon(Icons.video_collection_rounded, size: 50, color: Colors.grey),
                        ),
                )
              : Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _selectedType == PostType.image ? Icons.photo_library_rounded : Icons.video_library_rounded,
                        size: 40,
                        color: Colors.grey,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Tap to pick file from device',
                        style: TextStyle(color: Colors.grey, fontSize: 13),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }

  Widget _buildAudioRecorderSection(bool isDark) {
    return Container(
      padding: AppStyles.paddingMD,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1C1C24) : Colors.grey[100],
        borderRadius: BorderRadius.circular(AppStyles.radiusMD),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.fiber_manual_record_rounded,
                color: _isRecording ? Colors.red : Colors.grey,
                size: 24,
              ),
              const SizedBox(width: 8),
              Text(
                '00:${_recordSeconds.toString().padLeft(2, '0')}',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 20),
          
          // Sound waveform visual simulator
          if (_mockWaveform.isNotEmpty)
            SizedBox(
              height: 40,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: _mockWaveform.map((val) {
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    width: 3,
                    height: 40 * val,
                    color: Theme.of(context).colorScheme.primary,
                  );
                }).toList(),
              ),
            ),
          
          const SizedBox(height: 20),

          // Control trigger buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (!_isRecording && _pickedFilePath == null)
                IconButton.filled(
                  iconSize: 40,
                  icon: const Icon(Icons.mic_rounded),
                  onPressed: _startRecording,
                ),
              if (_isRecording)
                IconButton.filled(
                  iconSize: 40,
                  style: IconButton.styleFrom(backgroundColor: Colors.red),
                  icon: const Icon(Icons.stop_rounded),
                  onPressed: _stopRecording,
                ),
              if (!_isRecording && _pickedFilePath != null) ...[
                const Icon(Icons.check_circle_rounded, color: Colors.green, size: 40),
                const SizedBox(width: 12),
                TextButton(
                  onPressed: () => setState(() => _pickedFilePath = null),
                  child: const Text('Record Again'),
                )
              ]
            ],
          ),
        ],
      ),
    );
  }
}

class ImageSourceDialog extends StatelessWidget {
  const ImageSourceDialog({super.key});
  ImageSource get source => ImageSource.gallery;
  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
