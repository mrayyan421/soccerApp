import 'package:b_t_b/common/styles/styledElevatedButton.dart';
import 'package:b_t_b/features/authentication/controllers/initialScreenControllers.dart';
import 'package:b_t_b/features/authentication/controllers/registrationController.dart';
import 'package:b_t_b/features/personalization/controllers/userController.dart';
import 'package:b_t_b/utils/constants/colorConstants.dart';
import 'package:b_t_b/utils/constants/size.dart';
import 'package:b_t_b/utils/validators/validator.dart';
import 'package:flutter/material.dart';
import 'package:b_t_b/common/styles/registrationformStyling.dart';
import 'package:b_t_b/common/widgets/textWidgetRegistrationScreen.dart';
import 'package:get/get.dart';

import '../../../../common/widgets/commonWidgets/registrationWidgets/terms&Conditions.dart';
import '../../../../common/widgets/customizedShapes/signInLogoWidget.dart';
import '../../controllers/loginController.dart';

class RegistrationPage6 extends StatefulWidget {
  const RegistrationPage6({super.key});

  @override
  State<RegistrationPage6> createState() => _RegistrationPage6State();
}

class _RegistrationPage6State extends State<RegistrationPage6> {
  String _userRole = '';
  final controller = Get.put(RegistrationController());
  final loginCtrl=Get.put(LoginController());
  // final UserController=Get.put(UserController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          color: Colors.white,
          ///Code snipet of gradient
          /*gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              kColorConstants.klPrimaryColor,
              kColorConstants.klPrimaryColor,
              kColorConstants.klAntiqueWhiteColor,
            ],
          ),*/
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(top: 50,right: 20,bottom: 20,left: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Logo
                Hero(
                  tag: 'LoginScreenTag',
                  child: Obx((){
                    final networkImg=UserController.instance.user.value.profilePic;
                    final img=networkImg!.isNotEmpty?NetworkImage(networkImg):const AssetImage('assets/icons/acct.png');
                    return  CircleAvatar(
                        radius: 50,
                        backgroundImage: img as ImageProvider
                    );}
                  ),
                ),
                const SizedBox(height: 10),

                // Title + subtitle
                TextButton(
                  onPressed: UserController.instance.uploadUserDP,
                  child: Text(
                    "Upload your photo",style: Theme.of(context).textTheme.displayMedium!.copyWith(color: kColorConstants.kdGreyColor1,fontWeight: FontWeight.w400),
                    textAlign: TextAlign.center,
                  ),
                ),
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
                        FormStylingRegistrationScreen(
                          validator: (value) => kValidator.validateEmail(value),
                          textEditingController: controller.email,
                          img: 'assets/icons/emailIcon.png',
                          placeholderText: 'Enter your email',
                          password: false,
                          isNumber: false,
                        ),
                        const SizedBox(height: 10),

                        // Password Field
                        FormStylingRegistrationScreen(
                          textEditingController: controller.password,
                          validator: (value) => kValidator.validatePassword(value),
                          img: 'assets/icons/password.png',
                          placeholderText: 'Enter password',
                          password: true,
                          isNumber: false,
                        ),
                        const SizedBox(height: 10),

                        // Confirm Password Field
                        FormStylingRegistrationScreen(
                          textEditingController: controller.confirmPassword,
                          img: 'assets/icons/password.png',
                          placeholderText: 'Confirm password',
                          password: true,
                          isNumber: false,
                        ),
                        const SizedBox(height: 10),

                        // Phone Number Field
                        FormStylingRegistrationScreen(
                          textEditingController: controller.phoneNumber,
                          validator: (value) {
                            if (value == null || value.isEmpty) return null;
                            return kValidator.validatePhoneNumber(value);
                          },
                          img: 'assets/icons/phoneNo.png',
                          placeholderText: 'Phone Number (Optional)',
                          password: false,
                          isNumber: true,
                        ),
                        const SizedBox(height: 15),

                        // Terms & Conditions
                        TermsAndConditions(controller: controller),
                        const SizedBox(height: 20),

                        // Register Button
                        SizedBox(
                          width: double.infinity,
                          child:StyledElevatedButton(gradientClr1: kColorConstants.klElevatedGrdClr1, gradientClr2: kColorConstants.klElevatedGrdClr2, btnText: 'SIGN UP', onPressed:()=> RegistrationController.instance.register(),),
                        ),
                        const SizedBox(height: 20),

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
                        const SizedBox(height: 20),

                        Center(
                            child:signinLogoWidget(controller: loginCtrl,onTap:loginCtrl.googleSignIn,icon: 'assets/icons/googleIcon.png',)
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 25),
                GestureDetector(
                  onTap: () => AppLandingController.instance.loginPageNavigation(),
                  child: Text.rich(
                    TextSpan(
                      text: "Already have an account? ",
                      style: Theme.of(context).textTheme.bodySmall,
                      children: [
                        TextSpan(
                            text: "Login Now",
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: kColorConstants.klHyperTextColor,
                                fontStyle: FontStyle.italic,
                                fontWeight: FontWeight.w700
                            )
                        )
                      ],
                    ),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}

