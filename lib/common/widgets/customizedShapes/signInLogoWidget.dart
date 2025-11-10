import 'package:flutter/material.dart';

import '../../../features/authentication/controllers/loginController.dart';


class signinLogoWidget extends StatelessWidget {
  const signinLogoWidget({
    super.key,
    required this.controller,
    required this.onTap,
    required this.icon
  });

  final LoginController controller;
  final VoidCallback onTap;
  final String icon;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 6,
              offset: Offset(0, 3),
            )
          ],
        ),
        child: Image.asset(
          icon,
          height: 32,
        ),
      ),
    );
  }
}