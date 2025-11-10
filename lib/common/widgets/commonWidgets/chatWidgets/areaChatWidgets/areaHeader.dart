import 'package:b_t_b/common/widgets/commonWidgets/chatWidgets/areaChatWidgets/customTextFeild.dart';
import 'package:b_t_b/utils/constants/colorConstants.dart';
import 'package:b_t_b/utils/device/deviceComponents.dart';
import 'package:flutter/material.dart';
import 'package:country_picker_plus/country_picker_plus.dart';

import '../../../../../utils/constants/size.dart';

class CurvyHeader extends StatelessWidget {
  const CurvyHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final isLandscape=kDeviceComponents.isLandscape(context);

    return Stack(
      children: [
        // Curvy Container with Gradient
        Container(
          height: 300,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                kColorConstants.klElevatedGrdClr1,
                kColorConstants.klElevatedGrdClr2
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(kSizes.largeBorderRadiusChat),
              bottomRight: Radius.circular(kSizes.largeBorderRadiusChat),
            ),
          ),
        ),

        // Logo and Title
        Padding(
          padding:  EdgeInsets.only(top:kSizes.xxlargePadding,left: kSizes.largePaddingAreaChat,right: kSizes.largePadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Globul Text',
                style: Theme.of(context).textTheme.headlineLarge
              ),
              // SizedBox(height: kSizes.mediumPadding,),
              // App Logo/Icon  CHANGE TO IMAGE ICON. PASS NEW LOGO
              Row(
                children: [
          ImageIcon(color: kColorConstants.klPrimaryColor,size:!isLandscape? kSizes.xxlargIcon:kSizes.xxxlargIcon,AssetImage('assets/logo/logoBlue.png',)),
                  SizedBox(width: kSizes.mediumPadding,),
                  Column(
                    children: [
                      Container(
                        width: !isLandscape?kDeviceComponents.screenWidth(context)*0.30:kDeviceComponents.screenWidth(context)*0.15,
                        height:!isLandscape? kDeviceComponents.screenHeight(context) / 20:kDeviceComponents.screenHeight(context) / 8,
                        decoration: BoxDecoration(borderRadius: BorderRadius.circular(kSizes.mediumBorderRadius),
                          color: kColorConstants.klAntiqueWhiteColor,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Text('Country',style: Theme.of(context).textTheme.bodyMedium!.copyWith(fontStyle: FontStyle.italic,color: Colors.black),),
                        ),
                      ),
                      // TextFormField()
                    ],
                  )
                ],
              ),
              // Center(child: CustomTextField(hintText: 'Select your Country', prefixIcon: Icons.flag,)),// here add pass the country picked by statecountry picker
              const SizedBox(height: 20),

              // App Title

              const SizedBox(height: 8),
            ],
          ),
        ),
      ],
    );
  }
}


