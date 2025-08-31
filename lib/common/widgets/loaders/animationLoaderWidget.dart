import 'package:b_t_b/utils/device/deviceComponents.dart';
import 'package:flutter/material.dart';

import '../../../utils/constants/colorConstants.dart';
import '../../../utils/constants/size.dart';
import '../../styles/fadeAnimation.dart';

class AnimationLoaderWidget extends StatelessWidget {
  const AnimationLoaderWidget({
    super.key,
    required this.text,
    required this.animation,
    this.showAction = false,
    this.actionText,
    this.onActionPressed,
  });

  final String text;
  final String animation;
  final bool showAction;
  final String? actionText;
  final VoidCallback? onActionPressed;

  @override
  Widget build(BuildContext context) {
    final screenWidth = kDeviceComponents.screenWidth(context);

    return SingleChildScrollView(
      scrollDirection: Axis.vertical,
      child: SizedBox(
        width: screenWidth * 0.8,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            FadeInImageWidget(
              imagePath: animation,
              width: screenWidth * 0.5,
              duration: const Duration(seconds: 2),
            ),

            const SizedBox(height: kSizes.mediumPadding),

            Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: kColorConstants.klPrimaryColor,
                fontStyle: FontStyle.italic,
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: kSizes.mediumPadding),

            if (showAction)
              SizedBox(
                width: screenWidth * 0.6,
                child: OutlinedButton(
                  onPressed: onActionPressed,
                  style: OutlinedButton.styleFrom(
                    backgroundColor: kColorConstants.klOrangeColor,
                  ),
                  child: Text(
                    actionText ?? '',
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium!
                        .apply(color: kColorConstants.klPrimaryColor),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
