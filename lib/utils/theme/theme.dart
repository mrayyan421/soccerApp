import 'package:b_t_b/utils/constants/colorConstants.dart';
import 'package:b_t_b/utils/theme/customThemes/navBarTheme.dart';
import 'package:flutter/material.dart';
import 'customThemes/textTheme.dart';
import 'customThemes/appBarTheme.dart';
import 'customThemes/iconButtonTheme.dart';
import 'customThemes/inputDecorationTheme.dart';
import 'customThemes/elevationButtonTheme.dart';
import 'customThemes/dateTimePickerTheme.dart';
import 'customThemes/dataTableTheme.dart';
import 'customThemes/sliderTheme.dart';
import 'customThemes/bottomNavigationBarTheme.dart';
import 'customThemes/bottomSheetTheme.dart';
import 'customThemes/navigationMenuTheme.dart';

class kAppTheme{
  kAppTheme._();

  static ThemeData lightTheme=ThemeData(
    checkboxTheme: const CheckboxThemeData(
      fillColor: WidgetStatePropertyAll<Color>(Colors.white),
      checkColor: WidgetStatePropertyAll<Color>(Colors.black),
      overlayColor: WidgetStatePropertyAll<Color>(Colors.transparent),
    ),
    useMaterial3: true,
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith<Color>(
            (states) {
          if (states.contains(WidgetState.selected)) {
            return Colors.white; // thumb when active
          }
          return kColorConstants.klPrimaryColor;
        },
      ),
      trackColor: WidgetStateProperty.resolveWith<Color>(
            (states) {
          if (states.contains(WidgetState.selected)) {
            return kColorConstants.klPrimaryColor;
          }
          return Colors.white;
        },
      ),
    ),
    fontFamily: 'Poppins',
    brightness: Brightness.light,
    primaryColor: kColorConstants.klPrimaryColor,
    scaffoldBackgroundColor: Colors.white,
    textTheme: kTextTheme.lightTextTheme,
    appBarTheme: kAppBarTheme.lightAppBarTheme,
    navigationBarTheme: kNavBarTheme.lightNavigationBarThemeData,
    bottomNavigationBarTheme: kBottomNavigationBarTheme.lightBottomNavBarThemeData,
    bottomSheetTheme: kBottomSheetTheme.lightBottomSheetThemeData,
    iconTheme: const IconThemeData(
      color: Colors.white,
      size: 24,
    ),
    iconButtonTheme: kIconButtonTheme.lightIconButton,
    elevatedButtonTheme: kElevatedbuttonTheme.lightElevatedButtonTheme,
    colorScheme: const ColorScheme(brightness: Brightness.light, primary: kColorConstants.klPrimaryColor, onPrimary: Colors.white, secondary: kColorConstants.klSecondaryColor, onSecondary: Colors.black, error: kColorConstants.klErrorColor, onError: Colors.white, surface: kColorConstants.klDeepBlueColor, onSurface: Colors.black,),
    datePickerTheme: kDateTimePickerTheme.lightDateTimePickerTheme,
    applyElevationOverlayColor: true,
    inputDecorationTheme: kInputDecorationTheme.lightInputDecoration,
    dataTableTheme: kDataTableTheme.lightDataTableThemeData,
    sliderTheme: klSliderTheme.lightSliderTheme,
    navigationRailTheme: kNavigationMenuTheme.lightNavigationMenuTheme, dialogTheme: const DialogThemeData(contentTextStyle:TextStyle(fontSize:18, color: kColorConstants.klAntiqueWhiteColor),titleTextStyle:TextStyle(fontSize:27, color: kColorConstants.klAntiqueWhiteColor),backgroundColor: kColorConstants.klDialogueBoxColor),
    // navigationBarTheme: kBottomNavigationBarThemeD
  );
  static ThemeData darkTheme=ThemeData(
    inputDecorationTheme: kInputDecorationTheme.darkInputDecoration,
    datePickerTheme: kDateTimePickerTheme.darkDateTimePickerTheme,
    sliderTheme: klSliderTheme.darkSliderTheme,

  );
}