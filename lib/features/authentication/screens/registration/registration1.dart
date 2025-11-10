import 'dart:convert';

import 'package:b_t_b/common/styles/styledElevatedButton.dart';
import 'package:b_t_b/common/widgets/commonWidgets/loginWidgets/loginStatement.dart';
import 'package:b_t_b/common/widgets/customizedShapes/appBar.dart';
import 'package:b_t_b/features/authentication/controllers/initialScreenControllers.dart';
import 'package:b_t_b/features/authentication/controllers/registrationController.dart';
import 'package:b_t_b/features/authentication/screens/registration/registration2.dart';
import 'package:b_t_b/features/authentication/screens/registration/registration3.dart';
import 'package:b_t_b/features/personalization/controllers/userController.dart';
import 'package:b_t_b/utils/constants/colorConstants.dart';
import 'package:b_t_b/utils/constants/size.dart';
import 'package:b_t_b/utils/validators/validator.dart';
import 'package:flutter/material.dart';
import 'package:b_t_b/common/styles/registrationformStyling.dart';
import 'package:get/get.dart';

import '../../../../common/widgets/commonWidgets/registrationWidgets/dob.dart';
import '../../../../common/widgets/customizedShapes/signInLogoWidget.dart';
import '../../../../common/widgets/loaders/basicLoaders.dart';
import '../../controllers/loginController.dart';

class RegistrationPage1 extends StatefulWidget {
  const RegistrationPage1({super.key});

  @override
  State<RegistrationPage1> createState() => _RegistrationPage1State();
}

class _RegistrationPage1State extends State<RegistrationPage1> {
  final controller = Get.put(RegistrationController());
  final loginCtrl=Get.put(LoginController());
  // final UserController=Get.put(UserController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppbar(isHome: false, gradientClr1: kColorConstants.klElevatedGrdClr1, gradientClr2: kColorConstants.klElevatedGrdClr2,),
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          color: Colors.white,
        ),
        child: Center(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(kSizes.mediumPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // SizedBox(height: 20,),
                  /*Hero(
                    tag: 'LoginScreenTag',
                    child: Obx((){
                      final networkImg=UserController.instance.user.value.profilePic;
                      final img=networkImg!.isNotEmpty?NetworkImage(networkImg):const AssetImage('assets/icons/acct.png');
                      return  CircleAvatar(
                        radius: 50,
                        backgroundImage: UserController.instance.user.value.profilePic != null &&
                            UserController.instance.user.value.profilePic!.isNotEmpty
                            ? MemoryImage(base64Decode(UserController.instance.user.value.profilePic!))
                            : const AssetImage('assets/icons/acct.png') as ImageProvider,
                      );}
                    ),
                  ),*/
                  const SizedBox(height: 10),

                  // Title + subtitle
                 /* TextButton(
                    onPressed: UserController.instance.uploadUserDP,
                    child: Text(
                      "Upload your photo",style: Theme.of(context).textTheme.displayMedium!.copyWith(color: kColorConstants.kdGreyColor1,fontWeight: FontWeight.w400),
                      textAlign: TextAlign.center,
                    ),
                  ),*/
                  const SizedBox(height: 5),
                  Text(
                    "Join our soccer community today",
                    style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.black),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),

                  Container(
                    padding: const EdgeInsets.all(kSizes.mediumPadding),
                    child: Form(
                      key: controller.registrationFormKey,
                      child: Column(
                        children: [
                          // Full Name Field
                          FormStylingRegistrationScreen(
                            textEditingController: controller.firstName,
                            validator: (value) => kValidator.validateEmptyText('First Name', value),
                            img: 'assets/icons/fullName.png',
                            placeholderText: 'Enter First name',
                            password: false,
                            isNumber: false,
                          ),
                          const SizedBox(height: 10,),
                          FormStylingRegistrationScreen(
                            textEditingController: controller.lastName,
                            validator: (value) => kValidator.validateEmptyText('Last Name', value),
                            img: 'assets/icons/fullName.png',
                            placeholderText: 'Enter Last name',
                            password: false,
                            isNumber: false,
                          ),
                          // const SizedBox(height: 20),
                          const SizedBox(height: 10),

                          // Email Field
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text("Select your Gender",
                              style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.black),),
                          ),
                          Obx(()=>RadioGroup<String>(
                              groupValue: controller.gender.value,
                              onChanged: (value)=>controller.gender.value=value!,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                    Row(
                                      children: [
                                        Radio<String>(
                                          value: "Male",
                                        ),
                                      ],
                                    ),

                                  const SizedBox(width: 2),

                                  Text("Male",style: Theme.of(context).textTheme.labelSmall,),

                                  const SizedBox(width: 40),

                                    Row(
                                      children: [
                                        Radio<String>(
                                          value: "Female",
                                        ),
                                      ],
                                    ),

                                  const SizedBox(width: 5),

                                  Text('Female',style:Theme.of(context).textTheme.labelSmall)
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),

                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text("Set your birth date",
                                style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.black),),
                          ),
                          const SizedBox(height: 10),
                          DobWidget(dayController: controller.dayController, monthController: controller.monthController, yearController: controller.yearController),
                          const SizedBox(height: 15),
                          SizedBox(
                            width: double.infinity,
                            child:StyledElevatedButton(gradientClr1: kColorConstants.klElevatedGrdClr1, gradientClr2: kColorConstants.klElevatedGrdClr2, btnText: 'CONTINUE', onPressed: () async {
                              final gender = controller.gender.value;
                              final day = controller.dayController.text;
                              final month = controller.monthController.text;
                              final year = controller.yearController.text;

                              // Basic validation
                              if (day.isEmpty || month.isEmpty || year.isEmpty || gender == null) {
                                kLoaders.warningSnackBar(
                                  title: "Incomplete Info",
                                  message: "Please fill out your gender and date of birth.",
                                );
                                return;
                              }

                              try {
                                final dob = DateTime(
                                  int.parse(year),
                                  int.parse(month),
                                  int.parse(day),
                                );

                                // ✅ Update Firestore + local state
                                await UserController.instance.updateUserDetails(
                                  gender: gender,
                                  dob: dob,
                                );

                                // ✅ Move to next screen
                                Get.to(() => RegistrationPage2(),
                                    transition: Transition.leftToRightWithFade);
                              } catch (e) {
                                kLoaders.errorSnackBar(
                                  title: "Invalid Date",
                                  message: "Please enter a valid date of birth.",
                                );
                              }
                            },
                                ),
                          ),
                          const SizedBox(height: 10),

                          const Row(
                            children: [
                              Expanded(child: Divider()),
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 10),
                                child: Text("OR",style: TextStyle(color: Colors.black),),
                              ),
                              Expanded(child: Divider()),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Center(
                              child:signinLogoWidget(controller: loginCtrl,onTap:loginCtrl.googleSignIn,icon: 'assets/icons/googleIcon.png',)
                          ),
                        ],
                      ),
                    ),
                  ),
                  // const SizedBox(height: 18),
                  LoginStatetment(onTap:()=>AppLandingController.instance.loginPageNavigation(),statement: 'Already have an account?', navVar: 'Login',)
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}



