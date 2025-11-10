import 'package:b_t_b/common/styles/styledElevatedButton.dart';
import 'package:b_t_b/features/authentication/controllers/initialScreenControllers.dart';
import 'package:b_t_b/utils/constants/colorConstants.dart';
import 'package:b_t_b/utils/device/deviceComponents.dart';
import 'package:flutter/material.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isLandscape = kDeviceComponents.isLandscape(context);

    return Scaffold(
      backgroundColor: kColorConstants.klBgClrOnBoarding,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: isLandscape
              ? _buildLandscapeLayout(context)
              : _buildPortraitLayout(context),
        ),
      ),
    );
  }

  /// Portrait layout (same as before)
  Widget _buildPortraitLayout(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Logo
        Hero(
          tag: 'LoginScreenTag',
          child: Image.asset(
            "assets/logo/logo.png",
            height: 260,
          ),
        ),
        const SizedBox(height: 20),

        // App name
        Text(
          "globul",
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),

        // Subtitle
        Text(
          "CONNECT. SHARE. SHINE",
          style: Theme.of(context).textTheme.displayMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 50),

        // Sign In button
        SizedBox(
          width: double.infinity,
          child: StyledElevatedButton(
            gradientClr1: kColorConstants.klDeepBlueColor,
            gradientClr2: Colors.black12,
            btnText: 'SIGN IN',
            onPressed: () =>
                AppLandingController.instance.loginPageNavigation(),
          ),
        ),
        const SizedBox(height: 16),

        // Sign Up button
        SizedBox(
          width: double.infinity,
          child: StyledElevatedButton(
            gradientClr1: kColorConstants.klElevatedGrdClr1,
            gradientClr2: kColorConstants.klElevatedGrdClr2,
            btnText: 'SIGN UP',
            onPressed: () =>
                AppLandingController.instance.registrationPageNavigation(),
          ),
        ),
      ],
    );
  }

  /// Landscape layout (split left and right)
  Widget _buildLandscapeLayout(BuildContext context) {
    return Row(
      children: [
        // Left section (logo + texts)
        Expanded(
          flex: 2,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                "assets/logo/logo.png",
                height: 200,
              ),
              // const SizedBox(height: 20),
              Text(
                "globul",
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                "CONNECT. SHARE. SHINE",
                style: Theme.of(context).textTheme.displayMedium,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),

        const SizedBox(width: 40),

        // Right section (buttons)
        Expanded(
          flex: 2,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: double.infinity,
                child: StyledElevatedButton(
                  gradientClr1: kColorConstants.klDeepBlueColor,
                  gradientClr2: Colors.black12,
                  btnText: 'SIGN IN',
                  onPressed: () =>
                      AppLandingController.instance.loginPageNavigation(),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: StyledElevatedButton(
                  gradientClr1: kColorConstants.klElevatedGrdClr1,
                  gradientClr2: kColorConstants.klElevatedGrdClr2,
                  btnText: 'SIGN UP',
                  onPressed: () =>
                      AppLandingController.instance.registrationPageNavigation(),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
