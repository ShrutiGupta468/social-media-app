class UserEntity {
  final String id;
  final String username;
  final String fullName;
  final String email;
  final String avatarUrl;
  final String coverUrl;
  final String bio;
  final String website;
  final String profession;
  final String location;
  final int followersCount;
  final int followingCount;
  final int postsCount;
  final int reelsCount;
  final int audioCount;
  final bool isPrivate;
  final bool isVerified;

  const UserEntity({
    required this.id,
    required this.username,
    required this.fullName,
    required this.email,
    this.avatarUrl = '',
    this.coverUrl = '',
    this.bio = '',
    this.website = '',
    this.profession = '',
    this.location = '',
    this.followersCount = 0,
    this.followingCount = 0,
    this.postsCount = 0,
    this.reelsCount = 0,
    this.audioCount = 0,
    this.isPrivate = false,
    this.isVerified = false,
  });

  UserEntity copyWith({
    String? id,
    String? username,
    String? fullName,
    String? email,
    String? avatarUrl,
    String? coverUrl,
    String? bio,
    String? website,
    String? profession,
    String? location,
    int? followersCount,
    int? followingCount,
    int? postsCount,
    int? reelsCount,
    int? audioCount,
    bool? isPrivate,
    bool? isVerified,
  }) {
    return UserEntity(
      id: id ?? this.id,
      username: username ?? this.username,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      coverUrl: coverUrl ?? this.coverUrl,
      bio: bio ?? this.bio,
      website: website ?? this.website,
      profession: profession ?? this.profession,
      location: location ?? this.location,
      followersCount: followersCount ?? this.followersCount,
      followingCount: followingCount ?? this.followingCount,
      postsCount: postsCount ?? this.postsCount,
      reelsCount: reelsCount ?? this.reelsCount,
      audioCount: audioCount ?? this.audioCount,
      isPrivate: isPrivate ?? this.isPrivate,
      isVerified: isVerified ?? this.isVerified,
    );
  }
}
