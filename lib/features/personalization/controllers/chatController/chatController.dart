import 'dart:async';
import 'dart:io';
import 'package:b_t_b/data/repositories/chatRepository/chatRepository.dart';
import 'package:b_t_b/features/personalization/controllers/userController.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/chatModel.dart';
import '../../../../common/widgets/loaders/basicLoaders.dart';
import 'package:uuid/uuid.dart';

class ChatController extends GetxController {
  static ChatController get to => Get.find();

  final _repo = Get.put(ChatRepository());
  final userController = Get.put(UserController());

  // Current chat state
  final RxList<ChatMessage> messages = <ChatMessage>[].obs;
  final RxBool isLoading = false.obs;
  final RxString currentChatId = ''.obs;

  final RxString editingMessageId = ''.obs;
  final RxString editingMessageText = ''.obs;

  //image
  final capturedImage = Rx<File?>(null);
  final RxList<File> currentAttachments = <File>[].obs;
  // user
  final user = FirebaseAuth.instance.currentUser;

  // Initialize a stream for messages for a given chat
  StreamSubscription? _messagesSub;

  void startListeningToChat(String chatId) {
    // unsubscribe if exists
    _messagesSub?.cancel();
    currentChatId.value = chatId;
    _messagesSub = _repo.streamMessages(chatId).listen((list) {
      messages.assignAll(list);
    }, onError: (e) {
      kLoaders.errorSnackBar(title: 'Stream Error', message: e.toString());
    });
  }

  // Method to listen to system chat messages
  void startListeningToSystemChat(String chatId) {
    try {
      final currentUserId = user?.uid;
      if (currentUserId == null) return;

      // Stop any existing listeners
      _messagesSub?.cancel();

      // Listen to messages in the system chat
      _messagesSub = FirebaseFirestore.instance
          .collection('chats')
          .doc(currentUserId)
          .collection('directMessages')
          .doc(chatId)
          .collection('messages')
          .orderBy('timestamp', descending: true)
          .snapshots()
          .listen((snapshot) {
        final messageList = snapshot.docs.map((doc) {
          final data = doc.data();
          return ChatMessage(
            id: doc.id,
            senderId: data['senderId'] ?? '',
            receiverId: data['receiverId'],
            messageType: MessageType.direct,
            content: data['text'] ?? '',
            attachments: List<String>.from(data['attachments'] ?? []),
            timestamp: data['timestamp'] != null
                ? (data['timestamp'] as Timestamp)
                : Timestamp.now(),
            meta: {
              'isSystemMessage': data['isSystemMessage'] ?? false,
              'status': data['status'] ?? 'pending',
              'coachId': data['coachId'],
            },
          );
        }).toList();

        messages.assignAll(messageList);
      }, onError: (e) {
        kLoaders.errorSnackBar(title: 'System Chat Error', message: e.toString());
      });
    } catch (e) {
      kLoaders.errorSnackBar(title: 'System Chat Error', message: e.toString());
    }
  }

  // Combined method to handle both direct and system chats
  void startListeningToChatWithType(String chatId, {bool isSystemChat = false}) {
    if (isSystemChat) {
      startListeningToSystemChat(chatId);
    } else {
      startListeningToChat(chatId);
    }
  }

