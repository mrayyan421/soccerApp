import 'dart:io';
import 'package:b_t_b/features/personalization/controllers/chatController/chatController.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../../common/widgets/commonWidgets/chatWidgets/directChatWidgets/chatAppBar.dart';
import '../../../../../common/widgets/commonWidgets/chatWidgets/directChatWidgets/messageInput.dart';
import '../../../../../common/widgets/commonWidgets/chatWidgets/directChatWidgets/messageTile.dart';
import '../../../models/chatModel.dart';

class DirectChatScreen extends StatefulWidget {
  final String chatId;
  final String peerId;
  final int? coachId;
  final String coachName;
  final String peerName;
  final bool isSystemChat;

  const DirectChatScreen({
    Key? key,
    required this.chatId,
    required this.peerId,
    this.coachId,
    this.coachName = '',
    this.peerName = '',
    this.isSystemChat = false,
  }) : super(key: key);

  @override
  State<DirectChatScreen> createState() => _DirectChatScreenState();
}

class _DirectChatScreenState extends State<DirectChatScreen> {
  final ChatController controller = Get.put(ChatController());

  @override
  void initState() {
    super.initState();
    // Initialize the chat listener when screen loads
    if (widget.isSystemChat) {
      controller.startListeningToSystemChat(widget.chatId);
    } else {
      controller.startListeningToChat(widget.chatId);
    }
  }

  @override
  void dispose() {
    // Clean up listeners when screen is disposed
    controller.clearCurrentChat();
    super.dispose();
  }

  // Function to handle camera capture
  Future<void> _captureImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.camera);
    if (pickedFile != null) {
      final imageFile = File(pickedFile.path);
      controller.capturedImage.value = imageFile;
    }
  }

  // Function to handle gallery selection
  Future<void> _pickImageFromGallery() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      final imageFile = File(pickedFile.path);
      controller.capturedImage.value = imageFile;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isSystemChat) {
      return _buildSystemChatScreen(context);
    } else {
      return _buildDirectChatScreen(context);
    }
  }

  Widget _buildSystemChatScreen(BuildContext context) {
    return Scaffold(
      appBar: ChatAppBar(coachName: widget.coachName),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(12),
            color: Colors.orange[50],
            child: Row(
              children: [
                Icon(Icons.info_outline, color: Colors.orange[800], size: 16),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'This coach is not on the platform yet. Your messages will be delivered when they join.',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.orange[800],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Obx(() {
              final msgs = controller.messages;
              if (msgs.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.person_outline, size: 64, color: Colors.grey[300]),
                      SizedBox(height: 16),
                      Text('Send a message to this coach', style: TextStyle(color: Colors.grey[500])),
                      Text('They will receive it when they join', style: TextStyle(color: Colors.grey[400], fontSize: 12)),
                    ],
                  ),
                );
              }
              return ListView.builder(
                reverse: true,
                itemCount: msgs.length,
                itemBuilder: (_, idx) {
                  final message = msgs[idx];
                  final isMe = message.senderId == controller.user!.uid;
                  return GestureDetector(
                    onLongPress: () {
                      if (isMe) {
                        controller.setEditingMessage(message.id, message.content);
                      }
                    },
                    child: MessageTile(message: message, isMe: isMe),
                  );
                },
              );
            }),
          ),
          Obx(() => MessageInput(
            onSend: (text, attachments) {
              if (widget.coachId != null) {
                // Check if editing or sending new message
                if (controller.editingMessageId.value.isNotEmpty) {
                  // Update existing message (text only for system chat)
                  controller.updateChatText(
                    text,
                    recipientUserId: widget.peerId,
                    chatId: widget.chatId,
                    messageId: controller.editingMessageId.value,
                  );
                  controller.clearEditingState();
                } else {
                  // Send new message with attachments - USE sendSystemMessage for coaches
                  controller.sendSystemMessage(
                    chatId: widget.chatId,
                    text: text,
                    coachId: widget.coachId!,
                    coachName: widget.coachName,
                    attachments: attachments,
                  );
                }
                controller.capturedImage.value = null;
              }
            },
            loading: controller.isLoading.value,
            onTap2: _captureImage,
            onTap3: _pickImageFromGallery,
            selectedImage: controller.capturedImage.value,
            editingText: controller.editingMessageId.value.isNotEmpty
                ? controller.editingMessageText.value
                : null,
            onCancelEdit: controller.clearEditingState,
          )),
        ],
      ),
    );
  }

  Widget _buildDirectChatScreen(BuildContext context) {
    return Scaffold(
      appBar: ChatAppBar(coachName: widget.peerName), // Use peerName for direct chats
      body: Column(
        children: [
          Expanded(
            child: Obx(() {
              final msgs = controller.messages;
              if (msgs.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.person_outline, size: 64, color: Colors.grey[300]),
                      SizedBox(height: 16),
                      Text('Send a message here', style: TextStyle(color: Colors.grey[500])),
                    ],
                  ),
                );
              }
              return ListView.builder(
                reverse: true,
                itemCount: msgs.length,
                itemBuilder: (_, idx) {
                  final message = msgs[idx];
                  final isMe = message.senderId == controller.user!.uid;
                  return GestureDetector(
                    onLongPress: () {
                      if (isMe) {
                        controller.setEditingMessage(message.id, message.content);
                      }
                    },
                    child: MessageTile(message: message, isMe: isMe),
                  );
                },
              );
            }),
          ),
          Obx(() => MessageInput(
            onSend: (text, attachments) {
              // Check if editing or sending new message
              if (controller.editingMessageId.value.isNotEmpty) {
                // Update existing message (text only when editing)
                controller.updateChatText(
                  text,
                  recipientUserId: widget.peerId,
                  chatId: widget.chatId,
                  messageId: controller.editingMessageId.value,
                );
                controller.clearEditingState();
              } else {
                // Send new message with attachments - USE sendDirectMessage for Firebase users
                controller.sendDirectMessage(
                  chatId: widget.chatId,
                  text: text,
                  attachments: attachments,
                  receiverId: widget.peerId,
                  receiverName: widget.peerName, // Use peerName here too
                );
              }
              controller.capturedImage.value = null;
            },
            loading: controller.isLoading.value,
            onTap2: _captureImage,
            onTap3: _pickImageFromGallery,
            selectedImage: controller.capturedImage.value,
            editingText: controller.editingMessageId.value.isNotEmpty
                ? controller.editingMessageText.value
                : null,
            onCancelEdit: controller.clearEditingState,
          )),
        ],
      ),
    );
  }
}