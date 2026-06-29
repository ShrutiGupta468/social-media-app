import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../config/app_config.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/data/repositories/mock_auth_repository.dart';
import '../../features/auth/data/repositories/firebase_auth_repository.dart';
import '../../features/post/domain/repositories/post_repository.dart';
import '../../features/post/data/repositories/mock_post_repository.dart';
import '../../features/post/data/repositories/firebase_post_repository.dart';
import '../../features/chat/domain/repositories/chat_repository.dart';
import '../../features/chat/data/repositories/mock_chat_repository.dart';
import '../../features/chat/data/repositories/firebase_chat_repository.dart';
import '../services/media_service.dart';
import '../services/audio_player_service.dart';

// Media & Audio Playback singletons
final mediaServiceProvider = Provider<MediaService>((ref) {
  return MediaService();
});

final audioPlayerServiceProvider = Provider<AudioPlayerService>((ref) {
  final service = AudioPlayerService();
  ref.onDispose(() => service.dispose());
  return service;
});

// Conditional database source injection
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  if (AppConfig.useFirebase) {
    return FirebaseAuthRepository();
  } else {
    return MockAuthRepository();
  }
});

final postRepositoryProvider = Provider<PostRepository>((ref) {
  if (AppConfig.useFirebase) {
    return FirebasePostRepository();
  } else {
    return MockPostRepository();
  }
});

final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  if (AppConfig.useFirebase) {
    return FirebaseChatRepository();
  } else {
    return MockChatRepository();
  }
});
