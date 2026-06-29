enum PostType { image, video, audio, carousel, mixed }
enum StoryType { image, video, text }

class PostEntity {
  final String id;
  final String creatorId;
  final String creatorUsername;
  final String creatorAvatarUrl;
  final bool isCreatorVerified;
  final String caption;
  final List<String> mediaUrls;
  final PostType type;
  final String? audioUrl;
  final int audioDurationSeconds;
  final List<double> audioWaveform;
  final List<String> likes; // User IDs
  final int commentsCount;
  final String? location;
  final List<String> hashtags;
  final DateTime createdAt;

  const PostEntity({
    required this.id,
    required this.creatorId,
    required this.creatorUsername,
    required this.creatorAvatarUrl,
    this.isCreatorVerified = false,
    this.caption = '',
    required this.mediaUrls,
    required this.type,
    this.audioUrl,
    this.audioDurationSeconds = 0,
    this.audioWaveform = const [],
    required this.likes,
    this.commentsCount = 0,
    this.location,
    this.hashtags = const [],
    required this.createdAt,
  });

  bool get isAudio => type == PostType.audio;
  bool get isVideo => type == PostType.video;
  bool get isImage => type == PostType.image;

  PostEntity copyWith({
    String? id,
    String? creatorId,
    String? creatorUsername,
    String? creatorAvatarUrl,
    bool? isCreatorVerified,
    String? caption,
    List<String>? mediaUrls,
    PostType? type,
    String? audioUrl,
    int? audioDurationSeconds,
    List<double>? audioWaveform,
    List<String>? likes,
    int? commentsCount,
    String? location,
    List<String>? hashtags,
    DateTime? createdAt,
  }) {
    return PostEntity(
      id: id ?? this.id,
      creatorId: creatorId ?? this.creatorId,
      creatorUsername: creatorUsername ?? this.creatorUsername,
      creatorAvatarUrl: creatorAvatarUrl ?? this.creatorAvatarUrl,
      isCreatorVerified: isCreatorVerified ?? this.isCreatorVerified,
      caption: caption ?? this.caption,
      mediaUrls: mediaUrls ?? this.mediaUrls,
      type: type ?? this.type,
      audioUrl: audioUrl ?? this.audioUrl,
      audioDurationSeconds: audioDurationSeconds ?? this.audioDurationSeconds,
      audioWaveform: audioWaveform ?? this.audioWaveform,
      likes: likes ?? this.likes,
      commentsCount: commentsCount ?? this.commentsCount,
      location: location ?? this.location,
      hashtags: hashtags ?? this.hashtags,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class StoryEntity {
  final String id;
  final String creatorId;
  final String creatorUsername;
  final String creatorAvatarUrl;
  final String mediaUrl;
  final StoryType type;
  final String? textContent;
  final DateTime createdAt;
  final DateTime expiresAt;
  final List<String> viewers; // User IDs who viewed

  const StoryEntity({
    required this.id,
    required this.creatorId,
    required this.creatorUsername,
    required this.creatorAvatarUrl,
    required this.mediaUrl,
    required this.type,
    this.textContent,
    required this.createdAt,
    required this.expiresAt,
    this.viewers = const [],
  });

  bool get isExpired => DateTime.now().isAfter(expiresAt);
}
