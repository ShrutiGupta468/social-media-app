enum ActivityType { like, comment, follow, mention }

class ActivityEntity {
  final String id;
  final String senderId;
  final String senderName;
  final String senderAvatarUrl;
  final ActivityType type;
  final String? postMediaUrl;
  final String? textDetails;
  final DateTime createdAt;
  final bool isRead;

  const ActivityEntity({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.senderAvatarUrl,
    required this.type,
    this.postMediaUrl,
    this.textDetails,
    required this.createdAt,
    this.isRead = false,
  });

  ActivityEntity copyWith({
    String? id,
    String? senderId,
    String? senderName,
    String? senderAvatarUrl,
    ActivityType? type,
    String? postMediaUrl,
    String? textDetails,
    DateTime? createdAt,
    bool? isRead,
  }) {
    return ActivityEntity(
      id: id ?? this.id,
      senderId: senderId ?? this.senderId,
      senderName: senderName ?? this.senderName,
      senderAvatarUrl: senderAvatarUrl ?? this.senderAvatarUrl,
      type: type ?? this.type,
      postMediaUrl: postMediaUrl ?? this.postMediaUrl,
      textDetails: textDetails ?? this.textDetails,
      createdAt: createdAt ?? this.createdAt,
      isRead: isRead ?? this.isRead,
    );
  }
}
