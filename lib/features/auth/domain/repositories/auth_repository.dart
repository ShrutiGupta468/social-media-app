import '../entities/user_entity.dart';

abstract class AuthRepository {
  /// Emits updates when authentication status changes
  Stream<UserEntity?> get authStateChanges;

  /// Fetch currently authenticated user details
  Future<UserEntity?> getCurrentUser();

  /// Sign in using credentials
  Future<UserEntity?> loginWithEmailAndPassword(String email, String password);

  /// Register new user account
  Future<UserEntity?> registerWithEmailAndPassword({
    required String email,
    required String password,
    required String username,
    required String fullName,
  });

  /// Google login wrapper
  Future<UserEntity?> loginWithGoogle();

  /// Apple login wrapper
  Future<UserEntity?> loginWithApple();

  /// Send verification code SMS to phone number
  Future<void> sendOtp(String phoneNumber);

  /// Complete OTP signup verify
  Future<UserEntity?> verifyOtp(String verificationCode);

  /// Send password reset link email
  Future<void> sendPasswordResetEmail(String email);

  /// Terminate current user session
  Future<void> logout();

  /// Permanently delete user data & auth record
  Future<void> deleteAccount();

  /// Update profile parameters
  Future<UserEntity> updateProfile(
    UserEntity user, {
    String? localAvatarPath,
    String? localCoverPath,
  });

  /// Fetch specific user info by ID
  Future<UserEntity?> getUserById(String userId);

  /// Search for users matching a query
  Future<List<UserEntity>> searchUsers(String query);

  /// Follow/Unfollow interaction
  Future<void> toggleFollow(String currentUserId, String targetUserId);
}
