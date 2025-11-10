//TODO: THIS CLASS CAN BE USED TO ADD GUIDLINE SCEEEN=> in authentication repository, replace onboarding screen with this class in screenRedirect method

import 'package:b_t_b/utils/constants/colorConstants.dart';
import 'package:b_t_b/utils/device/deviceComponents.dart';
import 'package:flutter/material.dart';
import 'package:b_t_b/common/widgets/landingScreenSlider.dart';
import 'package:b_t_b/common/widgets/dotOperations.dart';
import 'package:get/get.dart';
import 'package:b_t_b/features/authentication/controllers/initialScreenControllers.dart';

class Applanding extends StatelessWidget {
  const Applanding({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(AppLandingController());
    final bool isLandscape = kDeviceComponents.isLandscape(context);
    final double screenHeight = kDeviceComponents.screenHeight(context);
    final double screenWidth = kDeviceComponents.screenWidth(context);

    return Scaffold(
      body: Stack(
        children: [
          PageView(
            controller: controller.pageController,
            onPageChanged: controller.updatePageIndicator,
            children: const <Widget>[
              landingWidget1(
                img: 'assets/images/appLanding1.jpg',
                title: 'It\'s Bigger Than Basketball',
                subtitle: '',
              ),
              landingWidget1(
                img: 'assets/images/appLanding2.jpg',
                title: 'Where Game Becomes Legacy',
                subtitle: 'Let the court become your canvas',
              ),
              landingWidget1(
                img: 'assets/images/appLanding3.jpg',
                title: 'Where Every Dribble Writes History',
                subtitle: 'Connect \& grow with the finest coaches',
              ),
            ],
          ),

          // Logo positioned responsively
          Positioned(
            left: isLandscape ? screenWidth * 0.3 : 110,
            right: isLandscape ? screenWidth * 0.3 : 110,
            top: isLandscape ? screenHeight * 0.2 : 370,
            child: !isLandscape?Image.asset(
              'assets/logo/logo.png',
              width: isLandscape ? screenWidth * 0.4 : null,
              height: isLandscape ? screenHeight * 0.2 : null,
              fit: BoxFit.contain,
            ):SizedBox.shrink(),
          ),

          // Dot Navigation positioned below title and above button
          Positioned(
            bottom: isLandscape ? screenHeight * 0.24 : 70, // Above the button
            left: isLandscape?0:1,
            right: isLandscape?0:220,
            child: const Center(
              child: dotNavigation(),
            ),
          ),

          // Get started button
          Positioned(
            bottom: isLandscape ? 20.0 : 10.0, // Adjusted for landscape
            left: isLandscape ? screenWidth * 0.2 : 30.0,
            right: isLandscape ? screenWidth * 0.2 : 30.0,
            child: SizedBox(
              width: isLandscape ? screenWidth * 0.6 : screenWidth * 0.8,
              child: ElevatedButton(
                onPressed: () => AppLandingController.instance.onBoardingPageNavigation(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: kColorConstants.klPrimaryColor,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  elevation: 4.0, // Added elevation
                  shadowColor: Colors.black.withOpacity(0.3),
                ),
                child: const Text(
                  "Get started",
                  style: TextStyle(
                    color: kColorConstants.klSecondaryColor,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}