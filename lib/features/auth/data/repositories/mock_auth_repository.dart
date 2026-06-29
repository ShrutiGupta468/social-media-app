import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../models/user_model.dart';
import '../../../../config/app_config.dart';

class MockAuthRepository implements AuthRepository {
  final _authStateController = StreamController<UserEntity?>.broadcast();
  UserEntity? _currentUser;
  
  // Local Database simulation
  final Map<String, UserEntity> _mockUsers = {};

  MockAuthRepository() {
    _initMockData();
  }

  void _initMockData() {
    // Current authenticated user placeholder
    _currentUser = const UserEntity(
      id: 'current_user_123',
      username: 'iam_sahil',
      fullName: 'Sahil Verma',
      email: 'sahil@vibenet.com',
      avatarUrl: 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=150&q=80',
      coverUrl: 'https://images.unsplash.com/photo-1618005182384-a83a8bd57fbe?w=600&q=80',
      bio: 'Creating the future of social interactions. 🚀 | Tech Lead | Flutter Dev 💙',
      website: 'vtricks.com',
      profession: 'Software Engineer',
      location: 'Bangalore, India',
      followersCount: 1240,
      followingCount: 482,
      postsCount: 14,
      reelsCount: 6,
      audioCount: 4,
      isVerified: true,
    );

    // Other search-ready creators
    final users = [
      _currentUser!,
      const UserEntity(
        id: 'user_sara',
        username: 'sara_creative',
        fullName: 'Sara Mitchell',
        email: 'sara@vibenet.com',
        avatarUrl: 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=150&q=80',
        coverUrl: 'https://images.unsplash.com/photo-1579546929518-9e396f3cc809?w=600&q=80',
        bio: 'Visual designer & photographer. Capturing colors in daily moments. 🎨📸',
        website: 'saramitchell.design',
        profession: 'UI/UX Designer',
        location: 'San Francisco, CA',
        followersCount: 8900,
        followingCount: 320,
        postsCount: 42,
        reelsCount: 12,
        audioCount: 0,
        isVerified: true,
      ),
      const UserEntity(
        id: 'user_marcus',
        username: 'marcus_beats',
        fullName: 'Marcus Thompson',
        email: 'marcus@vibenet.com',
        avatarUrl: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=150&q=80',
        coverUrl: 'https://images.unsplash.com/photo-1557683316-973673baf926?w=600&q=80',
        bio: 'Music Producer | Synthesizer Enthusiast | Drop your stems below 🎹🎧',
        website: 'soundcloud.com/marcusbeats',
        profession: 'Audio Engineer',
        location: 'London, UK',
        followersCount: 3400,
        followingCount: 920,
        postsCount: 28,
        reelsCount: 3,
        audioCount: 22,
        isVerified: false,
      ),
      const UserEntity(
        id: 'user_elena',
        username: 'elena_travels',
        fullName: 'Elena Rostova',
        email: 'elena@vibenet.com',
        avatarUrl: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=150&q=80',
        coverUrl: 'https://images.unsplash.com/photo-1506929562872-bb421503ef21?w=600&q=80',
        bio: 'Wanderlust 🌍 | 30 countries and counting. Sharing tips and local stays ✈️',
        website: 'elenarostova.com',
        profession: 'Travel Blogger',
        location: 'Bali, Indonesia',
        followersCount: 15400,
        followingCount: 880,
        postsCount: 120,
        reelsCount: 45,
        audioCount: 2,
        isVerified: true,
      ),
    ];

    for (var u in users) {
      _mockUsers[u.id] = u;
    }

    // Start with logged in mock user for testing ease
    _authStateController.add(_currentUser);
  }

  @override
  Stream<UserEntity?> get authStateChanges => _authStateController.stream;

  @override
  Future<UserEntity?> getCurrentUser() async {
    return _currentUser;
  }

  @override
  Future<UserEntity?> loginWithEmailAndPassword(String email, String password) async {
    await Future.delayed(AppConfig.mockDelay);
    // Simulate lookup
    for (var u in _mockUsers.values) {
      if (u.email == email) {
        _currentUser = u;
        _authStateController.add(_currentUser);
        return _currentUser;
      }
    }
    // Fallback new login
    _currentUser = UserEntity(
      id: 'user_${DateTime.now().millisecondsSinceEpoch}',
      username: email.split('@').first,
      fullName: 'New User',
      email: email,
    );
    _mockUsers[_currentUser!.id] = _currentUser!;
    _authStateController.add(_currentUser);
    return _currentUser;
  }

