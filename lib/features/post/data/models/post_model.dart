import '../../domain/entities/post_entity.dart';

class PostModel extends PostEntity {
  const PostModel({
    required super.id,
    required super.creatorId,
    required super.creatorUsername,
    required super.creatorAvatarUrl,
    super.isCreatorVerified,
    super.caption,
    required super.mediaUrls,
    required super.type,
    super.audioUrl,
    super.audioDurationSeconds,
    super.audioWaveform,
    required super.likes,
    super.commentsCount,
    super.location,
    super.hashtags,
    required super.createdAt,
  });

  factory PostModel.fromJson(Map<String, dynamic> json) {
    return PostModel(
      id: json['id'] ?? '',
      creatorId: json['creatorId'] ?? '',
      creatorUsername: json['creatorUsername'] ?? '',
      creatorAvatarUrl: json['creatorAvatarUrl'] ?? '',
      isCreatorVerified: json['isCreatorVerified'] ?? false,
      caption: json['caption'] ?? '',
      mediaUrls: List<String>.from(json['mediaUrls'] ?? []),
      type: PostType.values.firstWhere(
        (e) => e.name == (json['type'] ?? 'image'),
        orElse: () => PostType.image,
      ),
      audioUrl: json['audioUrl'],
      audioDurationSeconds: json['audioDurationSeconds'] ?? 0,
      audioWaveform: List<double>.from((json['audioWaveform'] as List?)?.map((x) => (x as num).toDouble()) ?? []),
      likes: List<String>.from(json['likes'] ?? []),
      commentsCount: json['commentsCount'] ?? 0,
      location: json['location'],
      hashtags: List<String>.from(json['hashtags'] ?? []),
      createdAt: json['createdAt'] != null 
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'creatorId': creatorId,
      'creatorUsername': creatorUsername,
      'creatorAvatarUrl': creatorAvatarUrl,
      'isCreatorVerified': isCreatorVerified,
      'caption': caption,
      'mediaUrls': mediaUrls,
      'type': type.name,
      'audioUrl': audioUrl,
      'audioDurationSeconds': audioDurationSeconds,
      'audioWaveform': audioWaveform,
      'likes': likes,
      'commentsCount': commentsCount,
      'location': location,
      'hashtags': hashtags,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory PostModel.fromEntity(PostEntity entity) {
    return PostModel(
      id: entity.id,
      creatorId: entity.creatorId,
      creatorUsername: entity.creatorUsername,
      creatorAvatarUrl: entity.creatorAvatarUrl,
      isCreatorVerified: entity.isCreatorVerified,
      caption: entity.caption,
      mediaUrls: entity.mediaUrls,
      type: entity.type,
      audioUrl: entity.audioUrl,
      audioDurationSeconds: entity.audioDurationSeconds,
      audioWaveform: entity.audioWaveform,
      likes: entity.likes,
      commentsCount: entity.commentsCount,
      location: entity.location,
      hashtags: entity.hashtags,
      createdAt: entity.createdAt,
    );
  }
}

class StoryModel extends StoryEntity {
  const StoryModel({
    required super.id,
    required super.creatorId,
    required super.creatorUsername,
    required super.creatorAvatarUrl,
    required super.mediaUrl,
    required super.type,
    super.textContent,
    required super.createdAt,
    required super.expiresAt,
    super.viewers,
  });

  factory StoryModel.fromJson(Map<String, dynamic> json) {
    return StoryModel(
      id: json['id'] ?? '',
      creatorId: json['creatorId'] ?? '',
      creatorUsername: json['creatorUsername'] ?? '',
      creatorAvatarUrl: json['creatorAvatarUrl'] ?? '',
      mediaUrl: json['mediaUrl'] ?? '',
      type: StoryType.values.firstWhere(
        (e) => e.name == (json['type'] ?? 'image'),
        orElse: () => StoryType.image,
      ),
      textContent: json['textContent'],
      createdAt: json['createdAt'] != null 
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      expiresAt: json['expiresAt'] != null 
          ? DateTime.parse(json['expiresAt'])
          : DateTime.now().add(const Duration(hours: 24)),
      viewers: List<String>.from(json['viewers'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'creatorId': creatorId,
      'creatorUsername': creatorUsername,
      'creatorAvatarUrl': creatorAvatarUrl,
      'mediaUrl': mediaUrl,
      'type': type.name,
      'textContent': textContent,
      'createdAt': createdAt.toIso8601String(),
      'expiresAt': expiresAt.toIso8601String(),
      'viewers': viewers,
    };
  }

  factory StoryModel.fromEntity(StoryEntity entity) {
    return StoryModel(
      id: entity.id,
      creatorId: entity.creatorId,
      creatorUsername: entity.creatorUsername,
      creatorAvatarUrl: entity.creatorAvatarUrl,
      mediaUrl: entity.mediaUrl,
      type: entity.type,
      textContent: entity.textContent,
      createdAt: entity.createdAt,
      expiresAt: entity.expiresAt,
      viewers: entity.viewers,
    );
  }
}
