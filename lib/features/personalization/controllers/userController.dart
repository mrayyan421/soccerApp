
import 'dart:convert';
import 'dart:io';

import 'package:b_t_b/common/widgets/loaders/basicLoaders.dart';
import 'package:b_t_b/data/repositories/userRepository/userRepository.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../authentication/models/userModels/userModel.dart';

class UserController extends GetxController {
  // Singleton instance
  static UserController get instance => Get.find();
  // Rx<UserModel> user=UserModel.empty().obs;
  final userRepository=Get.put(UserRepository());
  // var for loader when credentials being fetched
  final profileLoading=false.obs;
  // Rx<UserModel?> to hold the current user's data reactively
  Rx<UserModel> user = UserModel.empty().obs;
  //Rx<String> type of list to keep track of ids and display on fav screen
  final RxList<String> favoriteProductIds = <String>[].obs;
  final RxList<String> interests = <String>[].obs;

  final RxList<UserModel> allUsers = <UserModel>[].obs;
  final RxList<UserModel> filteredUsers = <UserModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxString searchQuery = ''.obs;
  final RxBool hasMore = true.obs;

  final RxString goals=''.obs;
  final RxString height=''.obs;
  final RxString weight=''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchUserRecord();
  }


  // FIXED: Properly fetch user data with error handling
  Future<void> fetchUserRecord() async {
    try {
      profileLoading.value = true;
      print('🔄 Fetching user record...');

      final fetchedUser = await userRepository.fetchUserDetails();

      if (fetchedUser.uid.isNotEmpty) {
        user.value = fetchedUser;

        // ✅ Sync ALL reactive variables with proper null handling
        interests.assignAll(fetchedUser.interests ?? []);
        goals.value = fetchedUser.goals ?? '';

        // Handle height - could be string or map
        if (fetchedUser.height != null) {
          if (fetchedUser.height is String) {
            height.value = fetchedUser.height as String;
          } else if (fetchedUser.height is Map<String, dynamic>) {
            final heightMap = fetchedUser.height as Map<String, dynamic>;
            height.value = heightMap['height']?.toString() ?? '';
          }
        } else {
          height.value = '';
        }

        // Handle weight - could be string or map
        if (fetchedUser.weight != null) {
          if (fetchedUser.weight is String) {
            weight.value = fetchedUser.weight as String;
          } else if (fetchedUser.weight is Map<String, dynamic>) {
            final weightMap = fetchedUser.weight as Map<String, dynamic>;
            weight.value = weightMap['weight']?.toString() ?? '';
          }
        } else {
          weight.value = '';
        }

        favoriteProductIds.assignAll(fetchedUser.favoriteProductIds ?? []);

        print('✅ User data loaded successfully');
        print('✅ Name: ${fetchedUser.firstName} ${fetchedUser.lastName}');
        print('✅ Email: ${fetchedUser.email}');
        print('✅ Role: ${fetchedUser.role}');
        print('✅ Goals: ${fetchedUser.goals}');
        print('✅ Interests: ${fetchedUser.interests}');
        print('✅ Height: $height');
        print('✅ Weight: $weight');
      } else {
        print('❌ No user data found in Firestore');
        // Don't reset to empty, keep existing data if any
      }
    } catch (e) {
      print('❌ Error fetching user record: $e');
      kLoaders.errorSnackBar(
        title: 'Error',
        message: 'Failed to load profile data: $e',
      );
    } finally {
      profileLoading.value = false;
    }
  }


  // FIXED: Enhanced saveUserRecord method
  Future<void> saveUserRecord(UserCredential? userCredentials) async {
    try {
      if (userCredentials != null) {
        final firebaseUser = userCredentials.user!;
        String displayName = firebaseUser.displayName ?? '';

        // Split full name into first and last
        String firstName = '';
        String lastName = '';
        if (displayName.isNotEmpty) {
          final nameParts = displayName.trim().split(' ');
          firstName = nameParts.isNotEmpty ? nameParts.first : '';
          lastName = nameParts.length > 1 ? nameParts.sublist(1).join(' ') : '';
        }

        // Map Data to UserModel
        final newUser = UserModel(
          uid: firebaseUser.uid,
          firstName: firstName,
          lastName: lastName,
          gender: 'Male',
          email: firebaseUser.email ?? '',
          phoneNumber: firebaseUser.phoneNumber ?? '',
          profilePic: firebaseUser.photoURL ?? '',
          createdAt: DateTime.now(),
          shopName: '',
          role: '',
          dob: null,
          goals: '',
          height: '',
          weight: '',
        );

        // Save user data to Firestore
        await userRepository.saveUserRecord(newUser);

        // Immediately update local state
        user.value = newUser;

        print('✅ User record saved: ${newUser.firstName} ${newUser.lastName}');
      }
    } catch (e) {
      print('❌ Error saving user record: $e');
      kLoaders.warningSnackBar(
        title: 'Data not saved',
        message: 'Something went wrong while saving your information.',
      );
    }
  }

  /// Favorite Products Function
  Future<void> toggleFavoriteProduct(String productId) async {
    try {
      if (user.value.uid.isEmpty) return;

      final currentFavorites = List<String>.from(user.value.favoriteProductIds);
      final isFavorite = currentFavorites.contains(productId);

      if (isFavorite) {
        currentFavorites.remove(productId);
      } else {
        currentFavorites.add(productId);
      }

      // Update local user
      user.value = UserModel(
        uid: user.value.uid,
        firstName: user.value.firstName,
        lastName: user.value.lastName,
        email: user.value.email,
        role: user.value.role,
        dob: user.value.dob,
        gender: user.value.gender,
        phoneNumber: user.value.phoneNumber,
        profilePic: user.value.profilePic,
        createdAt: user.value.createdAt,
        favoriteProductIds: currentFavorites,
        orderIds: user.value.orderIds,
        ordersPlaced: user.value.ordersPlaced
      );

      // Update in Firestore
      await FirebaseFirestore.instance
          .collection('Users')
          .doc(user.value.uid)
          .update({
        'favoriteProductIds': currentFavorites,
      });

      kLoaders.successSnackBar(
        title: isFavorite ? 'Removed from favorites' : 'Added to favorites',
        message: isFavorite
            ? 'Product removed from your favorites'
            : 'Product added to your favorites',
      );
    } catch (e) {
      kLoaders.errorSnackBar(
        title: 'Error',
        message: 'Failed to update favorites: ${e.toString()}',
      );
    }
  }

  bool isProductFavorite(String productId) {
    return user.value.favoriteProductIds.contains(productId);
  }

  Future<List<String>> getFavoriteProductIds() async {
    await fetchUserRecord();
    return user.value.favoriteProductIds;
  }
  Future<void> fetchFavoriteProducts() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final doc = await FirebaseFirestore.instance
          .collection('Users')
          .doc(user.uid)
          .get();

      if (doc.exists) {
        favoriteProductIds.value = List<String>.from(doc.data()?['favoriteProductIds'] ?? []);
      }
    }
  }

  // FIXED: Update methods to properly sync all reactive variables
  Future<void> updateUserDetails({
    String? gender,
    DateTime? dob,
  }) async {
    try {
      final currentUid = user.value.uid;
      if (currentUid.isEmpty) {
        kLoaders.errorSnackBar(title: 'Error', message: 'No signed in user.');
        return;
      }

      final Map<String, dynamic> updateData = {};
      if (gender != null) updateData['gender'] = gender;
      if (dob != null) updateData['dob'] = Timestamp.fromDate(dob);

      if (updateData.isEmpty) return;

      await userRepository.updateSingleField(updateData);

      // Update local reactive model
      user.value = user.value.copyWith(
        gender: gender,
        dob: dob,
      );

      kLoaders.successSnackBar(
        title: 'Saved',
        message: 'Profile updated.',
      );
    } catch (e) {
      kLoaders.errorSnackBar(title: 'Update failed', message: e.toString());
    }
  }


 /* Future<void> uploadUserDP() async {
    try {
      final pickedFile = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 70,
        maxHeight: 512,
        maxWidth: 512,
      );

      if (pickedFile == null) return;

      // Convert to Base64
      final bytes = await File(pickedFile.path).readAsBytes();
      final base64Image = base64Encode(bytes);

      // Update Firestore document
      final Map<String, dynamic> json = {'profilePictureUrl': base64Image};
      await userRepository.updateSingleField(json);

      // Update local reactive user object
      user.update((val) {
        val?.profilePic = base64Image;
      });

      kLoaders.successSnackBar(title: 'Success!', message: 'Profile photo updated.');
    } catch (e) {
      kLoaders.errorSnackBar(title: 'Error', message: 'Failed to upload image: $e');
    }
  }*/
  // -----------------------------------------------------
