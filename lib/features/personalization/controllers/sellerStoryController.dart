import 'dart:io';

import 'package:b_t_b/features/personalization/controllers/userController.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';
import 'package:image_picker/image_picker.dart';

import '../../../common/widgets/loaders/basicLoaders.dart';
import '../../../data/repositories/userRepository/sellerStoryRepository.dart';
import '../../../data/repositories/userRepository/userRepository.dart';
import '../models/sellerStoryModel.dart';

import 'dart:io';


class StoryController extends GetxController {
  static StoryController get instance => Get.find();

  final  _repository = Get.put(StoryRepository());
  final  _userRepository = Get.put(UserRepository());
  final sellerStory=SellerStoryModel.empty().obs;

  @override
  void onInit() {
    super.onInit();
    loadSellerStory();
  }

  Future<void> loadSellerStory() async {
    try {
      final user = UserController.instance.user.value;
      if (user.uid.isEmpty) {
        throw Exception('User ID is empty');
      }

      sellerStory.value = await _repository.getSellerStory(user.uid);
    } catch (e) {
      kLoaders.errorSnackBar(title: 'Error', message: 'Failed to load story: $e');
    }
  }


  Future<void> updateStory({
    required String successStory,
    File? imageFile, // optional, but not used here
  }) async {
    try {
      Get.dialog(
        const Center(child: CircularProgressIndicator()),
        barrierDismissible: false,
      );

      // 🔹 Update Firestore using reusable method
      await _repository.updateSingleStoryField({'successStory': successStory});

      // 🔹 Update local reactive model
      sellerStory.value = sellerStory.value.copyWith(successStory: successStory);

      Get.back();
      kLoaders.successSnackBar(
        title: 'Success',
        message: 'Story updated successfully.',
      );
    } catch (e) {
      Get.back();
      kLoaders.errorSnackBar(
        title: 'Error',
        message: 'Failed to update story: $e',
      );
    }
  }

  /*Future<void> updateStory({required String successStory}) async {
    try {
      final userId = UserController.instance.user.value.uid;
      await _repository.updateSuccessStory(userId, successStory);

      // Refresh local observable model
      sellerStory.value.successStory = successStory;
      sellerStory.refresh();

      kLoaders.successSnackBar(title: 'Success', message: 'Story updated');
    } catch (e) {
      kLoaders.errorSnackBar(title: 'Error', message: 'Failed to update story');
    }
  }*/
  Future<void> uploadStoryImage() async {
    try {
      // Pick image from gallery
      final pickedImage = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 70,
        maxHeight: 512,
        maxWidth: 512,
      );

      if (pickedImage == null) return;

      // Upload to Firebase Storage via UserRepository
      final imageUrl = await _userRepository.uploadImage(
        'Users/images/Story/',
        pickedImage,
      );

      // ✅ Update Firestore field using reusable method
      await _repository.updateSingleStoryField(({'profileImageUrl': imageUrl}));

      // ✅ Update local reactive user object (immutable)
      sellerStory.value = sellerStory.value.copyWith(profileImageUrl: imageUrl);

      // ✅ Success feedback
      kLoaders.successSnackBar(
        title: 'Success!',
        message: 'Profile picture updated successfully.',
      );
    } catch (e) {
      kLoaders.errorSnackBar(
        title: 'Error',
        message: 'Failed to upload profile picture: $e',
      );
    }
  }

  Future<void> uploadProfilePicture(File imageFile) async {
    try {
      final userId = UserController.instance.user.value.uid;
      if (userId.isEmpty) throw Exception("User not logged in");

      // Show loading indicator
      Get.dialog(
        const Center(child: CircularProgressIndicator()),
        barrierDismissible: false,
      );

      // Upload to Firebase Storage
      final imageUrl = await _repository.uploadProfileImage(userId, imageFile);

      // Update Firestore field directly
      await FirebaseFirestore.instance
          .collection('Users')
          .doc(userId)
          .collection('seller_stories')
          .doc(userId)
          .update({
        'profileImageUrl': imageUrl,
        'updatedAt': Timestamp.now(),
      });

      // Update local observable model
      sellerStory.update((story) {
        story?.profileImageUrl = imageUrl;
        story?.updatedAt = Timestamp.now();
      });

      Get.back();
      kLoaders.successSnackBar(
        title: 'Success',
        message: 'Profile picture updated successfully!',
      );
    } catch (e) {
      Get.back();
      kLoaders.errorSnackBar(
        title: 'Error',
        message: 'Failed to upload image: $e',
      );
    }
  }
}