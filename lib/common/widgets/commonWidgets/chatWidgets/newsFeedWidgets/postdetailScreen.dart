// features/personalization/screens/global_text/post_detail_screen.dart
import 'package:b_t_b/common/widgets/coachWidgets/coachAppBar.dart';
import 'package:b_t_b/features/personalization/controllers/chatController/chatController.dart';
import 'package:b_t_b/features/personalization/controllers/chatController/newsFeedControllers/postController.dart';
import 'package:b_t_b/features/personalization/controllers/userController.dart';
import 'package:b_t_b/features/personalization/models/newsFeedModels/postModel.dart';
import 'package:b_t_b/features/personalization/screens/chatScreen/chatTypeScreens/directChatScreen.dart';
import 'package:b_t_b/utils/constants/colorConstants.dart';
import 'package:b_t_b/utils/constants/size.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../../features/authentication/models/userModels/userModel.dart';
import '../../../../../features/personalization/models/newsFeedModels/commentModel.dart';
import '../../../loaders/basicLoaders.dart';

class PostDetailScreen extends StatelessWidget {
  final PostModel post;

  const PostDetailScreen({super.key, required this.post});

  @override
  Widget build(BuildContext context) {
    final postController = Get.put(PostController());
    final userController = Get.put(UserController());
    final chatController = Get.put(ChatController());

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const FootballerAppBar(title: 'Globul Text'),
      body: Column(
        children: [
          // Fixed Post Content Section
          Expanded(
            flex: 0,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(kSizes.largePadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // User Info Section
                  _buildUserInfoSection(userController, chatController),
                  const SizedBox(height: kSizes.largePadding),

                  // Post Content
                  _buildPostContent(),
                  const SizedBox(height: kSizes.largePadding),

                  // Location and Time
                  _buildLocationTimeSection(),
                  const SizedBox(height: kSizes.largePadding),

                  // Comments Header
                  _buildCommentsHeader(),
                ],
              ),
            ),
          ),

          // Scrollable Comments Section with StreamBuilder
          Expanded(
            flex: 1,
            child: _buildCommentsStreamSection(postController),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCommentDialog(post, postController, userController),
        backgroundColor: kColorConstants.klElevatedGrdClr2,
        child: const Icon(Icons.comment_outlined, color: Colors.white),
      ),
    );
  }

  Widget _buildUserInfoSection(UserController userController, ChatController chatController) {
    final currentUser = userController.user.value;

    return Row(
      children: [
        // User Avatar
        CircleAvatar(
          radius: 25,
          backgroundColor: kColorConstants.klElevatedGrdClr1,
          child: post.userProfilePic != null
              ? CircleAvatar(
            radius: 23,
            backgroundImage: NetworkImage(post.userProfilePic!),
          )
              : Text(
            post.userName.isNotEmpty ? post.userName[0].toUpperCase() : 'U',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(width: kSizes.mediumPadding),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                post.userName,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                post.userRole ?? 'User',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
        // Chat Button
        IconButton(
          onPressed: () => _startDirectChat(currentUser, chatController),
          icon: Icon(Icons.chat, color: kColorConstants.klAntiqueWhiteColor, size: kSizes.largeIcon),
        ),
      ],
    );
  }

  Future<void> _startDirectChat(UserModel currentUser, ChatController chatController) async {
    try {
      // Get current user ID
      final currentUserId = currentUser.uid;

      if (currentUserId.isEmpty) {
        Get.snackbar('Error', 'Please login to send messages');
        return;
      }

      // Check if we're trying to chat with ourselves
      if (currentUserId == post.userId) {
        Get.snackbar('Error', 'You cannot send a message to yourself');
        return;
      }

      // For Firebase users, create a direct chat (not system chat)
      final chatId = await chatController.createOrGetDirectChat(
        currentUserId: currentUserId,
        peerId: post.userId,
        peerName: post.userName,
        peerAvatar: post.userProfilePic ?? '',
      );

      // Navigate to direct chat screen
      Get.to(() => DirectChatScreen(
        chatId: chatId,
        peerId: post.userId,
        peerName: post.userName,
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

  Widget _buildPostContent() {
    return Container(
      padding: const EdgeInsets.all(kSizes.mediumPadding),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(kSizes.mediumBorderRadius),
      ),
      child: Text(
        post.message,
        style: const TextStyle(
          fontSize: 16,
          height: 1.5,
          color: Colors.black87,
        ),
      ),
    );
  }

  Widget _buildLocationTimeSection() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Icon(Icons.location_on, size: 16, color: Colors.grey[600]),
            const SizedBox(width: 4),
            Text(
              post.country ?? 'Unknown location',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 14,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
        Text(
          _formatTimestamp(post.timestamp),
          style: TextStyle(
            color: Colors.grey[500],
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildCommentsHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Divider(
          color: Colors.grey[300],
          thickness: 1,
          indent: 0,
          endIndent: 0,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: kSizes.smallPadding),
          child: Text(
            'Comments',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: Colors.black87,
              height: 1.4,
            ),
          ),
        ),
        Divider(
          color: Colors.grey[300],
          thickness: 1,
          indent: 0,
          endIndent: 0,
        ),
      ],
    );
  }

  Widget _buildCommentsStreamSection(PostController postController) {
    return StreamBuilder<List<CommentModel>>(
      stream: postController.getPostCommentsStream(post.id),
      builder: (context, snapshot) {
        // Handle different states with better error messages
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(20.0),
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (snapshot.hasError) {
          print('StreamBuilder Error: ${snapshot.error}');
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 48, color: Colors.orange[300]),
                  const SizedBox(height: kSizes.mediumPadding),
                  Text(
                    'Setting up comments...',
                    style: TextStyle(
                      color: Colors.orange[700],
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: kSizes.smallPadding),
                  Text(
                    'This may take a few minutes.\nPlease pull down to refresh.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: kSizes.mediumPadding),
                  ElevatedButton(
                    onPressed: () {
                      // Refresh the stream
                      postController.loadPostComments(post.id);
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        }

        final comments = snapshot.data ?? [];

        if (comments.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.comment, size: 48, color: Colors.grey[400]),
                  const SizedBox(height: kSizes.mediumPadding),
                  Text(
                    'No comments yet',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: kSizes.smallPadding),
                  Text(
                    'Be the first to comment!',
                    style: TextStyle(
                      color: Colors.grey[500],
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(
              horizontal: kSizes.largePadding,
              vertical: kSizes.mediumPadding
          ),
          itemCount: comments.length,
          itemBuilder: (context, index) {
            final comment = comments[index];
            return _buildCommentItem(comment);
          },
        );
      },
    );
  }

  Widget _buildCommentItem(CommentModel comment) {
    return Container(
      margin: const EdgeInsets.only(bottom: kSizes.mediumPadding),
      padding: const EdgeInsets.all(kSizes.mediumPadding),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(kSizes.mediumBorderRadius),
        border: Border.all(color: Colors.grey[300]!),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Commenter Avatar
          CircleAvatar(
            radius: 20,
            backgroundColor: kColorConstants.klElevatedGrdClr1,
            child: comment.userProfilePic != null
                ? CircleAvatar(
              radius: 18,
              backgroundImage: NetworkImage(comment.userProfilePic!),
            )
                : Text(
              comment.userName.isNotEmpty ? comment.userName[0].toUpperCase() : 'U',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: kSizes.mediumPadding),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Comment Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      comment.userName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: Colors.black87,
                      ),
                    ),
                    Text(
                      _formatTimestamp(comment.timestamp),
                      style: TextStyle(
                        color: Colors.grey[500],
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  comment.userRole,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 8),
                // Comment Message
                Text(
                  comment.message,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.4,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ],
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