// 🆕 INTERESTS MANAGEMENT
// -----------------------------------------------------

  /// Fetch interests from Firestore
  Future<void> fetchUserInterests() async {
    try {
      final uid = user.value.uid;
      if (uid.isEmpty) return;

      final doc = await FirebaseFirestore.instance.collection('Users').doc(uid).get();

      if (doc.exists && doc.data()?['interests'] != null) {
        final List<String> fetchedInterests = List<String>.from(doc.data()!['interests']);
        interests.assignAll(fetchedInterests);

        // Also update local user model
        user.value = user.value.copyWith(interests: fetchedInterests);
      }
    } catch (e) {
      kLoaders.errorSnackBar(title: 'Error', message: 'Failed to load interests: $e');
    }
  }

  /// ✅ Toggles a single interest (for ChoiceChips)
  void toggleInterest(String interest) {
    if (interests.contains(interest)) {
      interests.remove(interest);
    } else {
      interests.add(interest);
    }
  }

  /// ✅ Checks if an interest is currently selected
  bool isInterestSelected(String interest) {
    return interests.contains(interest);
  }

  // FIXED: Update user interests with proper sync
  Future<void> updateUserInterests(dynamic selectedInterests) async {
    try {
      final interestsList = selectedInterests is RxList<String>
          ? selectedInterests.toList()
          : List<String>.from(selectedInterests);

      await userRepository.updateSingleField({'interests': interestsList});

      // Update local reactive model
      user.value = user.value.copyWith(interests: interestsList);
      interests.assignAll(interestsList); // Also update reactive list

      kLoaders.successSnackBar(
        title: 'Success!',
        message: 'Interests updated successfully.',
      );

      Future.delayed(const Duration(milliseconds: 300), () {
        if (Get.isOverlaysOpen) Get.back();
      });
    } catch (e) {
      kLoaders.errorSnackBar(
        title: 'Error',
        message: 'Failed to update interests: $e',
      );
    }
  }
  Future<void> refreshUserData() async {
    await fetchUserRecord();
  }





  Future<void> uploadUserDP() async {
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
      final imageUrl = await userRepository.uploadImage(
        'Users/images/Profile/',
        pickedImage,
      );

      // ✅ Update Firestore field using reusable method
      await userRepository.updateSingleField({'profilePictureUrl': imageUrl});

      // ✅ Update local reactive user object (immutable)
      user.value = user.value.copyWith(profilePic: imageUrl);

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

  Future<void> updateDateOfBirth(DateTime newDob) async {
    try {
      // Prepare data for Firestore
      Map<String, dynamic> json = {
        'dob': Timestamp.fromDate(newDob),
      };

      // 🔥 Update Firestore using your reusable method
      await userRepository.updateSingleField(json);

      // 🧠 Update the local reactive user object immutably
      user.value = user.value.copyWith(dob: newDob);

      kLoaders.successSnackBar(
        title: 'Success!',
        message: 'Date of Birth updated successfully.',
      );
    } catch (e) {
      kLoaders.errorSnackBar(
        title: 'Error',
        message: 'Failed to update Date of Birth: $e',
      );
    }
  }
  // FIXED: Update user goals with proper sync
  Future<void> updateUserGoals(String newGoal) async {
    try {
      await userRepository.updateSingleField({'goals': newGoal});

      // Update local reactive model
      user.value = user.value.copyWith(goals: newGoal);
      goals.value = newGoal; // Also update reactive string

      kLoaders.successSnackBar(
        title: 'Success',
        message: 'Goals updated successfully!',
      );
      Get.back();
    } catch (e) {
      kLoaders.errorSnackBar(
        title: 'Error',
        message: 'Failed to update goals: $e',
      );
    }
  }

  /// Update user role
  // FIXED: Update user role with proper sync
  Future<void> updateUserRole(String newRole) async {
    try {
      await userRepository.updateSingleField({'role': newRole});

      // Update local reactive model
      user.value = user.value.copyWith(role: newRole);

      kLoaders.successSnackBar(
        title: 'Success',
        message: 'Role updated successfully!',
      );
      Get.back();
    } catch (e) {
      kLoaders.errorSnackBar(
        title: 'Error',
        message: 'Failed to update Role: $e',
      );
    }
  }

  /// Get current role display text
  String get currentRoleDisplay {
    return user.value.role?.isNotEmpty == true ? user.value.role! : 'Select Role';
  }

  /// Check if a role is currently selected
  bool isRoleSelected(String role) {
    return user.value.role == role;
  }
  Future<void> updateUserHeight(String newHeight) async {
    try {
      // Update local reactive values
      height.value = newHeight;
      user.value = user.value.copyWith(height: newHeight);

      // Update Firestore
      await userRepository.updateSingleField({'height': newHeight});

      kLoaders.successSnackBar(
        title: 'Success',
        message: 'Height updated successfully!',
      );
    } catch (e) {
      kLoaders.errorSnackBar(
        title: 'Error',
        message: 'Failed to update height: $e',
      );
    }
  }

  Future<void> updateUserWeight(String newWeight) async {
    try {
      // Update local reactive values
      weight.value = newWeight;
      user.value = user.value.copyWith(weight: newWeight);

      // Update Firestore
      await userRepository.updateSingleField({'weight': newWeight});

      kLoaders.successSnackBar(
        title: 'Success',
        message: 'Weight updated successfully!',
      );
    } catch (e) {
      kLoaders.errorSnackBar(
        title: 'Error',
        message: 'Failed to update weight: $e',
      );
    }
  }

}
