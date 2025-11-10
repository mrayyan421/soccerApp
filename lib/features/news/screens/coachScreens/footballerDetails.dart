import 'package:b_t_b/common/styles/styledElevatedButton.dart';
import 'package:b_t_b/common/widgets/coachWidgets/coachAppBar.dart';
import 'package:b_t_b/common/widgets/coachWidgets/detailBox.dart';
import 'package:b_t_b/features/authentication/models/userModels/userModel.dart';
import 'package:b_t_b/features/personalization/controllers/chatController/chatController.dart';
import 'package:b_t_b/features/personalization/controllers/userController.dart';
import 'package:b_t_b/features/personalization/screens/chatScreen/chatTypeScreens/directChatScreen.dart';
import 'package:b_t_b/utils/constants/colorConstants.dart';
import 'package:b_t_b/utils/constants/size.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';

import '../../../personalization/models/addressModel.dart';
import '../../models/refereeModel.dart';

class FootballerDetailView extends StatelessWidget {
  final UserModel user;
  final AddressModel userAddress;

  const FootballerDetailView({Key? key, required this.user, required this.userAddress}) : super(key: key);

  Future<void> _startDirectChat() async {
    try {
      // Get current user ID
      final currentUserId = UserController.instance.user.value.uid;
      if (currentUserId == null) {
        Get.snackbar('Error', 'Please login to send messages');
        return;
      }

      // Check if we're trying to chat with ourselves
      if (currentUserId == user.uid) {
        Get.snackbar('Error', 'You cannot send a message to yourself');
        return;
      }

      // For Firebase users, create a direct chat (not system chat)
      final chatId = await ChatController().createOrGetDirectChat(
        currentUserId: currentUserId,
        peerId: user.uid,
        peerName: '${user.firstName} ${user.lastName}',
        peerAvatar: user.profilePic ?? '',
      );

      // Navigate to direct chat screen
      Get.to(() => DirectChatScreen(
        chatId: chatId,
        peerId: user.uid,
        peerName: '${user.firstName} ${user.lastName}', // Use peerName for Firebase users
        isSystemChat: false,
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
      appBar: FootballerAppBar(title: user.firstName),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            // Profile Card
            Center(child: _buildProfileCard()),
            SizedBox(height: 20),

            // Details Card
            user.weight!=null?Builder(
              builder: (context) => _buildDetailsCard(context),
            ):const SizedBox.shrink(),
            SizedBox(height: kSizes.largePadding,),
            if(UserController.instance.user.value.uid != user.uid)
            StyledElevatedButton(gradientClr1: kColorConstants.klElevatedGrdClr1, gradientClr2: kColorConstants.klElevatedGrdClr2, btnText: 'Send a message', onPressed: ()=>_startDirectChat(),)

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
              backgroundImage: user.profilePic!.isEmpty
                  ? null
                  : NetworkImage(user.profilePic!),
              child: user.profilePic!.isEmpty
                  ? Icon(
                Icons.person,
                size: 50,
                color: Colors.grey[400],
              )
                  : null,
            ),
            SizedBox(height: 16),
            Text(
              user.firstName,textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.green[800],
              ),
            ),
            SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  user.firstName,textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.green[800],
                  ),
                ),
                SizedBox(width: 20,),
                Text(
                  user.lastName,textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.green[800],
                  ),
                ),
              ],
            ),
            SizedBox(height: 8),
            footballerCardDetailScreen(title: user.role,boxColor: Colors.black45,textColor: Colors.blueGrey,),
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
              'Footballer Details',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.green[800],
              ),
            ),
            SizedBox(height: 16),
            if (user.gender != null)
              _buildDetailRow(context, 'Gender', user.gender),
            if (user.dob!= null)
              _buildDetailRow(context, 'Date of Birth', _formatDate(user.dob!.toIso8601String())),
            if (user.height != null)
              _buildDetailRow(context, 'Height', '${user.height}'),
            if (user.weight != null)
              _buildDetailRow(context, 'Weight', '${user.weight}'),
            if(userAddress.country!=null)
              _buildDetailRow(context, 'Country', userAddress.country)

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