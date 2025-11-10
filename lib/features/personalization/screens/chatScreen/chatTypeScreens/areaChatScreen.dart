import 'dart:io';
import 'package:b_t_b/features/personalization/controllers/chatController/chatController.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../common/widgets/commonWidgets/chatWidgets/directChatWidgets/messageInput.dart';
import '../../../../../common/widgets/commonWidgets/chatWidgets/directChatWidgets/messageTile.dart';
import '../../../models/chatModel.dart';

class AreaChatScreen extends StatelessWidget {
  final String chatId;
  final String areaId;
  AreaChatScreen({Key? key, required this.chatId, required this.areaId}) : super(key: key);

  final controller = Get.put(ChatController());



  @override
  Widget build(BuildContext context) {
    controller.startListeningToChat(chatId);

    return Scaffold(
      appBar: AppBar(title: Text('Chat')),
      body: Column(
        children: [
          Expanded(
            child: Obx(() {
              final msgs = controller.messages;
              if (msgs.isEmpty) {
                return Center(child: Text('No messages yet, say hi!'));
              }
              return ListView.builder(
                reverse: true,
                itemCount: msgs.length,
                itemBuilder: (_, idx) {
                  final message = msgs[idx];
                  final isMe = message.senderId == controller.user!.uid;
                  return MessageTile(message: message, isMe: isMe);
                },
              );
            }),
          ),
          MessageInput(onSend: (text, attachments) {
            controller.sendMessage(chatId: chatId, text: text, attachments: attachments, receiverId: areaId, type: MessageType.area, receiverName: '');
          }, loading: controller.isLoading.value,  onTap2: () {  }, onTap3: () {  }, ),
        ],
      ),
    );
  }
}
