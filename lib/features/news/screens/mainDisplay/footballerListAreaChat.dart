import 'package:b_t_b/common/widgets/coachWidgets/coachAppBar.dart';
import 'package:b_t_b/data/repositories/chatRepository/playerAreaChatRepository.dart';
import 'package:b_t_b/features/personalization/screens/chatScreen/chatTypeScreens/directChatScreen.dart';
import 'package:b_t_b/utils/constants/colorConstants.dart';
import 'package:b_t_b/utils/constants/size.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/widgets/loaders/basicLoaders.dart';
import '../../../authentication/models/userModels/userModel.dart';
import '../../../personalization/controllers/chatController/chatController.dart';
import '../../../personalization/controllers/chatController/playerAreaChatCOntroller.dart';
import '../../../personalization/controllers/userController.dart';

class PlayersListScreen extends StatelessWidget {
  final UserModel user;
  PlayersListScreen({super.key, required this.user});

  final playerController = Get.put(PlayerAreaChatController());
  final String selectedCountry = Get.arguments ?? '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar:FootballerAppBar(title:           selectedCountry.isEmpty ? 'Players' : selectedCountry,),
      /*AppBar(
        title: Text(
          selectedCountry.isEmpty ? 'Players' : selectedCountry,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: kColorConstants.klElevatedGrdClr1,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: kColorConstants.klElevatedGrdClr1),
          onPressed: () => Get.back(),
        ),
      ),*/
      body: _buildBody(context),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (selectedCountry.isEmpty) {
      return _buildEmptyState(context, 'Please select a country first');
    }

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('Users').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildShimmerLoading();
        }

        if (snapshot.hasError) {
          return _buildErrorWidget(context, 'Error loading players: ${snapshot.error}');
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return _buildEmptyState(context, 'No users found');
        }

        // Filter users by checking their addresses for the selected country
        return _buildUsersWithCountryFilter(context, snapshot.data!.docs);
      },
    );
  }

  Widget _buildUsersWithCountryFilter(BuildContext context, List<QueryDocumentSnapshot> userDocs) {
    // We'll filter users by checking their addresses subcollection
    return FutureBuilder<List<UserModel>>(
      future: _filterUsersByCountry(userDocs, selectedCountry),
      builder: (context, userSnapshot) {
        if (userSnapshot.connectionState == ConnectionState.waiting) {
          return _buildShimmerLoading();
        }

        if (userSnapshot.hasError) {
          return _buildErrorWidget(context, 'Error filtering players: ${userSnapshot.error}');
        }

        final filteredUsers = userSnapshot.data ?? [];

        if (filteredUsers.isEmpty) {
          return _buildEmptyState(context, 'No players found from $selectedCountry');
        }

        return _buildPlayersList(context, filteredUsers);
      },
    );
  }

  Future<List<UserModel>> _filterUsersByCountry(List<QueryDocumentSnapshot> userDocs, String country) async {
    final filteredUsers = <UserModel>[];

    for (final userDoc in userDocs) {
      try {
        // Check if user has an address with the selected country
        final addressSnapshot = await FirebaseFirestore.instance
            .collection('Users')
            .doc(userDoc.id)
            .collection('addresses')
            .where('country', isEqualTo: country)
            .where('isDefault', isEqualTo: true)
            .limit(1)
            .get();

        if (addressSnapshot.docs.isNotEmpty) {
          final user = UserModel.fromJson(userDoc.data() as Map<String, dynamic>);
          filteredUsers.add(user);
        }
      } catch (e) {
        print('Error checking address for user ${userDoc.id}: $e');
      }
    }

    return filteredUsers;
  }

  Widget _buildShimmerLoading() {
    return ListView.builder(
      padding: const EdgeInsets.all(kSizes.mediumPadding),
      itemCount: 6,
      itemBuilder: (context, index) {
        return Container(
          margin: const EdgeInsets.only(bottom: kSizes.mediumPadding),
          decoration: BoxDecoration(
            color: Colors.grey[200],
            borderRadius: BorderRadius.circular(12),
          ),
          height: 100,
          child: Padding(
            padding: const EdgeInsets.all(kSizes.mediumPadding),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(25),
                  ),
                ),
                const SizedBox(width: kSizes.mediumPadding),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 120,
                        height: 16,
                        color: Colors.grey[300],
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: 80,
                        height: 14,
                        color: Colors.grey[300],
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        height: 12,
                        color: Colors.grey[300],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildErrorWidget(BuildContext context, String error) {
    return SingleChildScrollView(
      child: Container(
        padding: const EdgeInsets.all(kSizes.largePadding),
        height: MediaQuery.of(context).size.height * 0.8,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 64,
                color: kColorConstants.klElevatedGrdClr2,
              ),
              const SizedBox(height: kSizes.mediumPadding),
              Text(
                'Error Loading Players',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: kSizes.smallPadding),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: kSizes.largePadding),
                child: Text(
                  error,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
                ),
              ),
              const SizedBox(height: kSizes.largePadding),
              ElevatedButton(
                onPressed: () {
                  // Trigger rebuild
                  playerController.loadUsersByCountry(selectedCountry);
                },
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, String message) {
    return SingleChildScrollView(
      child: Container(
        padding: const EdgeInsets.all(kSizes.largePadding),
        height: MediaQuery.of(context).size.height * 0.8,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.people_outline,
                size: 64,
                color: kColorConstants.klElevatedGrdClr2,
              ),
              const SizedBox(height: kSizes.mediumPadding),
              Text(
                'No Players Found',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: kSizes.smallPadding),
              Text(
                message,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlayersList(BuildContext context, List<UserModel> users) {
    return Column(
      children: [
        // Header section
        Container(
          padding: const EdgeInsets.all(kSizes.mediumPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: kSizes.mediumPadding),
              Text(
                'Players',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: kSizes.smallPadding),
              Text(
                'Footballers from $selectedCountry',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),

        // Players list - Use Expanded to avoid overflow
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(kSizes.mediumPadding),
            itemCount: users.length,
            itemBuilder: (context, index) {
              return _buildPlayerCard(context, users[index]);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildPlayerCard(BuildContext context, UserModel targetUser) {
    return Container(
      margin: const EdgeInsets.only(bottom: kSizes.mediumPadding),
      decoration: BoxDecoration(
        border: Border.all(
          color: kColorConstants.klElevatedGrdClr2.withOpacity(0.3),
        ),
        borderRadius: BorderRadius.circular(12),
        color: kColorConstants.klAntiqueWhiteColor,
      ),
      child: Padding(
        padding: const EdgeInsets.all(kSizes.mediumPadding),
        child: Row(
          children: [
            // Player Avatar
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: kColorConstants.klElevatedGrdClr1.withOpacity(0.1),
                borderRadius: BorderRadius.circular(25),
                image: targetUser.profilePic != null ? DecorationImage(
                  image: NetworkImage(targetUser.profilePic!),
                  fit: BoxFit.cover,
                ) : null,
              ),
              child: user.profilePic == null ? Icon(
                Icons.person,
                color: kColorConstants.klElevatedGrdClr1,
                size: 24,
              ) : null,
            ),
            const SizedBox(width: kSizes.mediumPadding),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Player Name
                  Text(
                    _getPlayerDisplayName(targetUser),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: kColorConstants.klElevatedGrdClr1,
                    ),
                  ),
                  const SizedBox(height: 4),
                  // Player Role/Position
                  if (_getPlayerPosition(user).isNotEmpty)
                    Text(
                      _getPlayerPosition(user),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey[700],
                      ),
                    ),
                  // Player Description/Goals
                  if (_getPlayerDescription(user).isNotEmpty)
                    Text(
                      _getPlayerDescription(user),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[600],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: kSizes.smallPadding),
            // Message and Follow Buttons - Stacked vertically with reduced width
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Message Button - Compact version
                SizedBox(
                  width: 100, // Fixed width for both buttons
                  child: ElevatedButton(
                    onPressed: ()=> _startDirectChat(targetUser),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kColorConstants.klElevatedGrdClr2,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: kSizes.smallPadding,
                        vertical: 6,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(kSizes.mediumBorderRadius),
                      ),
                      elevation: 1,
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.message, size: 14),
                        SizedBox(width: 4),
                        Text(
                          'Message',
                          style: TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                // Follow Button - Compact version
                SizedBox(
                  width: 100, // Fixed width for both buttons
                  child: ElevatedButton(
                    onPressed: () {
                      _handleFollow(user);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: kColorConstants.klPrimaryColor,
                      padding: const EdgeInsets.symmetric(
                        horizontal: kSizes.smallPadding,
                        vertical: 6,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(kSizes.mediumBorderRadius),
                        side: BorderSide(
                          color: kColorConstants.klElevatedGrdClr1,
                          width: 1,
                        ),
                      ),
                      elevation: 0,
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.person_add, size: 14),
                        SizedBox(width: 4),
                        Text(
                          'Follow',
                          style: TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }


  Future<void> _startDirectChat(UserModel targetUser) async {
    try {
      // Get current user ID from the constructor parameter (this.user)
      final currentUserId = user.uid; // This is the logged-in user

      if (currentUserId.isEmpty) {
        Get.snackbar('Error', 'Please login to send messages');
        return;
      }

      // Check if we're trying to chat with ourselves
      if (currentUserId == targetUser.uid) {
        Get.snackbar('Error', 'You cannot send a message to yourself');
        return;
      }

      // For Firebase users, create a direct chat (not system chat)
      final chatId = await ChatController().createOrGetDirectChat(
        currentUserId: currentUserId,
        peerId: targetUser.uid, // Use targetUser.uid here
        peerName: '${targetUser.firstName} ${targetUser.lastName}',
        peerAvatar: targetUser.profilePic ?? '',
      );

      // Navigate to direct chat screen
      Get.to(() => DirectChatScreen(
        chatId: chatId,
        peerId: targetUser.uid, // Use targetUser.uid here
        peerName: '${targetUser.firstName} ${targetUser.lastName}',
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
  void _handleFollow(UserModel user) {
    // TODO: Implement follow functionality
    print('Follow button pressed for: ${user.firstName} ${user.lastName}');

    // You can add to followers list or update Firestore
    // Example:
    // userController.followUser(user.uid);

    kLoaders.successSnackBar(
      title: 'Follow',
      message: 'You are now following ${user.firstName}',
    );
  }

  // Helper methods to replace controller methods
  String _getPlayerDisplayName(UserModel user) {
    return '${user.firstName} ${user.lastName}'.trim();
  }

  String _getPlayerPosition(UserModel user) {
    return user.role;
  }

  String _getPlayerDescription(UserModel user) {
    return user.goals?.isNotEmpty == true ? user.goals! : 'Football Player';
  }
}