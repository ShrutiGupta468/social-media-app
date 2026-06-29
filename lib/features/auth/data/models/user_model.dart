import '../../domain/entities/user_entity.dart';

class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    required super.username,
    required super.fullName,
    required super.email,
    super.avatarUrl,
    super.coverUrl,
    super.bio,
    super.website,
    super.profession,
    super.location,
    super.followersCount,
    super.followingCount,
    super.postsCount,
    super.reelsCount,
    super.audioCount,
    super.isPrivate,
    super.isVerified,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? '',
      username: json['username'] ?? '',
      fullName: json['fullName'] ?? '',
      email: json['email'] ?? '',
      avatarUrl: json['avatarUrl'] ?? '',
      coverUrl: json['coverUrl'] ?? '',
      bio: json['bio'] ?? '',
      website: json['website'] ?? '',
      profession: json['profession'] ?? '',
      location: json['location'] ?? '',
      followersCount: json['followersCount'] ?? 0,
      followingCount: json['followingCount'] ?? 0,
      postsCount: json['postsCount'] ?? 0,
      reelsCount: json['reelsCount'] ?? 0,
      audioCount: json['audioCount'] ?? 0,
      isPrivate: json['isPrivate'] ?? false,
      isVerified: json['isVerified'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'fullName': fullName,
      'email': email,
      'avatarUrl': avatarUrl,
      'coverUrl': coverUrl,
      'bio': bio,
      'website': website,
      'profession': profession,
      'location': location,
      'followersCount': followersCount,
      'followingCount': followingCount,
      'postsCount': postsCount,
      'reelsCount': reelsCount,
      'audioCount': audioCount,
      'isPrivate': isPrivate,
      'isVerified': isVerified,
    };
  }

  factory UserModel.fromEntity(UserEntity entity) {
    return UserModel(
      id: entity.id,
      username: entity.username,
      fullName: entity.fullName,
      email: entity.email,
      avatarUrl: entity.avatarUrl,
      coverUrl: entity.coverUrl,
      bio: entity.bio,
      website: entity.website,
      profession: entity.profession,
      location: entity.location,
      followersCount: entity.followersCount,
      followingCount: entity.followingCount,
      postsCount: entity.postsCount,
      reelsCount: entity.reelsCount,
      audioCount: entity.audioCount,
      isPrivate: entity.isPrivate,
      isVerified: entity.isVerified,
    );
  }
}
