import 'package:b_t_b/common/styles/styledElevatedButton.dart';
import 'package:b_t_b/features/authentication/screens/registration/registration5.dart';
import 'package:b_t_b/features/authentication/screens/registration/resgistration6.dart';
import 'package:b_t_b/features/personalization/controllers/userController.dart';
import 'package:b_t_b/utils/constants/colorConstants.dart';
import 'package:b_t_b/utils/device/deviceComponents.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/widgets/commonWidgets/registrationWidgets/interestBox.dart';
import '../../../../common/widgets/customizedShapes/appBar.dart';
import '../../../../utils/constants/size.dart';
import '../../controllers/interestController.dart';

class RegistrationPage7 extends StatelessWidget {
  RegistrationPage7({Key? key}) : super(key: key);

  final  controller = Get.put(InterestController());
  final TextEditingController _inputController = TextEditingController();

  void _showAddDialog(BuildContext context) {
    Get.defaultDialog(
      title: "Add Interest",
      content: TextField(
        controller: _inputController,
        decoration: const InputDecoration(hintText: "Enter new interest"),
      ),
      textConfirm: "Add",
      confirmTextColor: Colors.white,
      onConfirm: () {
        controller.addInterest(_inputController.text);
        _inputController.clear();
        Get.back();
      },
      textCancel: "Cancel",
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppbar(gradientClr1: kColorConstants.klElevatedGrdClr1, gradientClr2: kColorConstants.klElevatedGrdClr2,isHome: false,),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // Circle Avatar
              Hero(
                tag:'LoginScreenTag',
                child: CircleAvatar(
                  radius: 50,
                  backgroundImage: UserController.instance.user.value.profilePic != null && UserController.instance.user.value.profilePic!.isNotEmpty
                      ? CachedNetworkImageProvider(UserController.instance.user.value.safeImageUrl ?? '')
                      : const AssetImage('assets/icons/acct.png') as ImageProvider,
                ),
              ),
              const SizedBox(height: 24),
          
              // Title & Subtitle
              Text(
                "Your Interests",
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.blue[900],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "Sharing your interests on the Global platform helps showcase your unique identity and build connections with others who share your passions.",
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 24),
          
              // Input + Add Button
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Container(
                    width: kDeviceComponents.screenWidth(context)/1.8,
                    child: Expanded(
                      child: TextField(
                        controller: _inputController,
                        decoration: InputDecoration(
                          hintText: "Type here",
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue[800],
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () {
                        if (_inputController.text.isNotEmpty) {
                          controller.addInterest(_inputController.text);
                          _inputController.clear();
                        }
                      },
                      child: const Text("+ Add", style: TextStyle(color: Colors.white)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
          
              // Interests Grid
              Obx(() {
                return Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: controller.interests.map((interest) {
                    return InterestBox(
                      interest: interest,
                      onTap: () => controller.toggleInterest(interest),
                    );
                  }).toList(),
                );
              }),

                const SizedBox(height: kSizes.paddingSettingScreen,),
                StyledElevatedButton(
                  gradientClr1: kColorConstants.klElevatedGrdClr1,
                  gradientClr2: kColorConstants.klElevatedGrdClr2,
                  btnText: 'CONTINUE',
                  onPressed: () => Get.to(
                    RegistrationPage5(),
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
