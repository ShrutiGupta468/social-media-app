import '../entities/chat_entity.dart';

abstract class ChatRepository {
  /// Stream active chat channels list for a user
  Stream<List<ChatChannelEntity>> getChatChannels(String userId);

  /// Stream messages for a specific channel
  Stream<List<MessageEntity>> getMessages(String channelId);

  /// Send a text or media message
  Future<void> sendMessage(
    String channelId,
    MessageEntity message, {
    String? localMediaPath,
  });

  /// Create a direct or group chat channel
  Future<ChatChannelEntity> createChatChannel({
    required List<String> participantIds,
    String name = '',
    String avatarUrl = '',
  });

  /// Mark incoming messages as seen
  Future<void> markMessagesAsSeen(String channelId, String userId);

  /// Toggle user's current typing status
  Future<void> setTypingStatus(String channelId, String userId, bool isTyping);

  /// Delete/Recall a message
  Future<void> deleteMessage(String channelId, String messageId);
}
