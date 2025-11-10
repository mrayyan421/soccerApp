import 'package:b_t_b/common/widgets/coachWidgets/coachAppBar.dart';
import 'package:b_t_b/features/personalization/controllers/chatController/chatController.dart';
import 'package:b_t_b/features/personalization/screens/chatScreen/chatTypeScreens/directChatScreen.dart';
import 'package:b_t_b/utils/constants/colorConstants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/styles/styledElevatedButton.dart';
import '../../../../common/widgets/coachWidgets/detailBox.dart';
import '../../../../data/services/countryService.dart';
import '../../../../utils/constants/size.dart';
import '../../models/coachModel.dart';

class CoachDetailView extends StatelessWidget {
  final Coach coach;
  final chatController = Get.put(ChatController());

  CoachDetailView({Key? key, required this.coach}) : super(key: key);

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
        coachId: coach.id, // Use coach.id from the API
        coachName: coach.displayName,
        coachAvatar: coach.imagePath,
      );

      // Navigate to system chat screen
      Get.to(() => DirectChatScreen(
        chatId: chatId,
        peerId: 'coach_${coach.id}', // System ID
        coachId: coach.id,
        coachName: coach.displayName,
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
    final countryService = Get.put(CountryService());

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: FootballerAppBar(title: coach.displayName),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildProfileCard(),
            SizedBox(height: kSizes.smallPadding),
            Builder(
              builder: (context) => _buildDetailsCard(context, countryService),
            ),
            SizedBox(height: kSizes.smallPadding),
            StyledElevatedButton(
              gradientClr1: kColorConstants.klElevatedGrdClr1,
              gradientClr2: kColorConstants.klElevatedGrdClr2,
              btnText: 'Send a message',
              onPressed: _startDirectChat,
            )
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
              backgroundImage: coach.hasImage ? NetworkImage(coach.imagePath) : null,
              child: !coach.hasImage
                  ? Icon(
                Icons.person,
                size: 50,
                color: Colors.grey[400],
              )
                  : null,
            ),
            SizedBox(height: 16),
            Text(
              coach.fullName,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.blue[800],
              ),
            ),
            SizedBox(height: 8),
            Text(
              coach.commonName,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(height: 8),
            footballerCardDetailScreen(
              title: 'Coach',
              boxColor: Colors.red[200],
              textColor: Colors.red[800],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailsCard(BuildContext context, CountryService countryService) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Coach Details',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.blue[800],
              ),
            ),
            SizedBox(height: 16),
            _buildDetailRow(context, 'Age', '${coach.age} years'),
            _buildDetailRow(context, 'Date of Birth', _formatDate(coach.dateOfBirth)),
            _buildDetailRow(
                context,
                'Country',
                countryService.getCountryName(coach.countryId)//todo:match country code either by cordindates or countryId
            ),
            if (coach.height != null)
              _buildDetailRow(context, 'Height', '${coach.height} cm'),
            if (coach.weight != null)
              _buildDetailRow(context, 'Weight', '${coach.weight} kg'),
            _buildDetailRow(context, 'Gender', coach.gender),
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
              value.isNotEmpty ? value : 'Not specified',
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