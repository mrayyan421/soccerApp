import 'package:flutter/material.dart';

import '../../../../../utils/constants/colorConstants.dart';

class BottomAppBarIcon extends StatelessWidget {
  final VoidCallback onTap;
  final String imageString;

  const BottomAppBarIcon({
    super.key,
    required this.onTap,
    required this.imageString,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent, // Ensures ripple shows over any background
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20), // Matches your container shape
        child: Container(
          padding: EdgeInsets.all(8),
          constraints: BoxConstraints(
            minWidth: 40,
            minHeight: 40,
          ),
          child: Image.asset(
            imageString,
            width: 20,
            height: 20,
            color: kColorConstants.klPrimaryColor,
          ),
        ),
      ),
    );
  }
}
