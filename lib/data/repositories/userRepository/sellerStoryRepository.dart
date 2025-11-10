import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../../features/personalization/models/sellerStoryModel.dart';
import '../authenticationRepository/authenticationRepository.dart';

class StoryRepository extends GetxController {
  static StoryRepository get instance => Get.find();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  /// Helper: returns the seller story subcollection reference
  CollectionReference<Map<String, dynamic>> _sellerStoryCollection(String userId) {
    return _firestore
        .collection('Users')
        .doc(userId)
        .collection('seller_stories');
  }

  /// 🔹 Fetch seller story (create if missing)
  Future<SellerStoryModel> getSellerStory(String userId) async {
    final docRef = _sellerStoryCollection(userId).doc(userId);
    final docSnapshot = await docRef.get();

    if (docSnapshot.exists) {
      return SellerStoryModel.fromFirestore(docSnapshot);
    } else {
      // 🪄 Create empty story if missing
      final emptyStory = SellerStoryModel(
        id: userId,
        userId: userId,
        profileImageUrl: '',
        successStory: '',
        remarks: '',
        shopDetails: '',
        createdAt: Timestamp.now(),
        updatedAt: Timestamp.now(),
        shopName: '',
      );

      await docRef.set(emptyStory.toMap());
      return emptyStory;
    }
  }

  Future<void> updateSingleStoryField(Map<String, dynamic> json) async {
    try {
      final userId = AuthenticationRepository.instance.authUser?.uid;
      if (userId == null) throw Exception("User not logged in.");

      // 🔹 Reference to the user's seller_stories document
      final docRef = _firestore
          .collection("Users")
          .doc(userId)
          .collection("seller_stories")
          .doc(userId);

      // 🔹 Update the specified fields (merge)
      await docRef.set(json, SetOptions(merge: true));
    } on FirebaseException catch (e) {
      throw Exception("Firebase Error: ${e.message}");
    } on FormatException {
      throw const FormatException("Invalid data format.");
    } on PlatformException catch (e) {
      throw Exception("Platform Error: ${e.message}");
    } catch (e) {
      throw Exception("Something went wrong while updating seller story: $e");
    }
  }

  /// 🔹 Update or create seller story and update successStory field
  Future<void> updateSuccessStory(String userId, String newStory, File? imageFile) async {
    try {
      final docRef = _sellerStoryCollection(userId).doc(userId);
      String? imageUrl;

      // 🔹 If an image file is provided, upload it first
      if (imageFile != null) {
        final fileName = 'profile_${DateTime.now().millisecondsSinceEpoch}.jpg';
        final ref = _storage
            .ref()
            .child('Users')
            .child(userId)
            .child('seller_stories')
            .child(fileName);

        await ref.putFile(imageFile);
        imageUrl = await ref.getDownloadURL();
      }

      final doc = await docRef.get();

      if (!doc.exists) {
        // 🆕 Create document if it doesn’t exist
        await docRef.set({
          'userId': userId,
          'profileImageUrl': imageUrl ?? '',
          'successStory': newStory,
          'remarks': '',
          'shopDetails': '',
          'shopName': '',
          'createdAt': Timestamp.now(),
          'updatedAt': Timestamp.now(),
        });
      } else {
        // 🔄 Update existing document
        final updateData = {
          'successStory': newStory,
          'updatedAt': Timestamp.now(),
        };

        // Include new image URL if provided
        if (imageUrl != null) {
          updateData['profileImageUrl'] = imageUrl;
        }

        await docRef.update(updateData);
      }
    } catch (e) {
      throw Exception('Failed to update success story: $e');
    }
  }

  /*Future<void> updateSuccessStory(String userId, String newStory, File? imageFile) async {
    try {
      final docRef = _sellerStoryCollection(userId).doc(userId);

      final doc = await docRef.get();

      if (!doc.exists) {
        // 🔸 If doc doesn't exist, create it first
        await docRef.set({
          'userId': userId,
          'profileImageUrl': '',
          'successStory': newStory,
          'remarks': '',
          'shopDetails': '',
          'shopName': '',
          'createdAt': Timestamp.now(),
          'updatedAt': Timestamp.now(),
        });
      } else {
        // 🔹 If doc exists, just update the field
        await docRef.update({
          'successStory': newStory,
          'updatedAt': Timestamp.now(),
        });
      }
    } catch (e) {
      throw Exception('Failed to update success story: $e');
    }
  }*/

  /// 🔹 General story update (upsert)
  Future<void> updateSellerStory(SellerStoryModel story) async {
    try {
      final docRef = _sellerStoryCollection(story.userId).doc(story.userId);
      await docRef.set(story.toMap(), SetOptions(merge: true));
    } catch (e) {
      throw Exception('Failed to update seller story: $e');
    }
  }

  /// 🔹 Upload profile image to Firebase Storage
  Future<String> uploadProfileImage(String userId, File imageFile) async {
    try {
      final fileName = 'profile_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final ref = _storage
          .ref()
          .child('Users')
          .child(userId)
          .child('seller_stories')
          .child(fileName);

      await ref.putFile(imageFile);
      return await ref.getDownloadURL();
    } catch (e) {
      throw Exception('Failed to upload profile image: $e');
    }
  }
}
