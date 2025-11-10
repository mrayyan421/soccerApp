import 'package:b_t_b/common/styles/styledElevatedButton.dart';
import 'package:b_t_b/common/widgets/customizedShapes/appBar.dart';
import 'package:b_t_b/common/widgets/loaders/basicLoaders.dart';
import 'package:b_t_b/features/authentication/controllers/registrationController.dart';
import 'package:b_t_b/features/authentication/screens/registration/registration4.dart';
import 'package:b_t_b/utils/constants/colorConstants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:b_t_b/features/authentication/models/userModels/userModel.dart';
import 'package:b_t_b/features/personalization/controllers/userController.dart';

import '../../../../../common/widgets/roleSelection/roleSelection.dart';
import '../../../../utils/constants/size.dart';

class RegistrationPage3 extends StatelessWidget {
  RegistrationPage3({super.key});

  final UserController userController = Get.find();
  final controller=Get.put(RegistrationController());
  final RxString selectedRole = ''.obs;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppbar(gradientClr1: kColorConstants.klElevatedGrdClr1, gradientClr2: kColorConstants.klElevatedGrdClr2,isHome: false,),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          // mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Obx(() {
              final user = userController.user.value;
              return Column(

                children: [
                  Hero(
                    tag:'LoginScreenTag',
                    child: CircleAvatar(
                      radius: 50,
                      backgroundImage: user.profilePic != null && user.profilePic!.isNotEmpty
                          ? CachedNetworkImageProvider(user.safeImageUrl ?? '')
                          : const AssetImage('assets/icons/acct.png') as ImageProvider,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    controller.firstName.value.text,
                    ///TODO: This is to be checked when reg screens are complete
                    // user.firstName.isNotEmpty ? user.firstName : 'User Name',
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

            const SizedBox(height: kSizes.smallPadding),

            Text(
              'Select your Title',
              style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.black),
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
                    title: UserModel.roleHighSchoolPlayer,
                    // icon: 'assets/icons/school.png',
                  ),
                  _buildRoleCard(
                    context,
                    title: UserModel.roleMiddleSchoolPlayer,
                    // icon: 'assets/icons/school.png',
                  ),
                  _buildRoleCard(
                    context,
                    title: UserModel.semiProPlayer,
                    // icon: 'assets/icons/basketball.png',
                  ),
                  _buildRoleCard(
                    context,
                    title: UserModel.youthAcademyPlayer,
                    // icon: 'assets/icons/basketball.png',
                  ),
                  _buildRoleCard(
                    context,
                    title: UserModel.roleFan,
                    // icon: 'assets/icons/basketball.png',
                    subtitle: 'Male',
                  ),
                  _buildRoleCard(
                      context,
                      title: UserModel.roleCoach,
                      // icon: 'assets/icons/basketball.png',
                      subtitle: 'Female'
                  ),

                  _buildRoleCard(
                    context,
                    title: UserModel.roleTrainer,
                    // icon: 'assets/icons/school.png',
                  ),
                  _buildRoleCard(
                    context,
                    title: UserModel.roleOther,
                    // icon: 'assets/icons/others.png',
                  ),
                ],
              );
            }),

            const SizedBox(height: 32),

            // Continue Button
StyledElevatedButton(gradientClr1: kColorConstants.klElevatedGrdClr1, gradientClr2: kColorConstants.klElevatedGrdClr2, btnText: 'CONTINUE', onPressed: ()=>Get.to(RegistrationPage4(),transition: Transition.downToUp)),
          ],
        ),
      ),
    );
  }

  Widget _buildRoleCard(BuildContext context, {
    required String title,
    // required String icon,
    String? subtitle,
  }) {
    return Obx(() => RoleSelectionCard(
      title: title,
      subtitle: subtitle,
      // icon: icon,
      isSelected: selectedRole.value == title,
      onTap: () => selectedRole.value = title,
    ));
  }
}