import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../../domain/entities/chat_entity.dart';
import '../../domain/repositories/chat_repository.dart';
import '../models/chat_model.dart';

class FirebaseChatRepository implements ChatRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  @override
  Stream<List<ChatChannelEntity>> getChatChannels(String userId) {
    return _firestore
        .collection('chats')
        .where('participants', arrayContains: userId)
        .orderBy('lastActive', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ChatChannelModel.fromJson(doc.data() as Map<String, dynamic>))
            .toList());
  }

  @override
  Stream<List<MessageEntity>> getMessages(String channelId) {
    return _firestore
        .collection('chats')
        .doc(channelId)
        .collection('messages')
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => MessageModel.fromJson(doc.data() as Map<String, dynamic>))
            .toList());
  }

  @override
  Future<void> sendMessage(
    String channelId,
    MessageEntity message, {
    String? localMediaPath,
  }) async {
    final messageId = _firestore.collection('chats').doc(channelId).collection('messages').doc().id;
    String? mediaUrl = message.mediaUrl;

    // 1. Upload media attachment if exists
    if (localMediaPath != null) {
      final file = File(localMediaPath);
      final ref = _storage.ref().child('chats/$channelId/media/$messageId.dat');
      await ref.putFile(file);
      mediaUrl = await ref.getDownloadURL();
    }

    final newMessageModel = MessageModel(
      id: messageId,
      senderId: message.senderId,
      senderName: message.senderName,
      senderAvatar: message.senderAvatar,
      content: message.content,
      type: message.type,
      mediaUrl: mediaUrl,
      durationSeconds: message.durationSeconds,
      createdAt: DateTime.now(),
      seenBy: [message.senderId],
      replyToMessageId: message.replyToMessageId,
      replyToContent: message.replyToContent,
    );

    // 2. Write message document
    final batch = _firestore.batch();
    
    final messageRef = _firestore
        .collection('chats')
        .doc(channelId)
        .collection('messages')
        .doc(messageId);
    
    batch.set(messageRef, newMessageModel.toJson());

    // 3. Update channel activity header
    final channelRef = _firestore.collection('chats').doc(channelId);
    batch.update(channelRef, {
      'lastMessage': newMessageModel.toJson(),
      'lastActive': FieldValue.serverTimestamp(),
    });

    await batch.commit();
  }

  @override
  Future<ChatChannelEntity> createChatChannel({
    required List<String> participantIds,
    String name = '',
    String avatarUrl = '',
  }) async {
    final channelId = _firestore.collection('chats').doc().id;
    
    // Fetch initial participant details for naming metadata
    final Map<String, String> names = {};
    final Map<String, String> avatars = {};

    for (var uid in participantIds) {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists && doc.data() != null) {
        final data = doc.data()!;
        names[uid] = data['fullName'] ?? 'User';
        avatars[uid] = data['avatarUrl'] ?? '';
      }
    }

    final newChannelModel = ChatChannelModel(
      id: channelId,
      name: name,
      avatarUrl: avatarUrl,
      participants: participantIds,
      participantNames: names,
      participantAvatars: avatars,
      isGroup: participantIds.length > 2,
      lastActive: DateTime.now(),
    );

    await _firestore.collection('chats').doc(channelId).set(newChannelModel.toJson());
    return newChannelModel;
  }

  @override
  Future<void> markMessagesAsSeen(String channelId, String userId) async {
    // Standard approach: Query unseen messages and update
    final snapshot = await _firestore
        .collection('chats')
        .doc(channelId)
        .collection('messages')
        .where('seenBy', whereNotIn: [userId])
        .get();

    if (snapshot.docs.isEmpty) return;

    final batch = _firestore.batch();
    for (var doc in snapshot.docs) {
      batch.update(doc.reference, {
        'seenBy': FieldValue.arrayUnion([userId]),
      });
    }
    await batch.commit();
  }

  @override
  Future<void> setTypingStatus(String channelId, String userId, bool isTyping) async {
    await _firestore.collection('chats').doc(channelId).update({
      'typingUsers': isTyping 
          ? FieldValue.arrayUnion([userId])
          : FieldValue.arrayRemove([userId]),
    });
  }

  @override
  Future<void> deleteMessage(String channelId, String messageId) async {
    await _firestore
        .collection('chats')
        .doc(channelId)
        .collection('messages')
        .doc(messageId)
        .delete();
  }
}
