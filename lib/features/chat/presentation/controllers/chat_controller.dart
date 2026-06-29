import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/chat_entity.dart';
import '../../../../core/providers/repository_provider.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';

// Stream Providers for Realtime Listeners
final chatChannelsProvider = StreamProvider<List<ChatChannelEntity>>((ref) {
  final me = ref.watch(authControllerProvider).value;
  if (me == null) return Stream.value([]);
  return ref.read(chatRepositoryProvider).getChatChannels(me.id);
});

final chatMessagesProvider = StreamProvider.family<List<MessageEntity>, String>((ref, channelId) {
  return ref.read(chatRepositoryProvider).getMessages(channelId);
});

// State Actions Manager
class ChatActions {
  final Ref _ref;
  ChatActions(this._ref);

  Future<void> sendMessage({
    required String channelId,
    required String content,
    required MessageType type,
    String? localMediaPath,
    int durationSeconds = 0,
    String? replyToId,
    String? replyToContent,
  }) async {
    final me = _ref.read(authControllerProvider).value;
    if (me == null) return;

    final mockMsg = MessageEntity(
      id: '',
      senderId: me.id,
      senderName: me.fullName,
      senderAvatar: me.avatarUrl,
      content: content,
      type: type,
      mediaUrl: localMediaPath,
      durationSeconds: durationSeconds,
      createdAt: DateTime.now(),
      replyToMessageId: replyToId,
      replyToContent: replyToContent,
    );

    await _ref.read(chatRepositoryProvider).sendMessage(
          channelId,
          mockMsg,
          localMediaPath: localMediaPath,
        );
  }

  Future<void> setTypingStatus(String channelId, bool isTyping) async {
    final me = _ref.read(authControllerProvider).value;
    if (me == null) return;
    await _ref.read(chatRepositoryProvider).setTypingStatus(channelId, me.id, isTyping);
  }

  Future<void> markAsSeen(String channelId) async {
    final me = _ref.read(authControllerProvider).value;
    if (me == null) return;
    await _ref.read(chatRepositoryProvider).markMessagesAsSeen(channelId, me.id);
  }

  Future<ChatChannelEntity> startChat(String targetUserId, String name, String avatarUrl) async {
    final me = _ref.read(authControllerProvider).value;
    if (me == null) throw Exception("Unauthorized session.");

    return await _ref.read(chatRepositoryProvider).createChatChannel(
      participantIds: [me.id, targetUserId],
      name: name,
      avatarUrl: avatarUrl,
    );
  }

  Future<void> recallMessage(String channelId, String messageId) async {
    await _ref.read(chatRepositoryProvider).deleteMessage(channelId, messageId);
  }
}

final chatActionsProvider = Provider<ChatActions>((ref) {
  return ChatActions(ref);
});
