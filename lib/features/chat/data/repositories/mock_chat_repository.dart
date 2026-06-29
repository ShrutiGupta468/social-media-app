import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../domain/entities/chat_entity.dart';
import '../../domain/repositories/chat_repository.dart';

class MockChatRepository implements ChatRepository {
  final Map<String, List<MessageEntity>> _messages = {};
  final List<ChatChannelEntity> _channels = [];

  final _channelsController = StreamController<List<ChatChannelEntity>>.broadcast();
  final Map<String, StreamController<List<MessageEntity>>> _messageControllers = {};

  MockChatRepository() {
    _initMockData();
  }

  void _initMockData() {
    // Initial Channels
    _channels.addAll([
      ChatChannelEntity(
        id: 'channel_sara',
        name: 'Sara Mitchell',
        avatarUrl: 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=150&q=80',
        participants: const ['current_user_123', 'user_sara'],
        participantNames: const {'current_user_123': 'Sahil', 'user_sara': 'Sara Mitchell'},
        participantAvatars: const {
          'current_user_123': 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=150&q=80',
          'user_sara': 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=150&q=80',
        },
        isGroup: false,
        lastActive: DateTime.now().subtract(const Duration(minutes: 5)),
        lastMessage: MessageEntity(
          id: 'init_msg_sara',
          senderId: 'user_sara',
          senderName: 'Sara Mitchell',
          senderAvatar: 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=150&q=80',
          content: 'Hey Sahil! I finished review of the wireframes. Check them out when you can.',
          type: MessageType.text,
          createdAt: DateTime.now().subtract(const Duration(minutes: 5)),
        ),
      ),
      ChatChannelEntity(
        id: 'channel_group_studio',
        name: 'Audio Production Crew',
        avatarUrl: 'https://images.unsplash.com/photo-1598488035139-bdbb2231ce04?w=150&q=80',
        participants: const ['current_user_123', 'user_marcus', 'user_sara'],
        participantNames: const {
          'current_user_123': 'Sahil',
          'user_marcus': 'Marcus Beats',
          'user_sara': 'Sara Mitchell',
        },
        participantAvatars: const {
          'current_user_123': 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=150&q=80',
          'user_marcus': 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=150&q=80',
          'user_sara': 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=150&q=80',
        },
        isGroup: true,
        lastActive: DateTime.now().subtract(const Duration(hours: 1)),
        lastMessage: MessageEntity(
          id: 'init_msg_group',
          senderId: 'user_marcus',
          senderName: 'Marcus Beats',
          senderAvatar: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=150&q=80',
          content: 'Sent over the raw WAV files to your email.',
          type: MessageType.text,
          createdAt: DateTime.now().subtract(const Duration(hours: 1)),
        ),
      ),
    ]);

    // Initial Messages logs
    _messages['channel_sara'] = [
      MessageEntity(
        id: 'msg_sara_1',
        senderId: 'current_user_123',
        senderName: 'Sahil',
        senderAvatar: 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=150&q=80',
        content: 'Hi Sara, did you check the dark mode contrasts?',
        type: MessageType.text,
        createdAt: DateTime.now().subtract(const Duration(minutes: 15)),
      ),
      MessageEntity(
        id: 'msg_sara_2',
        senderId: 'user_sara',
        senderName: 'Sara Mitchell',
        senderAvatar: 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=150&q=80',
        content: 'Yes! They look fantastic. Let me show you the gradient assets.',
        type: MessageType.text,
        createdAt: DateTime.now().subtract(const Duration(minutes: 10)),
      ),
      MessageEntity(
        id: 'msg_sara_3',
        senderId: 'user_sara',
        senderName: 'Sara Mitchell',
        senderAvatar: 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=150&q=80',
        content: 'Glassmorphic card style',
        type: MessageType.image,
        mediaUrl: 'https://images.unsplash.com/photo-1618005182384-a83a8bd57fbe?w=600&q=80',
        createdAt: DateTime.now().subtract(const Duration(minutes: 8)),
      ),
      MessageEntity(
        id: 'msg_sara_4',
        senderId: 'user_sara',
        senderName: 'Sara Mitchell',
        senderAvatar: 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=150&q=80',
        content: 'Hey Sahil! I finished review of the wireframes. Check them out when you can.',
        type: MessageType.text,
        createdAt: DateTime.now().subtract(const Duration(minutes: 5)),
      ),
    ];

    _messages['channel_group_studio'] = [
      MessageEntity(
        id: 'msg_g1',
        senderId: 'user_sara',
        senderName: 'Sara Mitchell',
        senderAvatar: 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=150&q=80',
        content: 'Marcus, do you have the loop tracks ready?',
        type: MessageType.text,
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      ),
      MessageEntity(
        id: 'msg_g2',
        senderId: 'user_marcus',
        senderName: 'Marcus Beats',
        senderAvatar: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=150&q=80',
        content: 'Sent over the raw WAV files to your email.',
        type: MessageType.text,
        createdAt: DateTime.now().subtract(const Duration(hours: 1)),
      ),
    ];
  }