  @override
  void onClose() {
    _messagesSub?.cancel();
    super.onClose();
  }
// Method to check if message exists and handle accordingly
  Future<void> sendOrUpdateMessage({
    required String chatId,
    required String text,
    required String receiverId,
    required String receiverName,
    List<File>? attachments,
    String? existingMessageId,
    MessageType type = MessageType.direct,
  }) async {
    try {
      isLoading.value = true;

      // If we have an existing message ID, update it
      if (existingMessageId != null && existingMessageId.isNotEmpty) {
        await updateChatText(
          text,
          recipientUserId: receiverId,
          chatId: chatId,
          messageId: existingMessageId,
        );
      } else {
        // Otherwise send new message
        await sendMessage(
          chatId: chatId,
          text: text,
          attachments: attachments,
          receiverId: receiverId,
          type: type, receiverName: receiverName,
        );
      }
    } catch (e) {
      kLoaders.errorSnackBar(title: 'Error', message: 'Failed to process message: $e');
      rethrow;
    } finally {
      isLoading.value = false;
    }
  }

// Method to set editing state
  void setEditingMessage(String messageId, String currentText) {
    editingMessageId.value = messageId;
    editingMessageText.value = currentText;
  }

// Method to clear editing state

// Enhanced updateChatText method
  Future<void> updateChatText(
      String text, {
        required String recipientUserId,
        required String chatId,
        required String messageId,
      }) async {
    try {
      // Prepare data for Firestore
      Map<String, dynamic> updateData = {
        'text': text,
        'updatedAt': FieldValue.serverTimestamp(),
        'isEdited': true,
      };

      // Update Firestore
      await _repo.updateSingleFieldChat(
        recipientUserId: recipientUserId,
        chatId: chatId,
        messageId: messageId,
        updateData: updateData,
      );

      // Also update local state if the message is in the current messages list
      final messageIndex = messages.indexWhere((msg) => msg.id == messageId);
      if (messageIndex != -1) {
        // Create updated message
        final updatedMessage = ChatMessage(
          id: messages[messageIndex].id,
          senderId: messages[messageIndex].senderId,
          receiverId: messages[messageIndex].receiverId,
          messageType: messages[messageIndex].messageType,
          content: text,
          attachments: messages[messageIndex].attachments,
          timestamp: messages[messageIndex].timestamp,
          meta: {
            ...?messages[messageIndex].meta,
            'isEdited': true,
            'updatedAt': Timestamp.now(),
          },
        );

        // Update in reactive list
        messages[messageIndex] = updatedMessage;
      }

      kLoaders.successSnackBar(
        title: 'Success!',
        message: 'Message updated successfully.',
      );
    } catch (e) {
      kLoaders.errorSnackBar(
        title: 'Error',
        message: 'Failed to update message: $e',
      );
      rethrow;
    }
  }
  // Send a message (text + optional attachments)
  void clearEditingState() {
    editingMessageId.value = '';
    editingMessageText.value = '';
  }
// In your sendMessage method, update the ChatMessage creation:
  Future<void> sendMessage({
    required String chatId,
    required String text,
    required String receiverName,
    List<File>? attachments,
    String? receiverId,
    MessageType type = MessageType.direct,
  }) async {
    if (type == MessageType.direct && receiverId != null) {
      // Use the new direct message method for Firebase user chats
      await sendDirectMessage(
        chatId: chatId,
        text: text,
        receiverId: receiverId,
        receiverName: receiverName, // You might want to pass the actual name
        attachments: attachments,
      );
    } else {
      // Keep existing logic for other message types
      // ... your existing sendMessage logic
    }
  }

// Add this helper method to detect file types
  String _getFileType(File file) {
    final extension = file.path.split('.').last.toLowerCase();

    if (['jpg', 'jpeg', 'png', 'gif', 'bmp', 'webp'].contains(extension)) return 'image';
    if (['mp4', 'mov', 'avi', 'wmv', 'flv', 'mkv'].contains(extension)) return 'video';
    if (['mp3', 'wav', 'aac', 'ogg', 'm4a'].contains(extension)) return 'audio';
    if (['pdf'].contains(extension)) return 'pdf';
    if (['doc', 'docx', 'txt', 'ppt', 'pptx', 'xls', 'xlsx', 'zip', 'rar', 'csv'].contains(extension)) {
      return 'document';
    }

    return 'file';
  }

  // Post to newsfeed: each newsfeed can be stored as a chat of type newsFeed
  Future<void> postNewsFeed({required String text, List<File>? attachments,required String receiverName}) async {
    final chatId = 'newsfeed_global';
    await sendMessage(
        chatId: chatId,
        text: text,
        attachments: attachments,
        type: MessageType.newsFeed, receiverName: receiverName
    );
  }

  // Comment on a newsfeed message
  Future<void> commentOnMessage(String chatId, String parentMessageId, String comment) async {
    final commentId = const Uuid().v4();
    final cm = ChatMessage(
      id: commentId,
      senderId: user!.uid,
      receiverId: null,
      messageType: MessageType.newsFeed,
      content: comment,
      attachments: [],
      timestamp: Timestamp.now(),
      meta: {'parentId': parentMessageId},
    );

    // Use comments subcollection or append to existing chat
    await _repo.sendMessage('${chatId}_comments', cm);
  }

