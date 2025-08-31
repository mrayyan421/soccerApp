import 'package:b_t_b/utils/constants/colorConstants.dart';
import 'package:b_t_b/utils/constants/size.dart';
import 'package:b_t_b/utils/theme/customThemes/textTheme.dart';
import 'package:flutter/material.dart';

class kAppBarTheme{
  kAppBarTheme._();

  static AppBarTheme lightAppBarTheme = AppBarTheme(
    titleSpacing: 28,
    foregroundColor: Colors.white,
    backgroundColor: kColorConstants.klPrimaryColor,
    titleTextStyle: TextStyle(
        color: kColorConstants.klDateTextBottomNavBarSelectedIconColor,
        fontSize: kSizes.xlargePadding,
        fontFamily: 'Poppins'
    ),
    centerTitle: true,
    elevation: 10.0,

    // Use iconTheme for the back button/leading icon
    iconTheme: IconThemeData(
      color: Colors.white, // This should work for the back button
      size: 24, // Size for leading icon
    ),

    // Use actionsIconTheme for action icons
    actionsIconTheme: IconThemeData(
      color: Colors.white, // Color for action icons
      size: 30, // Size for action icons
    ),

    // Additional styling for IconButtons
    toolbarTextStyle: TextStyle(
      color: Colors.white,
    ),
  );

  static AppBarTheme lightAppBarThemeRedBg = AppBarTheme(
    backgroundColor: kColorConstants.klPrimaryColor,
    iconTheme: IconThemeData(color: Colors.white),
    actionsIconTheme: IconThemeData(color: Colors.white),
  );

  static AppBarTheme darkAppBarTheme = AppBarTheme();
}