  @override
  Future<UserEntity?> registerWithEmailAndPassword({
    required String email,
    required String password,
    required String username,
    required String fullName,
  }) async {
    await Future.delayed(AppConfig.mockDelay);
    _currentUser = UserEntity(
      id: 'user_${DateTime.now().millisecondsSinceEpoch}',
      username: username,
      fullName: fullName,
      email: email,
      avatarUrl: 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=150&q=80',
    );
    _mockUsers[_currentUser!.id] = _currentUser!;
    _authStateController.add(_currentUser);
    return _currentUser;
  }

  @override
  Future<UserEntity?> loginWithGoogle() async {
    await Future.delayed(AppConfig.mockDelay);
    _currentUser = const UserEntity(
      id: 'google_user_999',
      username: 'google_vibe',
      fullName: 'Google User',
      email: 'user@gmail.com',
      avatarUrl: 'https://images.unsplash.com/photo-1570295999919-56ceb5ecca61?w=150&q=80',
    );
    _mockUsers[_currentUser!.id] = _currentUser!;
    _authStateController.add(_currentUser);
    return _currentUser;
  }

  @override
  Future<UserEntity?> loginWithApple() async {
    await Future.delayed(AppConfig.mockDelay);
    _currentUser = const UserEntity(
      id: 'apple_user_888',
      username: 'apple_vibe',
      fullName: 'Apple User',
      email: 'user@apple.com',
      avatarUrl: 'https://images.unsplash.com/photo-1580489944761-15a19d654956?w=150&q=80',
    );
    _mockUsers[_currentUser!.id] = _currentUser!;
    _authStateController.add(_currentUser);
    return _currentUser;
  }

  @override
  Future<void> sendOtp(String phoneNumber) async {
    await Future.delayed(AppConfig.mockDelay);
    debugPrint("Mock SMS sent to $phoneNumber with code 123456");
  }

  @override
  Future<UserEntity?> verifyOtp(String verificationCode) async {
    await Future.delayed(AppConfig.mockDelay);
    if (verificationCode == '123456') {
      _currentUser = const UserEntity(
        id: 'phone_user_777',
        username: 'phone_vibe',
        fullName: 'Phone User',
        email: 'phone@vibenet.com',
      );
      _mockUsers[_currentUser!.id] = _currentUser!;
      _authStateController.add(_currentUser);
      return _currentUser;
    }
    throw Exception("Invalid Verification Code. Enter 123456.");
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    await Future.delayed(AppConfig.mockDelay);
    debugPrint("Mock reset link emailed to $email");
  }

  @override
  Future<void> logout() async {
    await Future.delayed(AppConfig.mockDelay);
    _currentUser = null;
    _authStateController.add(null);
  }

  @override
  Future<void> deleteAccount() async {
    await Future.delayed(AppConfig.mockDelay);
    if (_currentUser != null) {
      _mockUsers.remove(_currentUser!.id);
      _currentUser = null;
      _authStateController.add(null);
    }
  }

  @override
  Future<UserEntity> updateProfile(
    UserEntity user, {
    String? localAvatarPath,
    String? localCoverPath,
  }) async {
    await Future.delayed(AppConfig.mockDelay);
    var updated = user;
    if (localAvatarPath != null) {
      updated = updated.copyWith(avatarUrl: localAvatarPath);
    }
    if (localCoverPath != null) {
      updated = updated.copyWith(coverUrl: localCoverPath);
    }
    _currentUser = updated;
    _mockUsers[updated.id] = updated;
    _authStateController.add(updated);
    return updated;
  }

  @override
  Future<UserEntity?> getUserById(String userId) async {
    await Future.delayed(const Duration(milliseconds: 100));
    return _mockUsers[userId];
  }

  @override
  Future<List<UserEntity>> searchUsers(String query) async {
    await Future.delayed(const Duration(milliseconds: 200));
    if (query.isEmpty) return _mockUsers.values.toList();
    return _mockUsers.values
        .where((u) =>
            u.username.toLowerCase().contains(query.toLowerCase()) ||
            u.fullName.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }

  @override
  Future<void> toggleFollow(String currentUserId, String targetUserId) async {
    final target = _mockUsers[targetUserId];
    final me = _mockUsers[currentUserId];
    if (target != null && me != null) {
      // Toggle count simulation
      final isFollowing = me.followingCount > 482; // Mock state checker logic
      _mockUsers[targetUserId] = target.copyWith(
        followersCount: target.followersCount + (isFollowing ? -1 : 1),
      );
      _mockUsers[currentUserId] = me.copyWith(
        followingCount: me.followingCount + (isFollowing ? -1 : 1),
      );
      _currentUser = _mockUsers[currentUserId];
      _authStateController.add(_currentUser);
    }
  }
}
