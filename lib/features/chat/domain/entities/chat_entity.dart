enum MessageType { text, image, video, audio, voice, document, sticker }

class MessageEntity {
  final String id;
  final String senderId;
  final String senderName;
  final String senderAvatar;
  final String content;
  final MessageType type;
  final String? mediaUrl;
  final int durationSeconds;
  final DateTime createdAt;
  final List<String> seenBy; // User IDs
  final String? replyToMessageId;
  final String? replyToContent;

  const MessageEntity({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.senderAvatar,
    required this.content,
    required this.type,
    this.mediaUrl,
    this.durationSeconds = 0,
    required this.createdAt,
    this.seenBy = const [],
    this.replyToMessageId,
    this.replyToContent,
  });

  MessageEntity copyWith({
    String? id,
    String? senderId,
    String? senderName,
    String? senderAvatar,
    String? content,
    MessageType? type,
    String? mediaUrl,
    int? durationSeconds,
    DateTime? createdAt,
    List<String>? seenBy,
    String? replyToMessageId,
    String? replyToContent,
  }) {
    return MessageEntity(
      id: id ?? this.id,
      senderId: senderId ?? this.senderId,
      senderName: senderName ?? this.senderName,
      senderAvatar: senderAvatar ?? this.senderAvatar,
      content: content ?? this.content,
      type: type ?? this.type,
      mediaUrl: mediaUrl ?? this.mediaUrl,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      createdAt: createdAt ?? this.createdAt,
      seenBy: seenBy ?? this.seenBy,
      replyToMessageId: replyToMessageId ?? this.replyToMessageId,
      replyToContent: replyToContent ?? this.replyToContent,
    );
  }
}

class ChatChannelEntity {
  final String id;
  final String name;
  final String avatarUrl;
  final List<String> participants;
  final Map<String, String> participantNames;
  final Map<String, String> participantAvatars;
  final bool isGroup;
  final MessageEntity? lastMessage;
  final DateTime lastActive;
  final List<String> typingUsers; // User IDs currently typing

  const ChatChannelEntity({
    required this.id,
    this.name = '',
    this.avatarUrl = '',
    required this.participants,
    required this.participantNames,
    required this.participantAvatars,
    required this.isGroup,
    this.lastMessage,
    required this.lastActive,
    this.typingUsers = const [],
  });

  ChatChannelEntity copyWith({
    String? id,
    String? name,
    String? avatarUrl,
    List<String>? participants,
    Map<String, String>? participantNames,
    Map<String, String>? participantAvatars,
    bool? isGroup,
    MessageEntity? lastMessage,
    DateTime? lastActive,
    List<String>? typingUsers,
  }) {
    return ChatChannelEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      participants: participants ?? this.participants,
      participantNames: participantNames ?? this.participantNames,
      participantAvatars: participantAvatars ?? this.participantAvatars,
      isGroup: isGroup ?? this.isGroup,
      lastMessage: lastMessage ?? this.lastMessage,
      lastActive: lastActive ?? this.lastActive,
      typingUsers: typingUsers ?? this.typingUsers,
    );
  }
}
