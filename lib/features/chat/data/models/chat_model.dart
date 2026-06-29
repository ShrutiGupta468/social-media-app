import '../../domain/entities/chat_entity.dart';

class MessageModel extends MessageEntity {
  const MessageModel({
    required super.id,
    required super.senderId,
    required super.senderName,
    required super.senderAvatar,
    required super.content,
    required super.type,
    super.mediaUrl,
    super.durationSeconds,
    required super.createdAt,
    super.seenBy,
    super.replyToMessageId,
    super.replyToContent,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      id: json['id'] ?? '',
      senderId: json['senderId'] ?? '',
      senderName: json['senderName'] ?? '',
      senderAvatar: json['senderAvatar'] ?? '',
      content: json['content'] ?? '',
      type: MessageType.values.firstWhere(
        (e) => e.name == (json['type'] ?? 'text'),
        orElse: () => MessageType.text,
      ),
      mediaUrl: json['mediaUrl'],
      durationSeconds: json['durationSeconds'] ?? 0,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      seenBy: List<String>.from(json['seenBy'] ?? []),
      replyToMessageId: json['replyToMessageId'],
      replyToContent: json['replyToContent'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'senderId': senderId,
      'senderName': senderName,
      'senderAvatar': senderAvatar,
      'content': content,
      'type': type.name,
      'mediaUrl': mediaUrl,
      'durationSeconds': durationSeconds,
      'createdAt': createdAt.toIso8601String(),
      'seenBy': seenBy,
      'replyToMessageId': replyToMessageId,
      'replyToContent': replyToContent,
    };
  }

  factory MessageModel.fromEntity(MessageEntity entity) {
    return MessageModel(
      id: entity.id,
      senderId: entity.senderId,
      senderName: entity.senderName,
      senderAvatar: entity.senderAvatar,
      content: entity.content,
      type: entity.type,
      mediaUrl: entity.mediaUrl,
      durationSeconds: entity.durationSeconds,
      createdAt: entity.createdAt,
      seenBy: entity.seenBy,
      replyToMessageId: entity.replyToMessageId,
      replyToContent: entity.replyToContent,
    );
  }
}

class ChatChannelModel extends ChatChannelEntity {
  const ChatChannelModel({
    required super.id,
    super.name,
    super.avatarUrl,
    required super.participants,
    required super.participantNames,
    required super.participantAvatars,
    required super.isGroup,
    super.lastMessage,
    required super.lastActive,
    super.typingUsers,
  });

  factory ChatChannelModel.fromJson(Map<String, dynamic> json) {
    return ChatChannelModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      avatarUrl: json['avatarUrl'] ?? '',
      participants: List<String>.from(json['participants'] ?? []),
      participantNames: Map<String, String>.from(json['participantNames'] ?? {}),
      participantAvatars: Map<String, String>.from(json['participantAvatars'] ?? {}),
      isGroup: json['isGroup'] ?? false,
      lastMessage: json['lastMessage'] != null
          ? MessageModel.fromJson(json['lastMessage'])
          : null,
      lastActive: json['lastActive'] != null
          ? DateTime.parse(json['lastActive'])
          : DateTime.now(),
      typingUsers: List<String>.from(json['typingUsers'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'avatarUrl': avatarUrl,
      'participants': participants,
      'participantNames': participantNames,
      'participantAvatars': participantAvatars,
      'isGroup': isGroup,
      'lastMessage': lastMessage != null ? MessageModel.fromEntity(lastMessage!).toJson() : null,
      'lastActive': lastActive.toIso8601String(),
      'typingUsers': typingUsers,
    };
  }

  factory ChatChannelModel.fromEntity(ChatChannelEntity entity) {
    return ChatChannelModel(
      id: entity.id,
      name: entity.name,
      avatarUrl: entity.avatarUrl,
      participants: entity.participants,
      participantNames: entity.participantNames,
      participantAvatars: entity.participantAvatars,
      isGroup: entity.isGroup,
      lastMessage: entity.lastMessage,
      lastActive: entity.lastActive,
      typingUsers: entity.typingUsers,
    );
  }
}
