// features/personalization/screens/global_text/global_text_landing_screen.dart
import 'package:b_t_b/common/styles/styledElevatedButton.dart';
import 'package:b_t_b/common/widgets/coachWidgets/coachAppBar.dart';
import 'package:b_t_b/common/widgets/commonWidgets/chatWidgets/newsFeedWidgets/postdetailScreen.dart';
import 'package:b_t_b/features/personalization/controllers/chatController/newsFeedControllers/postController.dart';
import 'package:b_t_b/features/personalization/controllers/userController.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../../data/repositories/chatRepository/postRepository.dart';
import '../../../../../features/personalization/models/newsFeedModels/postModel.dart';
import '../../../../../features/personalization/screens/chatScreen/chatTypeScreens/globulTextScreen.dart';
import '../../../../../utils/constants/colorConstants.dart';
import '../../../../../utils/constants/size.dart';
import '../../../loaders/basicLoaders.dart';

class GlobulTextLandingScreen extends StatelessWidget {
  const GlobulTextLandingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final postController = Get.put(PostController());
    // Call this to debug if needed
    // WidgetsBinding.instance.addPostFrameCallback((_) {
    //   postController.debugNewsFeedCollections();
    // });

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const FootballerAppBar(title: 'Globul Text'),
      body: Padding(
        padding: const EdgeInsets.all(kSizes.largePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Section
            Align(
              alignment: Alignment.center,
              child: Text(
                'Want to connect with people in your local area?',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[700],
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: kSizes.mediumPadding),

            // Description
            Text(
              'Send a message now.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey[700],
              ),
            ),
            // const SizedBox(height: kSizes.largePadding * 2),

            // Get Started Button
            StyledElevatedButton(
                gradientClr1: kColorConstants.klElevatedGrdClr1,
                gradientClr2: kColorConstants.klElevatedGrdClr2,
                btnText: 'Get Started',
                onPressed: () => Get.to(GlobulTextScreen(), transition: Transition.downToUp)
            ),
            const SizedBox(height: kSizes.mediumPadding),

            // Posts Section Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Global Posts',
                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.black87
                  ),
                ),
                // Refresh button
                IconButton(
                  icon: Icon(Icons.refresh, color: Colors.grey[700]),
                  onPressed: () {
                    PostRepository.instance.debugAllPosts();
                    postController.refreshGlobalPosts();
                  },
                ),
              ],
            ),
            const SizedBox(height: kSizes.mediumPadding),

            // Posts List
            Expanded(
              child: Obx(() {
                if (postController.isLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (postController.allPosts.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.feed_outlined, size: 64, color: Colors.grey[400]),
                        const SizedBox(height: kSizes.mediumPadding),
                        Text(
                          'No posts yet',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: kSizes.smallPadding),
                        Text(
                          'Be the first to share something!',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: postController.allPosts.length,
                  itemBuilder: (context, index) {
                    final post = postController.allPosts[index];
                    return _buildPostCardFromModel(post);
                  },
                );
              }),
            ),

            const SizedBox(height: kSizes.largePadding),

            // Feature Info Card
            _buildFeatureInfoCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildPostCardFromModel(PostModel post) {
    final postController = Get.put(PostController());
    final userController = Get.put(UserController());

    return GestureDetector(
      onTap: (){
          Get.to(
                () => PostDetailScreen(post: post),
            transition: Transition.downToUp,
          );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: kSizes.mediumPadding),
        padding: const EdgeInsets.all(kSizes.mediumPadding),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[300]!),
          borderRadius: BorderRadius.circular(kSizes.mediumBorderRadius),
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // User Info and Chat Icon
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // User Info
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      post.userName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      post.userRole!,
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),

                // Chat Icon
                GestureDetector(
                  onTap: () {print('dm chat tapped');},
                  child: Icon(Icons.chat_rounded, color: Colors.grey[700]),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Post Message
            Text(
              post.message,
              style: TextStyle(
                color: Colors.grey[700],
                fontSize: 14,
                height: 1.4,
              ),
            ),

            const SizedBox(height: kSizes.mediumPadding),

            // Location and Timestamp
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Location
                Row(
                  children: [
                    Icon(Icons.pin_drop, size: 16, color: Colors.grey[700]),
                    const SizedBox(width: 4),
                    Text(
                      post.country ?? 'Unknown location',
                      style: TextStyle(
                        color: Colors.grey[700],
                        fontSize: 12,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),

                // Timestamp
                Text(
                  _formatTimestamp(post.timestamp),
                  style: TextStyle(
                    color: Colors.grey[500],
                    fontSize: 12,
                  ),
                ),
              ],
            ),

            // Attachments (if any)
            if (post.attachments != null && post.attachments!.isNotEmpty) ...[
              const SizedBox(height: kSizes.smallPadding),
              Wrap(
                spacing: 8,
                children: post.attachments!.map((attachment) {
                  return Chip(
                    label: Text('Attachment'),
                    visualDensity: VisualDensity.compact,
                    backgroundColor: Colors.grey[100],
                  );
                }).toList(),
              ),
            ],

            // Comment Button
            const SizedBox(height: kSizes.mediumPadding),
            /*Align(
              alignment: Alignment.centerRight,
              child: GestureDetector(
                onTap: () => postController.refreshGlobalPosts(),
                    // _showCommentDialog(post, postController, userController),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: kColorConstants.klElevatedGrdClr1.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: kColorConstants.klElevatedGrdClr1,
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.comment,
                        size: 16,
                        color: kColorConstants.klElevatedGrdClr1,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Comment',
                        style: TextStyle(
                          color: kColorConstants.klElevatedGrdClr1,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),*/
          ],
        ),
      ),
    );
  }

  void _showCommentDialog(PostModel post, PostController postController, UserController userController) {
    final TextEditingController commentController = TextEditingController();

    Get.dialog(
      Dialog(
        backgroundColor: kColorConstants.klDateBgColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(kSizes.mediumBorderRadius),
        ),
        child: Padding(
          padding: const EdgeInsets.all(kSizes.largePadding),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Add a Comment',
                style: Theme.of(Get.context!).textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.white
                ),
              ),
              const SizedBox(height: kSizes.mediumPadding),

              TextField(
                controller: commentController,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'Write your comment...',
                  hintStyle: TextStyle(fontWeight: FontWeight.w300,color: Colors.grey[700]),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(kSizes.mediumBorderRadius),
                    borderSide: BorderSide(color: Colors.grey[400]!),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(kSizes.mediumBorderRadius),
                    borderSide: BorderSide(color: kColorConstants.klElevatedGrdClr1),
                  ),
                ),
              ),

              const SizedBox(height: kSizes.largePadding),

              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Get.back(),
                    child: Text(
                      'Cancel',
                      style: TextStyle(
                        color: Colors.black45,
                      ),
                    ),
                  ),
                  const SizedBox(width: kSizes.mediumPadding),
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      minWidth: 100,
                      maxWidth: 140,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(kSizes.smallPadding),
                      child: ElevatedButton(
                        onPressed: () async {
                          if (commentController.text.trim().isEmpty) {
                            kLoaders.errorSnackBar(
                                title: 'Error',
                                message: 'Please enter a comment'
                            );
                            return;
                          }

                          try {
                            final user = userController.user.value;
                            await postController.addComment(
                              postId: post.id,
                              message: commentController.text.trim(),
                              userId: user.uid,
                              userName: '${user.firstName} ${user.lastName}',
                              userRole: user.role,
                              userProfilePic: user.profilePic,
                            );

                            Get.back();
                            kLoaders.successSnackBar(
                                title: 'Success',
                                message: 'Comment added successfully'
                            );
                          } catch (e) {
                            kLoaders.errorSnackBar(
                                title: 'Error',
                                message: 'Failed to add comment: $e'
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: kColorConstants.klPrimaryColor,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Post Comment',style: TextStyle(fontWeight: FontWeight.w300,fontSize: 14),),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureInfoCard() {
    return Container(
      padding: const EdgeInsets.all(kSizes.mediumPadding),
      decoration: BoxDecoration(
        color: kColorConstants.klAntiqueWhiteColor,
        borderRadius: BorderRadius.circular(kSizes.mediumBorderRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'This is a region-based messaging feature.',
            style: TextStyle(
              color: Colors.grey[700],
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: kSizes.smallPadding),
          Text(
            'This feature helps you connect with people currently located within 20 miles of you.',
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  String _formatTimestamp(Timestamp timestamp) {
    final date = timestamp.toDate();
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}