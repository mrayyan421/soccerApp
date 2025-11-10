import 'package:b_t_b/common/widgets/coachWidgets/coachAppBar.dart';
import 'package:b_t_b/features/personalization/controllers/chatController/chatController.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';

import '../../../../common/styles/styledElevatedButton.dart';
import '../../../../common/widgets/coachWidgets/detailBox.dart';
import '../../../../utils/constants/colorConstants.dart';
import '../../../personalization/controllers/userController.dart';
import '../../../personalization/screens/chatScreen/chatTypeScreens/directChatScreen.dart';
import '../../models/playerModel.dart';

class PlayerDetailView extends StatelessWidget {
  final Player player;
  final chatController=Get.put(ChatController());

  PlayerDetailView({Key? key, required this.player}) : super(key: key);

  Future<void> _startDirectChat() async {
    try {
      // Get current user ID
      final currentUserId = chatController.user?.uid;
      if (currentUserId == null) {
        Get.snackbar('Error', 'Please login to send messages');
        return;
      }

      // For coaches from third-party API, we always create system chats
      final chatId = await chatController.createOrGetSystemChatWithCoach(
        currentUserId: currentUserId,
        coachId: player.id, // Use coach.id from the API
        coachName: player.displayName,
        coachAvatar: player.imagePath,
      );

      // Navigate to system chat screen
      Get.to(() => DirectChatScreen(
        chatId: chatId,
        peerId: 'player_${player.id}', // System ID
        coachId: player.id,
        coachName: player.displayName,
        isSystemChat: true, // This is a system chat
      ));

    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to start chat: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: FootballerAppBar(title: player.displayName),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            // Profile Card
            _buildProfileCard(),
            SizedBox(height: 20),

            // Details Card
            Builder(
              builder: (context) => _buildDetailsCard(context),
            ),
            StyledElevatedButton(gradientClr1: kColorConstants.klElevatedGrdClr1, gradientClr2: kColorConstants.klElevatedGrdClr2, btnText: 'Send a message', onPressed: ()=>_startDirectChat(),)


            // Additional Player Info Card
            // todo:for API testing
        /*if (player.positionId != null || player.typeId != null)
              Builder(
                builder: (context) => _buildPlayerInfoCard(context),
              ),*/
          ],
        ),
      ),
    );
  }

  Widget _buildProfileCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            CircleAvatar(
              radius: 60,
              backgroundColor: Colors.grey[200],
              backgroundImage: player.imagePath.isEmpty
                  ? null
                  : NetworkImage(player.imagePath),
              child: player.imagePath.isEmpty
                  ? Icon(
                Icons.person,
                size: 50,
                color: Colors.grey[400],
              )
                  : null,
            ),
            SizedBox(height: 16),
            Text(
              player.commonName,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.orange[800],
              ),
            ),
            SizedBox(height: 8),
            Text(
              player.fullName,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
                fontStyle: FontStyle.italic,
              ),
            ),
            SizedBox(height: 8),
            footballerCardDetailScreen(title: 'Player', boxColor: Colors.orange[100],textColor: Colors.orange[800],),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailsCard(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Player Details',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.orange[800],
              ),
            ),
            SizedBox(height: 16),
            if (player.age != null)
              _buildDetailRow(context, 'Age', '${player.age} years'),
            if (player.dateOfBirth != null)
              _buildDetailRow(context, 'Date of Birth', _formatDate(player.dateOfBirth!)),
            if (player.height != null)
              _buildDetailRow(context, 'Height', '${player.height} cm'),
            if (player.weight != null)
              _buildDetailRow(context, 'Weight', '${player.weight} kg'),
            if (player.gender != null)
              _buildDetailRow(context, 'Gender', player.gender!),
          ],
        ),
      ),
    );
  }


  Widget _buildDetailRow(BuildContext context, String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                fontWeight: FontWeight.w400,
                fontSize: 19,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                fontWeight: FontWeight.w200,
                fontSize: 18,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(String date) {
    try {
      final dateTime = DateTime.parse(date);
      return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
    } catch (e) {
      return date;
    }
  }

  /*// Helper method to get position name from ID (you can expand this)
  String _getPositionName(int? positionId) {
    if (positionId == null) return 'Unknown';

    // You can create a map of position IDs to names
    final positionMap = {
      1: 'Goalkeeper',
      2: 'Defender',
      3: 'Midfielder',
      4: 'Forward',
      25: 'Centre Back', // Common position IDs
      // Add more position mappings as needed
    };

    return positionMap[positionId] ?? 'Position $positionId';
  }

  // Helper method to get player type from ID
  String _getPlayerType(int? typeId) {
    if (typeId == null) return 'Unknown';

    final typeMap = {
      25: 'Outfield Player',
      // Add more type mappings as needed
    };

    return typeMap[typeId] ?? 'Type $typeId';
  }*/
}

