import 'package:b_t_b/common/widgets/commonWidgets/divider.dart';
import 'package:b_t_b/common/widgets/commonWidgets/loginWidgets/loginStatement.dart';
import 'package:b_t_b/utils/constants/size.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:b_t_b/utils/constants/colorConstants.dart';
import 'package:b_t_b/features/authentication/controllers/loginController.dart';
import 'package:b_t_b/features/authentication/screens/login/forgotPassword.dart';
import 'package:b_t_b/features/authentication/controllers/initialScreenControllers.dart';
import 'package:b_t_b/common/styles/loginformStyling.dart';

import '../../../../common/styles/styledElevatedButton.dart';
import '../../../../common/widgets/commonWidgets/loginWidgets/login_checkbox_row.dart';
import '../../../../common/widgets/commonWidgets/loginWidgets/social_login_button.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final controller = Get.put(LoginController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          color: Colors.white
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // Greeting
                Text(
                  "Hello Again!",
                  style: Theme.of(context).textTheme.headlineLarge!.copyWith(color:kColorConstants.klPrimaryColor)
                ),
                const SizedBox(height: 5),
                Text(
                  "Sign in to your account",
                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.black),
                ),
                const SizedBox(height: 30),
                Container(
                  padding: const EdgeInsets.all(kSizes.mediumPadding),
                  child: Form(
                    key: controller.loginFormKey,
                    child: Column(
                      children: [
                        FormStyling(
                          controller: controller.emailController,
                          validator: (value) => null,
                          img: 'assets/icons/loginIcon.png',
                          placeholderText: 'Email address',
                          password: false,
                        ),
                        const SizedBox(height: 15),
                        FormStyling(
                          controller: controller.passwordController,
                          validator: (value) => null,
                          img: 'assets/icons/password.png',
                          placeholderText: 'Enter Password',
                          password: true,
                        ),
                        const SizedBox(height: 10),

                        // Remember Me + Forgot Password
                        LoginCheckboxRow(
                          rememberMe: controller.rememberMe,
                          onForgotTap: () => Get.to(
                            const ForgetPassword(),
                            transition: Transition.rightToLeftWithFade,
                          ),
                        ),

                        const SizedBox(height: 20),

                        // Login button
                        SizedBox(
                          width: double.infinity,
                          child:StyledElevatedButton(gradientClr1: kColorConstants.klElevatedGrdClr1, gradientClr2: kColorConstants.klElevatedGrdClr2, btnText: 'SIGN IN', onPressed: controller.emailAndPasswordSignIn,)
                        ),

                        const SizedBox(height: 20),

                        // Divider
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Expanded(
                              child: AppDivider(
                                thickness: 1.2,
                                indent: 0,
                                endIndent: 8,
                              ),
                            ),
                            Text('OR',style: Theme.of(context).textTheme.displaySmall,),
                            const Expanded(
                              child: AppDivider(
                                thickness: 1.2,
                                indent: 8,
                                endIndent: 0,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),

                        // Social login
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            SocialLoginButton(
                              icon: 'assets/icons/googleIcon.png',
                              label: "Sign in with Google",
                              onTap: controller.googleSignIn,
                            ),
                            ///TODO: WHEN ENABLING TWITTER SIGNUP
                            /*SocialLoginButton(
                              icon: 'assets/icons/twitter.png',
                              label: "Sign in with X",
                              onTap: controller.googleSignIn,
                            ),*/
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 25),

                // Register navigation
LoginStatetment(onTap:()=>AppLandingController.instance.registrationPageNavigation(), statement: 'Don\'t have an account?', navVar: 'Register now')
              ],
            ),
          ),
        ),
      ),
    );
  }
}
