import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:b_t_b/utils/constants/colorConstants.dart';
import 'package:url_launcher/url_launcher_string.dart';

class kDeviceComponents{
  kDeviceComponents._();
  static double getResponsiveValueWithOrientation(BuildContext context, {
    double portraitSmall = 10.0,
    double portraitMedium = 14.0,
    double portraitLarge = 16.0,
    double landscapeSmall = 8.0,
    double landscapeMedium = 10.0,
    double landscapeLarge = 12.0,
  }) {
    if (isLandscape(context)) {
      return getResponsiveValue(
        context,
        small: landscapeSmall,
        medium: landscapeMedium,
        large: landscapeLarge,
      );
    } else {
      return getResponsiveValue(
        context,
        small: portraitSmall,
        medium: portraitMedium,
        large: portraitLarge,
      );
    }
  }
  static bool isPortrait(BuildContext context){
    return MediaQuery.of(context).orientation== Orientation.portrait;
  }
  static bool isLandscape(BuildContext context){
    return MediaQuery.of(context).orientation== Orientation.landscape;
  }
  static void keyboardDisappears(BuildContext context){
    FocusScope.of(context).unfocus();
  }
  static void keyboardAppears(BuildContext context){
    FocusScope.of(context).requestFocus(FocusNode(),);
  }
  static double screenHeight(BuildContext context){
    return MediaQuery.sizeOf(context).height;
  }
  static double screenWidth(BuildContext context){
    return MediaQuery.sizeOf(context).width;
  }
  static double containerWidth(BuildContext context){
    return MediaQuery.of(context).size.width;
  }
  static double containerHeight(BuildContext context){
    return MediaQuery.of(context).size.height;
  }
  static Future<void> statusBarColor(Color color)async{
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(statusBarColor: color)
    );
  }
  static double statusBarHeight(BuildContext context){
    return MediaQuery.of(context).padding.top;
  }
  static Color getBottomNavBarColor(){
    return kColorConstants.klPrimaryColor;
  }
  static double getBottomNavBarHeight(BuildContext context){
    return MediaQuery.of(context).size.height * 0.1;
  }
  static Future<bool> internetAvailability()async{
    try{
      final response=await InternetAddress.lookup('host');
      return response.isNotEmpty && response[0].rawAddress.isNotEmpty;
    }on SocketException catch(_){
      return false;
    }
  }
  static void loadUrl(String urlString)async{
    if(await canLaunchUrlString(urlString)){
      await launchUrlString(urlString);
    }else{
      throw('$urlString couldn\'t be loaded');
    }

  /*static void cursorShape(MouseCursor cursor){

  }*/
}
  // New responsive methods for RoleSelectionCard
  static bool isSmallScreen(BuildContext context) {
    return screenWidth(context) < 360;
  }

  static bool isMediumScreen(BuildContext context) {
    return screenWidth(context) >= 360 && screenWidth(context) < 600;
  }

  static bool isLargeScreen(BuildContext context) {
    return screenWidth(context) >= 600;
  }

  static bool isExtraLargeScreen(BuildContext context) {
    return screenWidth(context) >= 900;
  }

  static double getResponsivePadding(BuildContext context) {
    if (isSmallScreen(context)) return 10.0;
    if (isMediumScreen(context)) return 14.0;
    if (isLargeScreen(context)) return 16.0;
    return 18.0; // For extra large screens
  }

  static double getResponsiveIconSize(BuildContext context) {
    if (isSmallScreen(context)) return 20.0;
    if (isMediumScreen(context)) return 24.0;
    if (isLargeScreen(context)) return 28.0;
    return 32.0; // For extra large screens
  }

  static double getResponsiveFontSize(BuildContext context) {
    if (isSmallScreen(context)) return 14.0;
    if (isMediumScreen(context)) return 16.0;
    if (isLargeScreen(context)) return 18.0;
    return 20.0; // For extra large screens
  }

  static double getResponsiveSpacing(BuildContext context) {
    if (isSmallScreen(context)) return 8.0;
    if (isMediumScreen(context)) return 12.0;
    if (isLargeScreen(context)) return 16.0;
    return 20.0; // For extra large screens
  }

  static double getResponsiveCheckPosition(BuildContext context) {
    if (isSmallScreen(context)) return 6.0;
    if (isMediumScreen(context)) return 8.0;
    if (isLargeScreen(context)) return 10.0;
    return 12.0; // For extra large screens
  }

  // Get responsive value based on screen size
  static double getResponsiveValue(BuildContext context, {
    double small = 10.0,
    double medium = 14.0,
    double large = 16.0,
    double xlarge = 18.0,
  }) {
    if (isSmallScreen(context)) return small;
    if (isMediumScreen(context)) return medium;
    if (isLargeScreen(context)) return large;
    return xlarge;
  }

  // Get responsive grid cross axis count
  static int getGridCrossAxisCount(BuildContext context) {
    if (isSmallScreen(context)) return 2;
    if (isMediumScreen(context)) return 2;
    if (isLargeScreen(context)) return 3;
    return 4; // For extra large screens
  }

  // Get responsive grid child aspect ratio
  static double getGridChildAspectRatio(BuildContext context) {
    if (isSmallScreen(context)) return 1.4;
    if (isMediumScreen(context)) return 1.6;
    if (isLargeScreen(context)) return 1.8;
    return 2.0; // For extra large screens
  }
}