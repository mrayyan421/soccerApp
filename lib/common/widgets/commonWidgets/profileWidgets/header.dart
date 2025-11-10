import 'dart:io';
import 'package:b_t_b/features/personalization/controllers/sellerStoryController.dart';
import 'package:b_t_b/features/personalization/controllers/userController.dart';
import 'package:b_t_b/utils/constants/colorConstants.dart';
import 'package:b_t_b/utils/constants/size.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../utils/device/deviceComponents.dart';

class ProfileHeader extends StatelessWidget {
  final String coverImage;
  final String avatarImage;
  final String name;
  final String username;

  const ProfileHeader({
    super.key,
    required this.coverImage,
    required this.avatarImage,
    required this.name,
    required this.username,
  });

  @override
  Widget build(BuildContext context) {
    final storyController = Get.put(StoryController());
    final ImagePicker picker = ImagePicker();
    final _islandscape=kDeviceComponents.isLandscape(context);


    return Obx(() {
      final story = storyController.sellerStory.value;
      final String coverImg = story.profileImageUrl ?? coverImage;

      return Stack(
        clipBehavior: Clip.none,
        children: [
          // 🖼️ Cover Image with edit icon
          Stack(
            children: [

              Positioned(
                child: Container(
                  height: kSizes.promotionImageHeight,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(kSizes.mediumBorderRadius),
                      bottomRight: Radius.circular(kSizes.mediumBorderRadius),
                    ),
                    image: DecorationImage(
                      image: coverImg.startsWith('assets/')
                          ? AssetImage(coverImg) as ImageProvider
                          : (coverImg.startsWith('/data') // local file
                              ? FileImage(File(coverImg))
                              : NetworkImage(coverImg)) as ImageProvider,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
// 📅 DOB at top-left of cover image with tap action
              Positioned(
                bottom: 16,
                right: 16,
                child: GestureDetector(
                  onTap: () async {
                    StoryController.instance.uploadStoryImage();
                  },
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2))
                      ],
                    ),
                    child: const Icon(Icons.camera_alt, color: Colors.blueAccent),
                  ),
                ),
              ),
              // ✏️ Edit icon overlay
              Positioned(
                right: 2,
                top: 2,
                child: GestureDetector(
                  onTap: () async {
                    StoryController.instance.uploadStoryImage();

                  },
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(50),
                    ),
                    child: const Icon(
                      Icons.add_a_photo_outlined,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                ),
              ),
            ],
          ),

          // 🧍 Avatar
          // 🧍 Profile Avatar with Camera Icon Overlay
          Positioned(
            top: 100,
            left: !_islandscape?MediaQuery.of(context).size.width / 2 - 170:MediaQuery.of(context).size.width / 2 - 380,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // Profile Picture
                CircleAvatar(
                  radius: 45,
                  backgroundImage: (avatarImage != null && avatarImage!.isNotEmpty)
                      ? (avatarImage!.startsWith('assets/')
                      ? AssetImage(avatarImage!)
                      : (avatarImage!.startsWith('/data')
                      ? FileImage(File(avatarImage!))
                      : NetworkImage(avatarImage!)) as ImageProvider)
                      : const AssetImage('assets/icons/acct.png'),
                ),

// 📸 Camera Icon Overlay
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: GestureDetector(
                    onTap: () async {
                      await UserController.instance.uploadUserDP();
                    },
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.6),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.camera_alt,
                        size: 18,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          /*Positioned(
            top: 100,
            left: MediaQuery.of(context).size.width / 2 - 170,
            child: CircleAvatar(
              radius: 45,
              backgroundImage: avatarImage.startsWith('assets/')
                  ? AssetImage(avatarImage)
                  : NetworkImage(avatarImage) as ImageProvider,
            ),
          ),*/

          // 🧾 Name and username
          Positioned(
            top: 128,
            left: !_islandscape?120:140,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  username,
                  style: Theme.of(context).textTheme.bodySmall!.copyWith(
                      fontStyle: FontStyle.italic,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: kColorConstants.klPrimaryColor),
                ),
              ],
            ),
          ),
          Positioned(
            top: 95,
            right: !_islandscape?MediaQuery.of(context).size.width / 2 -
                180:MediaQuery.of(context).size.width / 2 -
                350, // Adjusted to align beside avatar
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(
                  width: kSizes.elevatedButtonWidth - 112,
                  child: ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      elevation: 4,
                      backgroundColor: kColorConstants.klElevatedGrdClr2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      'Follow',
                      style: Theme.of(context).textTheme.bodySmall!.copyWith(
                          color: Colors.white, fontWeight: FontWeight.w300),
                    ),
                  ),
                ),
                // const SizedBox(height: 10),
                SizedBox(
                  width: kSizes.elevatedButtonWidth / 3.9,
                  child: IconButton(
                      color: kColorConstants.klAntiqueWhiteColor,
                      onPressed: () {},
                      icon: const Icon(Icons.add_comment_outlined)),
                ),
              ],
            ),
          ),
        ],
      );
    });
  }
}
