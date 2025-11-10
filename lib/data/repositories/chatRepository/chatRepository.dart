import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/services.dart';

import '../../../features/personalization/models/chatModel.dart';
import '../authenticationRepository/authenticationRepository.dart';

class ChatRepository {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  CollectionReference chatCollection() => _db.collection('Chats');

  // Create or update chat metadata
  Future<void> ensureChat(String chatId, Map<String, dynamic> data) async {
    final ref = chatCollection().doc(chatId);
    await ref.set(data, SetOptions(merge: true));
  }

  // Save message - FIXED: Now accepts ChatMessage object
  Future<void> sendMessage(String chatId, ChatMessage message) async {
    try {
      await _db
          .collection('chats')
          .doc(chatId)
          .collection('messages')
          .doc(message.id)
          .set(message.toMap());

      print('✅ Message sent to chat: $chatId');
    } catch (e) {
      print('❌ Failed to send message: $e');
      rethrow;
    }
  }

  // Stream messages for a chat
  Stream<List<ChatMessage>> streamMessages(String chatId, {int limit = 50}) {
    final currentUserId = FirebaseAuth.instance.currentUser?.uid;
    final messagesRef = FirebaseFirestore.instance
        .collection('chats')
        .doc(currentUserId)
        .collection('directMessages')
        .doc(chatId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .limit(limit);

    return messagesRef.snapshots().map((snap) =>
        snap.docs.map((doc) {
          // Get the data and include the document ID
          final data = doc.data();
          // Merge the document ID with the data
          return ChatMessage.fromFirestore({...data, 'id': doc.id});
        }).toList()
    );
  }

  // Upload attachments: returns list of download URLs
  Future<List<String>> uploadAttachments(String userId, List<File> files, {String folder = 'ChatAttachments'}) async {
    final List<String> urls = [];
    for (final file in files) {
      final fileName = '${DateTime.now().millisecondsSinceEpoch}_${file.path.split('/').last}';
      final ref = _storage.ref().child('attachments').child(userId).child(folder).child(fileName);
      final uploadTask = await ref.putFile(file);
      final url = await ref.getDownloadURL();
      urls.add(url);
    }
    return urls;
  }

  // Create notification
  Future<void> createNotification(String userId, Map<String, dynamic> payload) async {
    final ref = _db.collection('Notifications').doc(userId).collection('items').doc();
    await ref.set({
      ...payload,
      'createdAt': Timestamp.now(),
      'seen': false,
    });
  }

  /// Stream all messages (merged from all three types)
  Stream<QuerySnapshot> streamUserChats(String userId) {
    return _db
        .collection('chats')
        .doc(userId)
        .collection('directMessages')
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  Stream<int> getNewsFeedPostCount(String userId) {
    return _db
        .collection('chats')
        .doc(userId)
        .collection('newsFeed')
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }
  /// Ensures that the user's chat structure exists.
  /// Creates /chats/{userId}/ with subcollections if not already present.
  Future<void> ensureUserChatCollectionsExist(String userId) async {
    try {
      final userChatRef = _db.collection('chats').doc(userId);

      final userDoc = await userChatRef.get();
      if (!userDoc.exists) {
        await userChatRef.set({
          'createdAt': FieldValue.serverTimestamp(),
          'userId': userId,
        });
      }

      for (final sub in ['directMessages', 'areaMessages', 'newsFeed']) {
        final subRef = userChatRef.collection(sub);
        final snapshot = await subRef.limit(1).get();
        if (snapshot.docs.isEmpty) {
          await subRef.doc('_init').set({
            'system': true,
            'createdAt': FieldValue.serverTimestamp(),
            'note': 'Initialized $sub',
          });
        }
      }
    } catch (e) {
      print('❌ Failed to ensure user chat structure: $e');
      rethrow;
    }
  }
// new methods for create to update conversion
  /// Updates a single field/fields in a user doc in 'Users chat collection (direct chat)' collection.
  Future<void> updateSingleFieldChat({
    required String recipientUserId,
    required String chatId,
    required String messageId,
    required Map<String, dynamic> updateData,
  }) async {
    try {
      final currentUserId = AuthenticationRepository.instance.authUser?.uid;
      if (currentUserId == null) {
        throw Exception('User not authenticated');
      }

      // Path: chats/{currentUserId}/directMessages/{chatId}/messages/{messageId}
      await _db
          .collection('chats')
          .doc(currentUserId)
          .collection('directMessages')
          .doc(chatId)
          .collection('messages')
          .doc(messageId)
          .update(updateData);

      print('✅ Field updated successfully in message: $messageId');
    } on FirebaseException catch (e) {
      throw Exception('Firebase error: ${e.message}');
    } on FormatException catch (_) {
      throw Exception('Format error occurred');
    } on PlatformException catch (e) {
      throw Exception('Platform error: ${e.message}');
    } catch (e) {
      throw Exception('Something went wrong. Please try again: $e');
    }
  }

  // Helper method to get subcollection name from MessageType enum
  String _getSubcollectionFromMessageType(MessageType type) {
    switch (type) {
      case MessageType.direct:
        return 'directMessages';
      case MessageType.area:
        return 'areaMessages';
      case MessageType.newsFeed:
        return 'newsFeed';
      default:
        return 'directMessages';
    }
  }
}