  // Load user's chat list
  Stream<QuerySnapshot> getUserChatsStream() {
    return _repo.streamUserChats(user!.uid);
  }

  // Initialize user's chat structure
  Future<void> initializeUserChats() async {
    try {
      await _repo.ensureUserChatCollectionsExist(user!.uid);
    } catch (e) {
      kLoaders.errorSnackBar(title: 'Initialization Error', message: e.toString());
    }
  }

  // Clear current chat
  void clearCurrentChat() {
    _messagesSub?.cancel();
    messages.clear();
    currentChatId.value = '';
  }

  // Method to get Firebase user ID for a coach
  Future<String?> getFirebaseUserIdForCoach(int coachId) async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('coachMappings')
          .doc(coachId.toString())
          .get();

      if (doc.exists) {
        return doc.data()?['firebaseUserId'] as String?;
      }
      return null;
    } catch (e) {
      print('Error getting coach mapping: $e');
      return null;
    }
  }

  Future<String> createOrGetDirectChat({
    required String currentUserId,
    required String peerId,
    required String peerName,
    required String peerAvatar,
  }) async {
    try {
      final chatId = _generateChatId(currentUserId, peerId);

      final chatDocRef = FirebaseFirestore.instance
          .collection('chats')
          .doc(currentUserId)
          .collection('directMessages')
          .doc(chatId);

      final chatDoc = await chatDocRef.get();

      if (!chatDoc.exists) {
        await chatDocRef.set({
          'chatId': chatId,
          'participants': [currentUserId, peerId],
          'title': peerName,
          'avatar': peerAvatar,
          'lastMessage': '',
          'timestamp': FieldValue.serverTimestamp(),
          'unread': false,
          'messageCount': 0,
          'type': 'direct',
          'peerId': peerId,
        });

        final peerChatDocRef = FirebaseFirestore.instance
            .collection('chats')
            .doc(peerId)
            .collection('directMessages')
            .doc(chatId);

        await peerChatDocRef.set({
          'chatId': chatId,
          'participants': [currentUserId, peerId],
          'title': user?.displayName ?? 'User',
          'avatar': user?.photoURL ?? '',
          'lastMessage': '',
          'timestamp': FieldValue.serverTimestamp(),
          'unread': true,
          'messageCount': 0,
          'type': 'direct',
          'peerId': currentUserId,
        });
      }

      return chatId;
    } catch (e) {
      throw Exception('Failed to create chat: $e');
    }
  }

  String _generateChatId(String userId1, String userId2) {
    final sortedIds = [userId1, userId2]..sort();
    return 'direct_${sortedIds[0]}_${sortedIds[1]}';
  }

  // Method to create or get a system chat with a coach
  Future<String> createOrGetSystemChatWithCoach({
    required String currentUserId,
    required int coachId,
    required String coachName,
    required String coachAvatar,
  }) async {
    try {
      final chatId = _generateSystemChatId(currentUserId, coachId);

      final chatDocRef = FirebaseFirestore.instance
          .collection('chats')
          .doc(currentUserId)
          .collection('directMessages')
          .doc(chatId);

      final chatDoc = await chatDocRef.get();

      if (!chatDoc.exists) {
        // Create new system chat document for current user
        await chatDocRef.set({
          'chatId': chatId,
          'participants': [currentUserId],
          'coachId': coachId,
          'title': coachName,
          'avatar': coachAvatar,
          'lastMessage': '',
          'timestamp': FieldValue.serverTimestamp(),
          'unread': false,
          'messageCount': 0,
          'type': 'system_chat',
          'isSystemChat': true,
          'peerId': 'coach_$coachId',
          'peerName': coachName,
          'status': 'pending',
        });

        // Also create a system-wide record for this coach's messages
        final systemChatRef = FirebaseFirestore.instance
            .collection('systemChats')
            .doc('coach_$coachId')
            .collection('messages')
            .doc();

        await systemChatRef.set({
          'chatId': chatId,
          'senderId': currentUserId,
          'senderName': user?.displayName ?? 'User',
          'senderAvatar': user?.photoURL ?? '',
          'coachId': coachId,
          'coachName': coachName,
          'initialMessage': 'User started a conversation',
          'timestamp': FieldValue.serverTimestamp(),
          'status': 'pending',
        });
      }

      return chatId;
    } catch (e) {
      throw Exception('Failed to create system chat: $e');
    }
  }

  String _generateSystemChatId(String userId, int coachId) {
    return 'system_chat_${userId}_coach_$coachId';
  }

  // Method to send message in system chat
  Future<void> sendSystemMessage({
    required String chatId,
    required String text,
    required int coachId,
    required String coachName,
    List<File>? attachments,
  }) async {
    try {
      isLoading.value = true;

      final currentUserId = user?.uid;
      if (currentUserId == null) throw Exception('User not logged in');

      List<String> attachmentUrls = [];

      // Upload attachments if any
      if (attachments != null && attachments.isNotEmpty) {
        attachmentUrls = await _repo.uploadAttachments(
            user!.uid,
            attachments,
            folder: 'SystemChatAttachments'
        );
      }

      final messageId = const Uuid().v4();

      // Create message data
      final messageData = {
        'id': messageId,
        'senderId': currentUserId,
        'text': text,
        'timestamp': FieldValue.serverTimestamp(),
        'type': 'text',
        'chatId': chatId,
        'isSystemMessage': true,
        'coachId': coachId,
        'status': 'pending',
        'attachments': attachmentUrls,
        'senderName': user?.displayName ?? 'User',
      };

      // Add to user's chat messages collection
      await FirebaseFirestore.instance
          .collection('chats')
          .doc(currentUserId)
          .collection('directMessages')
          .doc(chatId)
          .collection('messages')
          .doc(messageId)
          .set(messageData);

      // Update last message in chat document
      await FirebaseFirestore.instance
          .collection('chats')
          .doc(currentUserId)
          .collection('directMessages')
          .doc(chatId)
          .update({
        'lastMessage': text.length > 50 ? '${text.substring(0, 50)}...' : text,
        'timestamp': FieldValue.serverTimestamp(),
        'messageCount': FieldValue.increment(1),
      });

      // Also store in system-wide collection for coach
      await FirebaseFirestore.instance
          .collection('systemChats')
          .doc('coach_$coachId')
          .collection('pendingMessages')
          .doc(messageId)
          .set({
        ...messageData,
        'userName': user?.displayName ?? 'User',
        'userAvatar': user?.photoURL ?? '',
        'coachName': coachName,
        'userChatId': chatId,
      });

      kLoaders.successSnackBar(title: 'Sent', message: 'Message will be delivered when coach joins');

    } catch (e) {
      kLoaders.errorSnackBar(title: 'Send Error', message: e.toString());
      throw Exception('Failed to send system message: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> sendDirectMessage({
    required String chatId,
    required String text,
    required String receiverId,
    required String receiverName,
    List<File>? attachments,
  }) async {
    try {
      isLoading.value = true;

      final currentUserId = user?.uid;
      if (currentUserId == null) throw Exception('User not logged in');

      List<String> attachmentUrls = [];

      // Upload attachments if any
      if (attachments != null && attachments.isNotEmpty) {
        attachmentUrls = await _repo.uploadAttachments(
            user!.uid,
            attachments,
            folder: 'attachments'
        );
      }

      final messageId = const Uuid().v4();

      // Create message data for direct chat
      final messageData = {
        'id': messageId,
        'senderId': currentUserId,
        'receiverId': receiverId,
        'text': text,
        'timestamp': FieldValue.serverTimestamp(),
        'type': 'text',
        'chatId': chatId,
        'isSystemMessage': false,
        'status': 'delivered',
        'attachments': attachmentUrls,
        'senderName': user?.displayName ?? 'User',
      };

      // Add to current user's chat messages collection
      await FirebaseFirestore.instance
          .collection('chats')
          .doc(currentUserId)
          .collection('directMessages')
          .doc(chatId)
          .collection('messages')
          .doc(messageId)
          .set(messageData);

      // Update last message in current user's chat document
      await FirebaseFirestore.instance
          .collection('chats')
          .doc(currentUserId)
          .collection('directMessages')
          .doc(chatId)
          .update({
        'lastMessage': text.length > 50 ? '${text.substring(0, 50)}...' : text,
        'timestamp': FieldValue.serverTimestamp(),
        'messageCount': FieldValue.increment(1),
        'unread': false,
      });

      // Also add to receiver's chat messages collection
      await FirebaseFirestore.instance
          .collection('chats')
          .doc(receiverId)
          .collection('directMessages')
          .doc(chatId)
          .collection('messages')
          .doc(messageId)
          .set(messageData);

      // Update last message in receiver's chat document
      await FirebaseFirestore.instance
          .collection('chats')
          .doc(receiverId)
          .collection('directMessages')
          .doc(chatId)
          .update({
        'lastMessage': text.length > 50 ? '${text.substring(0, 50)}...' : text,
        'timestamp': FieldValue.serverTimestamp(),
        'messageCount': FieldValue.increment(1),
        'unread': true, // Mark as unread for receiver
      });

      kLoaders.successSnackBar(title: 'Sent', message: 'Message delivered');

    } catch (e) {
      kLoaders.errorSnackBar(title: 'Send Error', message: e.toString());
      throw Exception('Failed to send direct message: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // Method to get system chat info
  Future<Map<String, dynamic>?> getSystemChatInfo(String chatId) async {
    try {
      final currentUserId = user?.uid;
      if (currentUserId == null) return null;

      final doc = await FirebaseFirestore.instance
          .collection('chats')
          .doc(currentUserId)
          .collection('directMessages')
          .doc(chatId)
          .get();

      return doc.data();
    } catch (e) {
      print('Error getting system chat info: $e');
      return null;
    }
  }

  // Method to check if a coach has joined and convert system chat to direct chat
  Future<void> convertSystemToDirectChat({
    required String chatId,
    required String currentUserId,
    required String coachFirebaseId,
  }) async {
    try {
      // Get the system chat document
      final systemChatDoc = await FirebaseFirestore.instance
          .collection('chats')
          .doc(currentUserId)
          .collection('directMessages')
          .doc(chatId)
          .get();

      if (!systemChatDoc.exists) return;

      final systemData = systemChatDoc.data()!;
      final coachId = systemData['coachId'];
      final coachName = systemData['title'];
      final coachAvatar = systemData['avatar'];

      // Create proper direct chat
      final directChatId = await createOrGetDirectChat(
        currentUserId: currentUserId,
        peerId: coachFirebaseId,
        peerName: coachName,
        peerAvatar: coachAvatar,
      );

      // Migrate messages from system chat to direct chat
      final messagesSnapshot = await FirebaseFirestore.instance
          .collection('chats')
          .doc(currentUserId)
          .collection('directMessages')
          .doc(chatId)
          .collection('messages')
          .get();

      final batch = FirebaseFirestore.instance.batch();

      for (final messageDoc in messagesSnapshot.docs) {
        final messageData = messageDoc.data();
        batch.set(
          FirebaseFirestore.instance
              .collection('chats')
              .doc(currentUserId)
              .collection('directMessages')
              .doc(directChatId)
              .collection('messages')
              .doc(messageDoc.id),
          {
            ...messageData,
            'isSystemMessage': false,
            'status': 'delivered',
          },
        );
      }

      await batch.commit();

      // Delete the old system chat
      await FirebaseFirestore.instance
          .collection('chats')
          .doc(currentUserId)
          .collection('directMessages')
          .doc(chatId)
          .delete();

      kLoaders.successSnackBar(title: 'Success', message: 'Chat upgraded to direct message');

    } catch (e) {
      kLoaders.errorSnackBar(title: 'Conversion Error', message: e.toString());
    }
  }

  // Check if chat is a system chat
  Future<bool> isSystemChat(String chatId) async {
    try {
      final currentUserId = user?.uid;
      if (currentUserId == null) return false;

      final doc = await FirebaseFirestore.instance
          .collection('chats')
          .doc(currentUserId)
          .collection('directMessages')
          .doc(chatId)
          .get();

      return doc.data()?['isSystemChat'] == true;
    } catch (e) {
      return false;
    }
  }
}