import 'package:b_t_b/utils/theme/theme.dart';
import 'package:flutter/material.dart';

import '../../constants/colorConstants.dart';

class kNavBarTheme{
  kNavBarTheme._();

  static final NavigationBarThemeData lightNavigationBarThemeData = NavigationBarThemeData(
    backgroundColor: kColorConstants.klPrimaryColor,
    elevation: 15.0,
    labelTextStyle: MaterialStateProperty.all(
      const TextStyle(
        fontSize: 18.0,
        fontWeight: FontWeight.bold,
        color: kColorConstants.klPrimaryColor,
      ),
    ),
    iconTheme: WidgetStateProperty.all(
      const IconThemeData(color: kColorConstants.klShapeColor, size: 22.0),
    ),
  );
}