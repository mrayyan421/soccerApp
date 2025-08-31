import 'package:b_t_b/common/widgets/loaders/basicLoaders.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:b_t_b/features/authentication/models/userModels/userModel.dart';
import 'package:b_t_b/features/personalization/controllers/userController.dart';

import '../../../../../common/widgets/roleSelection/roleSelection.dart';

class RoleSelectionScreen extends StatelessWidget {
  RoleSelectionScreen({Key? key}) : super(key: key);

  final UserController userController = Get.find();
  final RxString selectedRole = ''.obs;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Update Role'),
        centerTitle: true,
        leading: GestureDetector(onTap:()=>Get.back(),child: const ImageIcon(AssetImage('assets/icons/leftArrow.png')),),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Obx(() {
              final user = userController.user.value;
              return Column(
                children: [
                  Stack(
                    children: [
                      CircleAvatar(
                        radius: 50,
                        backgroundImage: user.profilePic != null && user.profilePic!.isNotEmpty
                            ? CachedNetworkImageProvider(user.safeImageUrl ?? '')
                            : const AssetImage('assets/icons/acct.png') as ImageProvider,
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primary,
                            shape: BoxShape.circle,
                          ),
                          child: IconButton(
                            icon: const ImageIcon(AssetImage('assets/icons/camera.png'), color: Colors.white, size: 20),
                            onPressed: userController.uploadUserDP,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    user.fullName.isNotEmpty ? user.fullName : 'User Name',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    user.email,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              );
            }),

            const SizedBox(height: 32),

            // Role Selection Section
            Text(
              'Select your Title',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),

            // Role Selection Grid
            Obx(() {
              final bool isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;
              final crossAxisCount = isLandscape ? 3 : 2; // 3 columns in landscape, 2 in portrait
              // Initialize selected role with current user's role
              if (selectedRole.isEmpty) {
                selectedRole.value = userController.user.value.role;
              }

              return GridView.count(
                crossAxisCount: isLandscape?3:2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: isLandscape ? 12.0 : 16.0,
                crossAxisSpacing: isLandscape ? 12.0 : 16.0,
                childAspectRatio: isLandscape ? 2.4 : 1.5,
                children: [
                  _buildRoleCard(
                    context,
                    title: UserModel.roleNbaPlayer,
                    icon: 'assets/icons/basketball.png',
                  ),
                  _buildRoleCard(
                    context,
                    title: UserModel.roleWnbaPlayer,
                    icon: 'assets/icons/basketball.png',
                  ),
                  _buildRoleCard(
                    context,
                    title: UserModel.roleInternationalPro,
                    icon: 'assets/icons/basketball.png',
                    subtitle: 'Male',
                  ),
                  _buildRoleCard(
                    context,
                    title: UserModel.roleBasketballPlayerWoman,
                    icon: 'assets/icons/basketball.png',
                    subtitle: 'Female'
                  ),
                  _buildRoleCard(
                    context,
                    title: UserModel.roleHighSchoolPlayer,
                    icon: 'assets/icons/school.png',
                  ),
                  _buildRoleCard(
                    context,
                    title: UserModel.roleMiddleSchoolPlayer,
                    icon: 'assets/icons/school.png',
                  ),
                  _buildRoleCard(
                    context,
                    title: UserModel.roleElementaryPlayer,
                    icon: 'assets/icons/school.png',
                  ),
                  _buildRoleCard(
                    context,
                    title: UserModel.roleCoach,
                    icon: 'assets/icons/school.png',
                  ),
                  _buildRoleCard(
                    context,
                    title: UserModel.roleTrainer,
                    icon: 'assets/icons/fitnessCenter.png',
                  ),
                  _buildRoleCard(
                    context,
                    title: UserModel.roleFan,
                    icon: 'assets/icons/fan.png',
                  ),
                  _buildRoleCard(
                    context,
                    title: UserModel.roleOther,
                    icon: 'assets/icons/others.png',
                  ),
                ],
              );
            }),

            const SizedBox(height: 32),

            // Continue Button
            SizedBox(
              width: double.infinity,
              child: Obx(() => ElevatedButton(
                onPressed: selectedRole.isNotEmpty
                    ? () => _updateUserRole(selectedRole.value)
                    : null,
                child: const Text('Continue'),
              )),
            ),

            const SizedBox(height: 16),

            // App Branding
            Text(
              'It\'s Bigger Than Basketball!',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoleCard(BuildContext context, {
    required String title,
    required String icon,
    String? subtitle,
  }) {
    return Obx(() => RoleSelectionCard(
      title: title,
      subtitle: subtitle,
      icon: icon,
      isSelected: selectedRole.value == title,
      onTap: () => selectedRole.value = title,
    ));
  }

  void _updateUserRole(String newRole) async {
    try {
      // Update in Firestore
      await userController.userRepository.updateSingleField({
        'role': newRole,
      });

      // Update local user model
      final updatedUser = userController.user.value;
      userController.user.value = UserModel(
        uid: updatedUser.uid,
        fullName: updatedUser.fullName,
        email: updatedUser.email,
        role: newRole,
        phoneNumber: updatedUser.phoneNumber,
        profilePic: updatedUser.profilePic,
        createdAt: updatedUser.createdAt,
        favoriteProductIds: updatedUser.favoriteProductIds,
        orderIds: updatedUser.orderIds,
        ordersPlaced: updatedUser.ordersPlaced,
        shopName: updatedUser.shopName,
      );

      Get.back();
      kLoaders.successSnackBar(
       title:  'Success',
        message: 'Role updated successfully',
      );
    } catch (e) {
      kLoaders.errorSnackBar(
        title: 'Error',
        message: 'Failed to update role: $e'
      );
    }
  }
}