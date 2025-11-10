import 'dart:ui';

import 'package:b_t_b/common/widgets/commonWidgets/chatWidgets/areaChatWidgets/areaLanding.dart';
import 'package:b_t_b/common/widgets/commonWidgets/chatWidgets/newsFeedWidgets/newsFeedLanding.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

import '../../../../common/widgets/commonWidgets/chatWidgets/directChatWidgets/avatarWidget.dart';
import '../../../../data/repositories/chatRepository/chatRepository.dart';
import '../../controllers/chatController/chatController.dart';
import 'chatTypeScreens/areaChatScreen.dart';
import 'chatTypeScreens/directChatScreen.dart';
import 'chatTypeScreens/globulTextScreen.dart';

class ChatListScreen extends StatefulWidget {
  @override
  _ChatListScreenState createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  final controller = Get.put(ChatController());
  final repo = ChatRepository();
  bool _showNotifications = false;

  void _toggleNotifications() {
    setState(() {
      _showNotifications = !_showNotifications;
    });
  }

  @override
  Widget build(BuildContext context) {
    final uid = controller.user?.uid ?? '';
    repo.ensureUserChatCollectionsExist(uid);

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(
          'Globul Text',
          style: Theme.of(context).textTheme.headlineLarge!.copyWith(fontSize: 36),
        ),
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.blue[800],
        actions: [
          // Notification Icon Button
          IconButton(
            icon: Stack(
              children: [
                Icon(Icons.notifications_outlined, color: Colors.blue[800]),
                Positioned(
                  right: 0,
                  top: 0,
                  child: Container(
                    padding: EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    constraints: BoxConstraints(
                      minWidth: 16,
                      minHeight: 16,
                    ),
                    child: Text(
                      '4',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              ],
            ),
            onPressed: _toggleNotifications,
          ),
        ],
      ),
      body: Stack(
        children: [
          // Main content
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                _buildHeader(),
                const SizedBox(height: 24),
                Expanded(
                  child: ListView(
                    children: [
                      _buildChatSection(
                        iconNeeded: true,
                        context,
                        uid,
                        title: 'Direct Messages',
                        subtitle: 'Private conversations',
                        icon: Icons.chat_bubble_outline,
                        iconColor: Colors.blue,
                        gradient: const LinearGradient(
                          colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
                        ),
                        subcollection: 'directMessages',
                        onTap: (chatId, data) {
                          final participants = List<String>.from(data['participants'] ?? []);
                          final peerId = participants.firstWhereOrNull((p) => p != uid);
                          if (peerId != null) {
                            Get.to(() => DirectChatScreen(chatId: chatId, peerId: peerId));
                          }
                        },
                          onLongTap: (){}
                      ),
                      const SizedBox(height: 16),
                      _buildChatSection(
                        iconNeeded: false,
                        context,
                        uid,
                        title: 'Area Messages',
                        subtitle: 'Local community chat',
                        icon: Icons.location_on_outlined,
                        iconColor: Colors.green,
                        gradient: const LinearGradient(
                          colors: [Color(0xFF11998E), Color(0xFF38EF7D)],
                        ),
                        subcollection: 'areaMessages',
                        onTap: (chatId, data) {
                          print(chatId);
                          // Get.to(() => AreaChatScreen(chatId: chatId, areaId: areaId));
                        },
                        onLongTap: ()=>Get.to(()=>ArealandingScreen(),transition: Transition.downToUp)
                      ),
                      const SizedBox(height: 16),
                      _buildChatSection(
                        iconNeeded: false,
                        context,
                        uid,
                        title: 'News Feed',
                        subtitle: 'Public interactions',
                        icon: Icons.newspaper_outlined,
                        iconColor: Colors.orange,
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFF9A9E), Color(0xFFFAD0C4)],
                        ),
                        subcollection: 'newsFeed',
                        onTap: (chatId, data) {
                          print(chatId);
                        },
                          onLongTap:()=>Get.to(() => const GlobulTextLandingScreen(),transition: Transition.leftToRightWithFade)

                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Notification Overlay with Blur
          if (_showNotifications) _buildNotificationOverlay(),
        ],
      ),
    );
  }

  Widget _buildNotificationOverlay() {
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 5.0, sigmaY: 5.0),
      child: Container(
        color: Colors.black.withOpacity(0.3),
        child: Column(
          children: [
            // Custom App Bar for Notifications
            Container(
              height: kToolbarHeight + MediaQuery.of(context).padding.top,
              padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: Icon(Icons.arrow_back, color: Colors.blue[800]),
                    onPressed: _toggleNotifications,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Notifications',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue[800],
                    ),
                  ),
                  Spacer(),
                  Padding(
                    padding: const EdgeInsets.only(right: 16.0),
                    child: Text(
                      'All',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.blue[800],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Notification Content
            Expanded(
              child: Container(
                margin: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // Notification Header Tabs
                    Container(
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        border: Border(bottom: BorderSide(color: Colors.grey[300]!)),
                      ),
                      child: Row(
                        children: [
                          Text(
                            'All',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.blue[800],
                            ),
                          ),
                          SizedBox(width: 20),
                          Text(
                            'Unread',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Notification List
                    Expanded(
                      child: ListView(
                        padding: EdgeInsets.all(0),
                        children: [
                          _buildNotificationItem(
                            title: 'Beart sale',
                            subtitle: 'Replied to your message.',
                            time: '3 min',
                            isUnread: true,
                          ),
                          _buildNotificationItem(
                            title: 'Mart d suza',
                            subtitle: 'is your nearby check his message.',
                            time: '1 min',
                            isUnread: true,
                          ),
                          _buildNotificationItem(
                            title: 'How look love pho pic?',
                            subtitle: '',
                            time: '2 min',
                            isUnread: true,
                          ),
                          _buildNotificationItem(
                            title: 'It makes around here and you can\'t forget football club to come up home due into the next big get back on this game.',
                            subtitle: '',
                            time: '3 min',
                            isUnread: false,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationItem({
    required String title,
    required String subtitle,
    required String time,
    required bool isUnread,
  }) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey[200]!)),
        color: isUnread ? Colors.blue[50] : Colors.transparent,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Unread indicator
          Container(
            width: 8,
            height: 8,
            margin: EdgeInsets.only(top: 6, right: 12),
            decoration: BoxDecoration(
              color: isUnread ? Colors.blue : Colors.transparent,
              shape: BoxShape.circle,
            ),
          ),

          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: isUnread ? FontWeight.bold : FontWeight.w500,
                    fontSize: 16,
                    color: Colors.grey[800],
                  ),
                ),
                if (subtitle.isNotEmpty) ...[
                  SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 14,
                    ),
                  ),
                ],
              ],
            ),
          ),

          // Time
          Text(
            time,
            style: TextStyle(
              color: Colors.grey[500],
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  // Keep all your existing methods (_buildHeader, _buildChatSection, _showChatListDialog, etc.)
  // They remain unchanged from your original code

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Chat Categories',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.grey[700],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Choose a category to start chatting',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChatSection(
      BuildContext context,
      String uid, {
        required String title,
        required String subtitle,
        IconData? icon,
        required bool iconNeeded,
        required Color iconColor,
        required Gradient gradient,
        required String subcollection,
        required Function(String, Map<String, dynamic>) onTap,
        required VoidCallback onLongTap
      }) {
    return Container(
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => iconNeeded == true ? _showChatListDialog(context, uid, subcollection, title, onTap) : null,
          onLongPress: onLongTap,
          child: Container(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: Colors.white, size: 24),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('chats')
                        .doc(uid)
                        .collection(subcollection)
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return const Text(
                          '0',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        );
                      }

                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        );
                      }

                      final count = snapshot.data?.docs.length ?? 0;

                      // For News Feed, show the total number of posts
                      return Text(
                        '$count',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showChatListDialog(
      BuildContext context,
      String uid,
      String subcollection,
      String title,
      Function(String, Map<String, dynamic>) onTap,
      ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.8,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(25),
            topRight: Radius.circular(25),
          ),
        ),
        child: Column(
          children: [
            // Drag handle
            Container(
              margin: const EdgeInsets.only(top: 12, bottom: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            // Header
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: _buildChatList(uid, subcollection, onTap),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChatList(
      String uid,
      String subcollection,
      Function(String, Map<String, dynamic>) onTap,
      ) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('chats')
          .doc(uid)
          .collection(subcollection)
          .orderBy('timestamp', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.chat_bubble_outline,
                  size: 64,
                  color: Colors.grey[300],
                ),
                const SizedBox(height: 16),
                Text(
                  'No conversations yet',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[500],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Start a new conversation!',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[400],
                  ),
                ),
              ],
            ),
          );
        }

        final docs = snapshot.data!.docs;
        return ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: docs.length,
          separatorBuilder: (context, index) => Divider(
            height: 1,
            color: Colors.grey[200],
          ),
          itemBuilder: (context, index) {
            final d = docs[index];
            final data = d.data() as Map<String, dynamic>? ?? {};
            final chatId = d.id;

            return _buildChatListItem(
              context,
              data,
              chatId,
              onTap,
            );
          },
        );
      },
    );
  }

  Widget _buildChatListItem(
      BuildContext context,
      Map<String, dynamic> data,
      String chatId,
      Function(String, Map<String, dynamic>) onTap,
      ) {
    final hasUnread = data['unread'] == true;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            Navigator.pop(context); // Close the bottom sheet
            onTap(chatId, data);
          },
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: hasUnread ? Colors.blue[50] : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Stack(
                  children: [
                    AvatarWidget(
                      imageUrl: data['avatar'] ?? '',
                      // size: 50,
                    ),
                    if (hasUnread)
                      Positioned(
                        right: 0,
                        top: 0,
                        child: Container(
                          width: 12,
                          height: 12,
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        data['title'] ?? 'Chat',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: hasUnread ? FontWeight.bold : FontWeight.w500,
                          color: hasUnread ? Colors.blue[800] : Colors.black87,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        data['lastMessage'] ?? 'No messages yet',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      _formatTimestamp(data['timestamp']),
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[500],
                      ),
                    ),
                    if (data['messageCount'] != null) ...[
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.blue,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          data['messageCount'].toString(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatTimestamp(dynamic timestamp) {
    if (timestamp is Timestamp) {
      final date = timestamp.toDate();
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final yesterday = DateTime(now.year, now.month, now.day - 1);
      final messageDate = DateTime(date.year, date.month, date.day);

      if (messageDate == today) {
        return DateFormat('HH:mm').format(date);
      } else if (messageDate == yesterday) {
        return 'Yesterday';
      } else {
        return DateFormat('MMM dd').format(date);
      }
    }
    return '';
  }
}