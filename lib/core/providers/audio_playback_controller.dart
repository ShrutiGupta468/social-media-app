import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/audio_player_service.dart';
import 'repository_provider.dart';

class AudioPlaybackState {
  final bool isPlaying;
  final Duration position;
  final Duration duration;
  final Map<String, dynamic>? currentAudio;

  const AudioPlaybackState({
    this.isPlaying = false,
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.currentAudio,
  });

  AudioPlaybackState copyWith({
    bool? isPlaying,
    Duration? position,
    Duration? duration,
    Map<String, dynamic>? currentAudio,
  }) {
    return AudioPlaybackState(
      isPlaying: isPlaying ?? this.isPlaying,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      currentAudio: currentAudio ?? this.currentAudio,
    );
  }
}

class AudioPlaybackController extends StateNotifier<AudioPlaybackState> {
  final AudioPlayerService _service;
  StreamSubscription? _playingSub;
  StreamSubscription? _positionSub;
  StreamSubscription? _durationSub;
  StreamSubscription? _audioSub;

  AudioPlaybackController(this._service) : super(const AudioPlaybackState()) {
    _init();
  }

  void _init() {
    _playingSub = _service.playingStream.listen((playing) {
      state = state.copyWith(isPlaying: playing);
    });

    _positionSub = _service.positionStream.listen((pos) {
      state = state.copyWith(position: pos);
    });

    _durationSub = _service.durationStream.listen((dur) {
      state = state.copyWith(duration: dur);
    });

    _audioSub = _service.currentAudioStream.listen((audio) {
      state = state.copyWith(currentAudio: audio);
    });
  }

  Future<void> play(String url, {required String title, required String subtitle, required String coverUrl}) async {
    await _service.playUrl(url, title: title, subtitle: subtitle, coverUrl: coverUrl);
  }

  Future<void> pause() async {
    await _service.pause();
  }

  Future<void> seek(Duration position) async {
    await _service.seek(position);
  }

  Future<void> stop() async {
    await _service.stop();
  }

  @override
  void dispose() {
    _playingSub?.cancel();
    _positionSub?.cancel();
    _durationSub?.cancel();
    _audioSub?.cancel();
    super.dispose();
  }
}

final audioPlaybackControllerProvider =
    StateNotifierProvider<AudioPlaybackController, AudioPlaybackState>((ref) {
  final service = ref.read(audioPlayerServiceProvider);
  return AudioPlaybackController(service);
});