  @override
  Stream<List<ChatChannelEntity>> getChatChannels(String userId) {
    // Return a stream that starts with the initial list
    Timer.run(() {
      _channelsController.add(_channels);
    });
    return _channelsController.stream;
  }

  @override
  Stream<List<MessageEntity>> getMessages(String channelId) {
    final controller = _messageControllers.putIfAbsent(
      channelId,
      () => StreamController<List<MessageEntity>>.broadcast(),
    );
    Timer.run(() {
      controller.add(_messages[channelId] ?? []);
    });
    return controller.stream;
  }

  @override
  Future<void> sendMessage(
    String channelId,
    MessageEntity message, {
    String? localMediaPath,
  }) async {
    final updatedMsg = message.copyWith(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      mediaUrl: localMediaPath ?? message.mediaUrl,
      createdAt: DateTime.now(),
    );

    // Save user message
    _messages.putIfAbsent(channelId, () => []);
    _messages[channelId]!.add(updatedMsg);

    // Update channel info
    final chIdx = _channels.indexWhere((c) => c.id == channelId);
    if (chIdx != -1) {
      final ch = _channels[chIdx];
      _channels[chIdx] = ch.copyWith(
        lastMessage: updatedMsg,
        lastActive: DateTime.now(),
      );
      _channelsController.add(_channels);
    }

    // Broadcast messages update
    _messageControllers[channelId]?.add(_messages[channelId]!);

    // Simulate reply from the other participant if it's a direct message (not from self)
    if (channelId == 'channel_sara') {
      _simulateSaraReply(channelId);
    }
  }

  void _simulateSaraReply(String channelId) {
    // 1. Show Typing Status after 1 second
    Timer(const Duration(seconds: 1), () {
      setTypingStatus(channelId, 'user_sara', true);

      // 2. Stop Typing & Send Reply after another 1.5 seconds
      Timer(const Duration(milliseconds: 1500), () {
        setTypingStatus(channelId, 'user_sara', false);

        final replies = [
          "That sounds like an amazing plan! 🚀 Let's sync up later.",
          "Check out these designs, let me know if we need adjustments.",
          "Awesome! I'm on it. 👍",
          "Can you double check the video encoding settings on the reels?",
        ];
        final replyText = replies[DateTime.now().millisecondsSinceEpoch % replies.length];

        final replyMessage = MessageEntity(
          id: 'reply_${DateTime.now().millisecondsSinceEpoch}',
          senderId: 'user_sara',
          senderName: 'Sara Mitchell',
          senderAvatar: 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=150&q=80',
          content: replyText,
          type: MessageType.text,
          createdAt: DateTime.now(),
        );

        _messages[channelId]!.add(replyMessage);

        final chIdx = _channels.indexWhere((c) => c.id == channelId);
        if (chIdx != -1) {
          final ch = _channels[chIdx];
          _channels[chIdx] = ch.copyWith(
            lastMessage: replyMessage,
            lastActive: DateTime.now(),
          );
          _channelsController.add(_channels);
        }
        _messageControllers[channelId]?.add(_messages[channelId]!);
      });
    });
  }

  @override
  Future<ChatChannelEntity> createChatChannel({
    required List<String> participantIds,
    String name = '',
    String avatarUrl = '',
  }) async {
    final id = 'channel_${DateTime.now().millisecondsSinceEpoch}';
    final newChannel = ChatChannelEntity(
      id: id,
      name: name.isEmpty ? 'New Contact' : name,
      avatarUrl: avatarUrl.isEmpty
          ? 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=150&q=80'
          : avatarUrl,
      participants: participantIds,
      participantNames: const {}, // Stubbed for mock
      participantAvatars: const {}, // Stubbed for mock
      isGroup: participantIds.length > 2,
      lastActive: DateTime.now(),
    );

    _channels.insert(0, newChannel);
    _channelsController.add(_channels);
    return newChannel;
  }

  @override
  Future<void> markMessagesAsSeen(String channelId, String userId) async {
    final list = _messages[channelId];
    if (list != null) {
      bool updated = false;
      for (int i = 0; i < list.length; i++) {
        final m = list[i];
        if (!m.seenBy.contains(userId)) {
          final seen = List<String>.from(m.seenBy)..add(userId);
          list[i] = m.copyWith(seenBy: seen);
          updated = true;
        }
      }
      if (updated) {
        _messageControllers[channelId]?.add(list);
      }
    }
  }

  @override
  Future<void> setTypingStatus(String channelId, String userId, bool isTyping) async {
    final chIdx = _channels.indexWhere((c) => c.id == channelId);
    if (chIdx != -1) {
      final ch = _channels[chIdx];
      final typing = List<String>.from(ch.typingUsers);
      if (isTyping && !typing.contains(userId)) {
        typing.add(userId);
      } else if (!isTyping) {
        typing.remove(userId);
      }
      _channels[chIdx] = ch.copyWith(typingUsers: typing);
      _channelsController.add(_channels);
    }
  }

  @override
  Future<void> deleteMessage(String channelId, String messageId) async {
    final list = _messages[channelId];
    if (list != null) {
      list.removeWhere((m) => m.id == messageId);
      _messageControllers[channelId]?.add(list);
    }
  }
}
