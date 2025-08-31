import 'package:b_t_b/features/authentication/controllers/initialScreenControllers.dart';
import 'package:b_t_b/features/authentication/controllers/registrationController.dart';
import 'package:b_t_b/utils/constants/colorConstants.dart';
import 'package:b_t_b/utils/constants/size.dart';
import 'package:b_t_b/utils/validators/validator.dart';
import 'package:flutter/material.dart';
import 'package:b_t_b/common/styles/registrationformStyling.dart';
import 'package:b_t_b/common/widgets/textWidgetRegistrationScreen.dart';
import 'package:get/get.dart';

import '../../../../common/widgets/customizedShapes/signInLogoWidget.dart';
import '../../controllers/loginController.dart';

class RegistrationPage extends StatefulWidget {
  const RegistrationPage({super.key});

  @override
  State<RegistrationPage> createState() => _RegistrationPageState();
}

class _RegistrationPageState extends State<RegistrationPage> {
  String _userRole = '';
  final controller = Get.put(RegistrationController());
  final loginCtrl=Get.put(LoginController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              kColorConstants.klPrimaryColor,
              kColorConstants.klPrimaryColor,
              kColorConstants.klAntiqueWhiteColor,
            ],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Logo
                Hero(
                  tag: 'LoginScreenTag',
                  child: Image.asset(
                    'assets/logo/logo.png',
                    height: 120,
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(height: 20),

                // Title + subtitle
                Text(
                  "Create Account",
                  style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                const Text(
                  "Join our basketball community today",
                  style: TextStyle(color: kColorConstants.klAntiqueWhiteColor, fontSize: 16),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 40),

                Container(
                  padding: const EdgeInsets.all(25),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Form(
                    key: controller.registrationFormKey,
                    child: Column(
                      children: [
                        // Full Name Field
                        FormStylingRegistrationScreen(
                          textEditingController: controller.fullName,
                          validator: (value) => kValidator.validateEmptyText('Full Name', value),
                          img: 'assets/icons/fullName.png',
                          placeholderText: 'Enter Full name',
                          password: false,
                          isNumber: false,
                        ),
                        // const SizedBox(height: 20),

                        // Role Selection
                        Text(
                          'Choose your role',
                          style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.black),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            RoleSelectionButton(
                                role: 'Instructor',
                                selectedRole: _userRole,
                                onPressed: () {
                                  setState(() => _userRole = 'Instructor');
                                  controller.userType.value = 'Instructor';
                                }
                            ),
                            SizedBox(width: kSizes.largePadding,),
                            RoleSelectionButton(
                                role: 'Learner',
                                selectedRole: _userRole,
                                onPressed: () {
                                  setState(() => _userRole = 'Learner');
                                  controller.userType.value = 'Learner';
                                }
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),

                        // Email Field
                        FormStylingRegistrationScreen(
                          validator: (value) => kValidator.validateEmail(value),
                          textEditingController: controller.email,
                          img: 'assets/icons/emailIcon.png',
                          placeholderText: 'Enter your email',
                          password: false,
                          isNumber: false,
                        ),
                        const SizedBox(height: 20),

                        // Password Field
                        FormStylingRegistrationScreen(
                          textEditingController: controller.password,
                          validator: (value) => kValidator.validatePassword(value),
                          img: 'assets/icons/password.png',
                          placeholderText: 'Enter password',
                          password: true,
                          isNumber: false,
                        ),
                        const SizedBox(height: 20),

                        // Confirm Password Field
                        FormStylingRegistrationScreen(
                          textEditingController: controller.confirmPassword,
                          img: 'assets/icons/password.png',
                          placeholderText: 'Confirm password',
                          password: true,
                          isNumber: false,
                        ),
                        const SizedBox(height: 20),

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
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const textWidgetRegistrationScreen(
                              text: 'I accept the ',
                              clr: Colors.black87,
                            ),
                            GestureDetector(
                              onTap: () =>                                 controller.privacyPolicyPageNav(),
                              child: const textWidgetRegistrationScreen(
                                text: 'Terms & Conditions',
                                clr: kColorConstants.klHyperTextColor,
                              ),
                            ),
                            Obx(() => Checkbox(
                              value: controller.isTermsAccepted.value,
                              onChanged: (value) {
                                controller.isTermsAccepted.value = value ?? false;
                    //Debug this!!!!!            // loginCtrl.
                              },
                            )),
                          ],
                        ),
                        const SizedBox(height: 20),

                        // Register Button
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: kColorConstants.klHyperTextColor,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 4,
                            ),
                            onPressed: () => RegistrationController.instance.register(),
                            child: const Text(
                              "REGISTER",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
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