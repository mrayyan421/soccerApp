import 'package:b_t_b/common/styles/styledElevatedButton.dart';
import 'package:b_t_b/common/widgets/customizedShapes/appBar.dart';
import 'package:b_t_b/features/authentication/screens/registration/registration8.dart';
import 'package:b_t_b/features/authentication/screens/registration/resgistration6.dart';
import 'package:b_t_b/features/personalization/controllers/userController.dart';
import 'package:b_t_b/utils/constants/colorConstants.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../utils/constants/size.dart';
import '../../controllers/interestController.dart';

class RegistrationPage5 extends StatelessWidget {
  final InterestController controller = Get.put(InterestController());

  RegistrationPage5({super.key});

  @override
  Widget build(BuildContext context) {
    final goalsController = TextEditingController();
    final aspirationsController = TextEditingController();

    return Scaffold(
      appBar: const CustomAppbar(
        gradientClr1: kColorConstants.klElevatedGrdClr1,
        gradientClr2: kColorConstants.klElevatedGrdClr2,
        isHome: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(kSizes.mediumPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Hero(
                tag: 'LoginScreenTag',
                child: CircleAvatar(
                  radius: 50,
                  backgroundImage: UserController.instance.user.value.profilePic != null &&
                      UserController.instance.user.value.profilePic!.isNotEmpty
                      ? CachedNetworkImageProvider(
                      UserController.instance.user.value.safeImageUrl ?? '')
                      : const AssetImage('assets/icons/acct.png')
                  as ImageProvider,
                ),
              ),
              // const SizedBox(height: 20),
              const Text(
                "Share your Goals and Aspirations",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              const Text(
                "Sharing goals and dreams helps others understand your aspirations and offer support...",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 30),

              // Goals input
              TextField(
                controller: goalsController,
                maxLines: 4,
                maxLength: 500,
                decoration: InputDecoration(
                  labelText: "Your Goals",
                  hintText: "Write about your short & long term goals",
                  hintStyle: Theme.of(context).textTheme.bodyMedium!.copyWith(color: kColorConstants.klShapeColor),
                  border: const OutlineInputBorder(),
                ),
                onChanged: controller.updateGoals,
              ),
              const SizedBox(height: kSizes.smallPadding),
              TextField(
                controller: aspirationsController,
                maxLines: 4,
                maxLength: 400,
                decoration: InputDecoration(
                  labelText: "How Can We Help?",
                  hintText: "Write about areas where you seek collaboration...",
                  hintStyle: Theme.of(context).textTheme.bodyMedium!.copyWith(color: kColorConstants.klShapeColor),
                  border: const OutlineInputBorder(),
                ),
                onChanged: controller.updateAspirations,
              ),
              const SizedBox(height: 40),

              // Continue Button
              StyledElevatedButton(
                gradientClr1: kColorConstants.klElevatedGrdClr1,
                gradientClr2: kColorConstants.klElevatedGrdClr2,
                btnText: 'CONTINUE',
                onPressed: () => Get.to(
                  RegistrationPage8(),
                  transition: Transition.leftToRightWithFade,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
