import 'package:b_t_b/common/widgets/coachWidgets/coachAppBar.dart';
import 'package:b_t_b/common/widgets/coachWidgets/detailBox.dart';
import 'package:b_t_b/features/personalization/controllers/chatController/chatController.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';

import '../../../../common/styles/styledElevatedButton.dart';
import '../../../../utils/constants/colorConstants.dart';
import '../../../personalization/screens/chatScreen/chatTypeScreens/directChatScreen.dart';
import '../../models/refereeModel.dart';

class RefereeDetailView extends StatelessWidget {
  final Referee referee;
  final chatController=Get.put(ChatController());

  RefereeDetailView({Key? key, required this.referee}) : super(key: key);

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
        coachId: referee.id, // Use coach.id from the API
        coachName: referee.displayName,
        coachAvatar: referee.imagePath,
      );

      // Navigate to system chat screen
      Get.to(() => DirectChatScreen(
        chatId: chatId,
        peerId: 'referee_${referee.id}', // System ID
        coachId: referee.id,
        coachName: referee.displayName,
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
      appBar: FootballerAppBar(title: referee.displayName),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            // Profile Card
            Center(child: _buildProfileCard()),
SizedBox(height: 20,),

            // Details Card
            referee.age!=null?Builder(
              builder: (context) => _buildDetailsCard(context),
            ):const SizedBox.shrink(),
            StyledElevatedButton(gradientClr1: kColorConstants.klElevatedGrdClr1, gradientClr2: kColorConstants.klElevatedGrdClr2, btnText: 'Send a message', onPressed: ()=>_startDirectChat(),),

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
              backgroundImage: referee.imagePath.isEmpty
                  ? null
                  : NetworkImage(referee.imagePath),
              child: referee.imagePath.isEmpty
                  ? Icon(
                Icons.person,
                size: 50,
                color: Colors.grey[400],
              )
                  : null,
            ),
            SizedBox(height: 16),
            Text(
              referee.fullName,textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.green[800],
              ),
            ),
            SizedBox(height: 8),
            Text(
              referee.commonName,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
                fontStyle: FontStyle.italic,
              ),
            ),
            SizedBox(height: 8),
            footballerCardDetailScreen(title: 'Referee',boxColor: Colors.green[100],textColor: Colors.green[800],),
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
              'Referee Details',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.green[800],
              ),
            ),
            SizedBox(height: 16),
            if (referee.age != null)
              _buildDetailRow(context, 'Age', '${referee.age} years'),
            if (referee.dateOfBirth != null)
              _buildDetailRow(context, 'Date of Birth', _formatDate(referee.dateOfBirth!)),
            if (referee.height != null)
              _buildDetailRow(context, 'Height', '${referee.height} cm'),
            if (referee.weight != null)
              _buildDetailRow(context, 'Weight', '${referee.weight} kg'),
            if (referee.gender != null)
              _buildDetailRow(context, 'Gender', referee.gender!),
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
}