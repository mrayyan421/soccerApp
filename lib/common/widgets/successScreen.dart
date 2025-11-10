import 'package:b_t_b/common/styles/spacingStyle.dart';
import 'package:b_t_b/common/styles/styledElevatedButton.dart';
import 'package:b_t_b/data/repositories/authenticationRepository/authenticationRepository.dart';
import 'package:b_t_b/utils/constants/colorConstants.dart';
import 'package:b_t_b/utils/constants/size.dart';
import 'package:b_t_b/utils/theme/theme.dart';
import 'package:flutter/material.dart';

//TODO: screen for Success msg with lotte animation

class SuccessScreen extends StatelessWidget {
  const SuccessScreen({super.key,required this.subTitle,required this.btnText});
  final String subTitle,btnText;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(padding: kSpacingStyle.paddingWithAppBarHeight,scrollDirection: Axis.vertical,
      child: Column(mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        // crossAxisAlignment: CrossAxisAlignment,
          children: [Image.asset('assets/images/success.gif',width: 350,height: 350),
          Text(subTitle,textAlign: TextAlign.center,),
          const SizedBox(height: kSizes.mediumPadding,),
          SizedBox(width: double.infinity,child:StyledElevatedButton(gradientClr1: kColorConstants.klElevatedGrdClr1, gradientClr2: kColorConstants.klElevatedGrdClr2, btnText: btnText, onPressed:()=> AuthenticationRepository.instance.screenRedirect()) ,)],),),
    );
  }
}
