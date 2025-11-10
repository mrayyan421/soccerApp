import 'package:b_t_b/common/styles/styledElevatedButton.dart';
import 'package:b_t_b/common/widgets/customizedShapes/appBar.dart';
import 'package:b_t_b/features/authentication/screens/registration/registration10.dart';
import 'package:b_t_b/features/authentication/screens/registration/resgistration6.dart';
import 'package:b_t_b/utils/constants/colorConstants.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../utils/constants/size.dart';
import '../../../../utils/helpers/posterPreviewHelper.dart';
import '../../../personalization/controllers/userController.dart';
import '../../controllers/interestController.dart';

class RegistrationPage9 extends StatelessWidget {
  final controller = Get.put(InterestController());

  RegistrationPage9({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppbar(
        gradientClr1: kColorConstants.klElevatedGrdClr1,
        gradientClr2: kColorConstants.klElevatedGrdClr2,
        isHome: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Hero(
                tag: 'LoginScreenTag',
                child: CircleAvatar(
                  radius: 50,
                  backgroundImage: UserController.instance.user.value.profilePic != null &&
                      UserController.instance.user.value.profilePic!.isNotEmpty
                      ? CachedNetworkImageProvider(
                      UserController.instance.user.value.safeImageUrl ?? '')
                      : const AssetImage('assets/icons/acct.png') as ImageProvider,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Upload a podcast, share an interview, or post any material that helps others learn more about you.',
                style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: kColorConstants.klShapeColor),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),

              // Upload Box
              Obx(() {
                return GestureDetector(
                  onTap: controller.pickUserPoster,
                  child: Container(
                    height: 180,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey, style: BorderStyle.solid),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: controller.userPoster.value == null
                        ? const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.upload_file_outlined, size: 40, color: Colors.grey),
                          SizedBox(height: 10),
                          Text("Upload File\nClick to select",
                              textAlign: TextAlign.center,
                              style: TextStyle(color: kColorConstants.klShapeColor)),
                        ],
                      ),
                    )
                        : buildPosterPreview(controller),
                  ),
                );
              }),

              const SizedBox(height:kSizes.largePadding),

              StyledElevatedButton(
                gradientClr1: kColorConstants.klElevatedGrdClr1,
                gradientClr2: kColorConstants.klElevatedGrdClr2,
                btnText: '+ Post',
                onPressed: () {
                  if (controller.userPoster.value != null) {
                    // You can save the image to backend / Firebase here
                    Get.snackbar("Success", "Image uploaded successfully!");
                  } else {
                    Get.snackbar("Error", "Please select an image first.");
                  }
                },
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed: () => Get.to(
                 RegistrationPage10(),
                  transition: Transition.leftToRightWithFade,
                ),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                ),
                child: const Text("Skip"),
              )
            ],
          ),
        ),
      ),
    );
  }
}
