import 'package:b_t_b/features/authentication/controllers/initialScreenControllers.dart';
import 'package:b_t_b/utils/constants/colorConstants.dart';
import 'package:flutter/material.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: isLandscape ? _buildLandscapeLayout(context) : _buildPortraitLayout(context),
      ),
    );
  }

  Widget _buildPortraitLayout(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Spacer(flex: 2),
        SizedBox(
          height: 250,
          child: Image.asset(
            "assets/images/onBoarding.gif",
            width: double.infinity,
            height: MediaQuery.of(context).size.height * 0.4,
            fit: BoxFit.cover,
          ),
        ),
        const SizedBox(height: 80),

        // Title
        const Text(
          "All set?",
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: kColorConstants.klAntiqueWhiteColor),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 10),

        // Subtitle
        const Text(
          "Let\'s get started then, shall we?",
          style: TextStyle(fontSize: 14, color: kColorConstants.klSecondaryColor),
          textAlign: TextAlign.center,
        ),

        const Spacer(),

        // Buttons
        Row(
          children: [
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: kColorConstants.klAntiqueWhiteColor,
                ),
                onPressed: () => AppLandingController.instance.loginPageNavigation(),
                child: Text("Log in", style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: kColorConstants.klPrimaryColor)),
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: kColorConstants.klDialogueBoxColor,
                ),
                onPressed: () => AppLandingController.instance.registrationPageNavigation(),
                child: Text("Register", style: Theme.of(context).textTheme.bodyMedium),
              ),
            ),
          ],
        )
      ],
    );
  }

  Widget _buildLandscapeLayout(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          flex: 3,
          child: Image.asset(
            "assets/images/onBoarding.gif",
            fit: BoxFit.contain,
          ),
        ),
        Expanded(
          flex: 2,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Title
                const Text(
                  "All set?",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: kColorConstants.klAntiqueWhiteColor),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),

                // Subtitle
                const Text(
                  "Let\'s get started then, shall we?",
                  style: TextStyle(fontSize: 14, color: kColorConstants.klSecondaryColor),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 30),

                // Buttons
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: kColorConstants.klAntiqueWhiteColor,
                        ),
                        onPressed: () => AppLandingController.instance.loginPageNavigation(),
                        child: Text("Log in", style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: kColorConstants.klPrimaryColor)),
                      ),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: kColorConstants.klDialogueBoxColor,
                        ),
                        onPressed: () => AppLandingController.instance.registrationPageNavigation(),
                        child: Text("Register", style: Theme.of(context).textTheme.bodyMedium),
                      ),
                    ),
                  ],
                )
              ],
            ),
          ),
        ),
      ],
    );
  }
}