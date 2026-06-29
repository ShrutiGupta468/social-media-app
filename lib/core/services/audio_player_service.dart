import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

class AudioPlayerService {
  final AudioPlayer _player = AudioPlayer();
  
  // Stream Controllers for notifying UI elements
  final _playingController = StreamController<bool>.broadcast();
  final _positionController = StreamController<Duration>.broadcast();
  final _durationController = StreamController<Duration>.broadcast();
  final _currentAudioController = StreamController<Map<String, dynamic>?>.broadcast();

  Map<String, dynamic>? _currentAudio;
  StreamSubscription? _posSub;
  StreamSubscription? _durSub;
  StreamSubscription? _playSub;

  AudioPlayerService() {
    _init();
  }

  void _init() {
    _playSub = _player.playingStream.listen((playing) {
      _playingController.add(playing);
    });

    _posSub = _player.positionStream.listen((pos) {
      _positionController.add(pos);
    });

    _durSub = _player.durationStream.listen((dur) {
      if (dur != null) {
        _durationController.add(dur);
      }
    });
  }

  // Stream Getters
  Stream<bool> get playingStream => _playingController.stream;
  Stream<Duration> get positionStream => _positionController.stream;
  Stream<Duration> get durationStream => _durationController.stream;
  Stream<Map<String, dynamic>?> get currentAudioStream => _currentAudioController.stream;

  Map<String, dynamic>? get currentAudio => _currentAudio;
  bool get isPlaying => _player.playing;

  Future<void> playUrl(String url, {required String title, required String subtitle, required String coverUrl}) async {
    try {
      if (_currentAudio?['url'] == url) {
        await _player.play();
        return;
      }

      _currentAudio = {
        'url': url,
        'title': title,
        'subtitle': subtitle,
        'coverUrl': coverUrl,
      };
      _currentAudioController.add(_currentAudio);

      await _player.setUrl(url);
      await _player.play();
    } catch (e) {
      debugPrint("Error streaming audio: $e");
    }
  }

  Future<void> pause() async {
    await _player.pause();
  }

  Future<void> stop() async {
    await _player.stop();
    _currentAudio = null;
    _currentAudioController.add(null);
  }

  Future<void> seek(Duration position) async {
    await _player.seek(position);
  }

  void dispose() {
    _playSub?.cancel();
    _posSub?.cancel();
    _durSub?.cancel();
    _player.dispose();
    _playingController.close();
    _positionController.close();
    _durationController.close();
    _currentAudioController.close();
  }
}
