import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/user_entity.dart';
import '../../../../core/providers/repository_provider.dart';

class AuthController extends StateNotifier<AsyncValue<UserEntity?>> {
  final Ref _ref;
  StreamSubscription? _authSubscription;

  AuthController(this._ref) : super(const AsyncValue.loading()) {
    _init();
  }

  void _init() async {
    // Listen to repository state changes
    _authSubscription = _ref.read(authRepositoryProvider).authStateChanges.listen(
      (user) {
        state = AsyncValue.data(user);
      },
      onError: (err, stack) {
        state = AsyncValue.error(err, stack);
      },
    );

    try {
      final user = await _ref.read(authRepositoryProvider).getCurrentUser();
      state = AsyncValue.data(user);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> login(String email, String password) async {
    state = const AsyncValue.loading();
    try {
      final user = await _ref.read(authRepositoryProvider).loginWithEmailAndPassword(email, password);
      state = AsyncValue.data(user);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> register(String email, String password, String username, String fullName) async {
    state = const AsyncValue.loading();
    try {
      final user = await _ref.read(authRepositoryProvider).registerWithEmailAndPassword(
            email: email,
            password: password,
            username: username,
            fullName: fullName,
          );
      state = AsyncValue.data(user);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> loginWithGoogle() async {
    state = const AsyncValue.loading();
    try {
      final user = await _ref.read(authRepositoryProvider).loginWithGoogle();
      state = AsyncValue.data(user);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> sendPhoneOtp(String phoneNumber) async {
    state = const AsyncValue.loading();
    try {
      await _ref.read(authRepositoryProvider).sendOtp(phoneNumber);
      state = const AsyncValue.data(null); // Keep state null but complete loading
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> verifyPhoneOtp(String code) async {
    state = const AsyncValue.loading();
    try {
      final user = await _ref.read(authRepositoryProvider).verifyOtp(code);
      state = AsyncValue.data(user);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> logout() async {
    state = const AsyncValue.loading();
    try {
      await _ref.read(authRepositoryProvider).logout();
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> deleteAccount() async {
    state = const AsyncValue.loading();
    try {
      await _ref.read(authRepositoryProvider).deleteAccount();
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> sendPasswordResetEmail(String email) async {
    state = const AsyncValue.loading();
    try {
      await _ref.read(authRepositoryProvider).sendPasswordResetEmail(email);
      state = AsyncValue.data(state.value);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> updateProfileDetails(UserEntity user, {String? avatarPath, String? coverPath}) async {
    final current = state.value;
    if (current == null) return;
    
    state = const AsyncValue.loading();
    try {
      final updated = await _ref.read(authRepositoryProvider).updateProfile(
        user,
        localAvatarPath: avatarPath,
        localCoverPath: coverPath,
      );
      state = AsyncValue.data(updated);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      // Fallback to original user
      state = AsyncValue.data(current);
    }
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }
}

// Global Provider for Session State
final authControllerProvider = StateNotifierProvider<AuthController, AsyncValue<UserEntity?>>((ref) {
  return AuthController(ref);
});

// User search resolver
final userSearchProvider = FutureProvider.family<List<UserEntity>, String>((ref, query) async {
  return await ref.read(authRepositoryProvider).searchUsers(query);
});

// Profile user resolver
final profileUserProvider = FutureProvider.family<UserEntity?, String>((ref, userId) async {
  return await ref.read(authRepositoryProvider).getUserById(userId);
});
