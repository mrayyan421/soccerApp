import 'package:b_t_b/utils/constants/colorConstants.dart';
import 'package:b_t_b/utils/device/deviceComponents.dart';
import 'package:flutter/material.dart';
import '../../utils/constants/size.dart';
import '../../utils/helpers/helperFuncs.dart';

class landingWidget1 extends StatelessWidget {
  const landingWidget1({
    required this.img,
    required this.title,
    required this.subtitle,
  });

  final String img, title, subtitle;

  @override
  Widget build(BuildContext context) {
    final bool isLandscape = kDeviceComponents.isLandscape(context);
    final double screenHeight = kDeviceComponents.screenHeight(context);
    final double screenWidth = kDeviceComponents.screenWidth(context);

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFB43E29),
            Color(0xFF21293D),
          ],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              height: kSizes.promotionImageHeight,
              child: Stack(
                children: [
                  Container(
                    width: double.infinity,
                    height: kSizes.promotionImageHeight,
                    decoration: BoxDecoration(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(kSizes.largeBorderRadius),
                        bottomRight: Radius.circular(kSizes.largeBorderRadius),
                      ),
                    ),
                    child: ClipRRect(
                      child: ShaderMask(
                        shaderCallback: (bounds) => const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.white,
                            kColorConstants.kdGreyColor1,
                            Colors.transparent,
                          ],
                        ).createShader(bounds),
                        blendMode: BlendMode.dstIn,
                        child: Image.asset(
                          img,
                          width: double.infinity,
                          height: kSizes.promotionImageHeight,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            height: isLandscape
                ? screenHeight * 0.6  // Smaller height in landscape
                : screenHeight * 0.45, // Original height in portrait
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isLandscape ? 20.0 : 30.0, // Adjust padding for landscape
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Title with adjusted positioning in landscape
                  Text(
                    title,
                    style: Theme.of(context).textTheme.displayLarge!.copyWith(
                      color: kColorConstants.klSecondaryColor,
                      fontWeight: FontWeight.w400,
                      fontSize: isLandscape ? 32.0 : 40.0, // Smaller font in landscape
                    ),
                    textAlign: TextAlign.center,
                    maxLines: isLandscape ? 2 : 3, // Limit lines in landscape
                  ),

                  // Subtitle - hidden in landscape
                  if (!isLandscape) ...[
                    SizedBox(height: kSizes.smallPadding),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.displayMedium!.copyWith(
                        color: kColorConstants.kdGreyColor3,
                        fontSize: isLandscape ? 0 : null, // Hide by setting size to 0
                      ),
                      textAlign: TextAlign.center,
                      maxLines: isLandscape ? 0 : 2, // Hide in landscape
                    ),
                  ],

                  // Additional spacing in landscape to push content up
                  if (isLandscape)
                    SizedBox(height: kSizes.largePadding),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/*import 'package:b_t_b/utils/constants/colorConstants.dart';
import 'package:flutter/material.dart';
import '../../utils/constants/size.dart';
import '../../utils/helpers/helperFuncs.dart';

class landingWidget1 extends StatelessWidget {
  const landingWidget1({
    required this.img,
    required this.title,
    required this.subtitle,
  });

  final String img, title, subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFB43E29),
            Color(0xFF21293D),
          ],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              height: kSizes.promotionImageHeight,
              child: Stack(
                children: [
                  Container(
                    width: double.infinity,
                    height: kSizes.promotionImageHeight,
                    decoration: BoxDecoration(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(kSizes.largeBorderRadius),
                        bottomRight: Radius.circular(kSizes.largeBorderRadius),
                      ),
                    ),
                    child: ClipRRect(
                      child:ShaderMask(
                        shaderCallback: (bounds) => const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.white,        // fully visible at top
                            kColorConstants.kdGreyColor1,
                            Colors.transparent,  // fades out at bottom
                          ],
                        ).createShader(bounds),blendMode: BlendMode.dstIn,
                      child: Image.asset(
                        img,
                        width: double.infinity,
                        height: kSizes.promotionImageHeight,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),),
                ],
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            height: MediaQuery.of(context).size.height * 0.45,
            child: Padding(
              padding: const EdgeInsets.only(left: 30.0,right: 30.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Title
                  Text(
                    title,
                    style: Theme.of(context).textTheme.displayLarge!.copyWith(color: kColorConstants.klSecondaryColor,fontWeight: FontWeight.w400,fontSize: 40),
                    textAlign: TextAlign.center,
                  ),
                  // Subtitle
                  Text(
                    subtitle,
                    style:Theme.of(context).textTheme.displayMedium!.copyWith(color: kColorConstants.kdGreyColor3),
                    textAlign: TextAlign.center,
                  ),
                  // const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}*/

