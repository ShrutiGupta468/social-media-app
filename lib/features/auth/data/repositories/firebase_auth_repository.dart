import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:firebase_storage/firebase_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../models/user_model.dart';

class FirebaseAuthRepository implements AuthRepository {
  final fb.FirebaseAuth _auth = fb.FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  @override
  Stream<UserEntity?> get authStateChanges {
    return _auth.authStateChanges().asyncMap((fbUser) async {
      if (fbUser == null) return null;
      return await getUserById(fbUser.uid);
    });
  }

  @override
  Future<UserEntity?> getCurrentUser() async {
    final fbUser = _auth.currentUser;
    if (fbUser == null) return null;
    return await getUserById(fbUser.uid);
  }

  @override
  Future<UserEntity?> loginWithEmailAndPassword(String email, String password) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    if (credential.user == null) return null;
    return await getUserById(credential.user!.uid);
  }

  @override
  Future<UserEntity?> registerWithEmailAndPassword({
    required String email,
    required String password,
    required String username,
    required String fullName,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    if (credential.user == null) return null;

    final newUser = UserEntity(
      id: credential.user!.uid,
      username: username,
      fullName: fullName,
      email: email,
      avatarUrl: 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=150&q=80',
    );

    // Save to Firestore users collection
    await _firestore
        .collection('users')
        .doc(newUser.id)
        .set(UserModel.fromEntity(newUser).toJson());

    return newUser;
  }

  @override
  Future<UserEntity?> loginWithGoogle() async {
    final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
    if (googleUser == null) return null;

    final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
    final fb.OAuthCredential credential = fb.GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    final fb.UserCredential userCredential = await _auth.signInWithCredential(credential);
    final fb.User? fbUser = userCredential.user;
    if (fbUser == null) return null;

    // Check if doc exists, otherwise create
    final doc = await _firestore.collection('users').doc(fbUser.uid).get();
    if (!doc.exists) {
      final newUser = UserEntity(
        id: fbUser.uid,
        username: fbUser.email?.split('@').first ?? 'google_user',
        fullName: fbUser.displayName ?? 'Google User',
        email: fbUser.email ?? '',
        avatarUrl: fbUser.photoURL ?? 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=150&q=80',
      );
      await _firestore.collection('users').doc(fbUser.uid).set(
            UserModel.fromEntity(newUser).toJson(),
          );
      return newUser;
    }

    return UserModel.fromJson(doc.data()!);
  }

  @override
  Future<UserEntity?> loginWithApple() async {
    // Apple Sign-In requires native setup. This serves as a stub for iOS builds.
    throw UnimplementedError("Apple Sign-In is configured natively. Please review native entitlements.");
  }

  @override
  Future<void> sendOtp(String phoneNumber) async {
    await _auth.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      verificationCompleted: (fb.PhoneAuthCredential credential) async {
        await _auth.signInWithCredential(credential);
      },
      verificationFailed: (fb.FirebaseAuthException e) {
        throw e;
      },
      codeSent: (String verificationId, int? resendToken) {
        // Safe to persist verificationId locally or pass to state managers
      },
      codeAutoRetrievalTimeout: (String verificationId) {},
    );
  }

  @override
  Future<UserEntity?> verifyOtp(String verificationCode) async {
    // Requires verificationId tracking (typically handled in presentation OTP views)
    throw UnimplementedError("SMS verification relies on standard PhoneAuthProvider credentials.");
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  @override
  Future<void> logout() async {
    await _auth.signOut();
  }

  @override
  Future<void> deleteAccount() async {
    final user = _auth.currentUser;
    if (user != null) {
      await _firestore.collection('users').doc(user.uid).delete();
      await user.delete();
    }
  }

  @override
  Future<UserEntity> updateProfile(
    UserEntity user, {
    String? localAvatarPath,
    String? localCoverPath,
  }) async {
    var avatarUrl = user.avatarUrl;
    var coverUrl = user.coverUrl;

    if (localAvatarPath != null && !localAvatarPath.startsWith('http')) {
      final ref = _storage.ref().child('users/${user.id}/avatars/avatar.jpg');
      await ref.putFile(File(localAvatarPath));
      avatarUrl = await ref.getDownloadURL();
    }

    if (localCoverPath != null && !localCoverPath.startsWith('http')) {
      final ref = _storage.ref().child('users/${user.id}/covers/cover.jpg');
      await ref.putFile(File(localCoverPath));
      coverUrl = await ref.getDownloadURL();
    }

    final updated = user.copyWith(avatarUrl: avatarUrl, coverUrl: coverUrl);
    await _firestore
        .collection('users')
        .doc(user.id)
        .update(UserModel.fromEntity(updated).toJson());

    return updated;
  }

  @override
  Future<UserEntity?> getUserById(String userId) async {
    final doc = await _firestore.collection('users').doc(userId).get();
    if (!doc.exists || doc.data() == null) return null;
    return UserModel.fromJson(doc.data()!);
  }

  @override
  Future<List<UserEntity>> searchUsers(String query) async {
    if (query.isEmpty) return [];
    
    // Firestore index-friendly queries (e.g. prefix search)
    final snapshot = await _firestore
        .collection('users')
        .where('username', isGreaterThanOrEqualTo: query)
        .where('username', isLessThanOrEqualTo: '$query\uf8ff')
        .limit(15)
        .get();

    return snapshot.docs.map((doc) => UserModel.fromJson(doc.data())).toList();
  }

  @override
  Future<void> toggleFollow(String currentUserId, String targetUserId) async {
    final myFollowingsRef = _firestore
        .collection('users')
        .doc(currentUserId)
        .collection('following')
        .doc(targetUserId);

    final targetFollowersRef = _firestore
        .collection('users')
        .doc(targetUserId)
        .collection('followers')
        .doc(currentUserId);

    final followDoc = await myFollowingsRef.get();
    final batch = _firestore.batch();

    if (followDoc.exists) {
      // Unfollow
      batch.delete(myFollowingsRef);
      batch.delete(targetFollowersRef);

      // Decrement counts
      batch.update(_firestore.collection('users').doc(currentUserId), {
        'followingCount': FieldValue.increment(-1),
      });
      batch.update(_firestore.collection('users').doc(targetUserId), {
        'followersCount': FieldValue.increment(-1),
      });
    } else {
      // Follow
      batch.set(myFollowingsRef, {'createdAt': FieldValue.serverTimestamp()});
      batch.set(targetFollowersRef, {'createdAt': FieldValue.serverTimestamp()});

      // Increment counts
      batch.update(_firestore.collection('users').doc(currentUserId), {
        'followingCount': FieldValue.increment(1),
      });
      batch.update(_firestore.collection('users').doc(targetUserId), {
        'followersCount': FieldValue.increment(1),
      });
    }

    await batch.commit();
  }
}
