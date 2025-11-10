import 'package:b_t_b/utils/constants/colorConstants.dart';
import 'package:b_t_b/utils/constants/size.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';

class ChatAppBar extends StatelessWidget implements PreferredSizeWidget {
  const ChatAppBar({
    super.key,
    required this.coachName,
  });

  final String coachName;

  @override
  Widget build(BuildContext context) {
    return PreferredSize(
      preferredSize: const Size.fromHeight(kSizes.AppBarSize),
      child: Stack(
        children: [
          // Gradient background
          Container(
            height: kSizes.AppBarSize,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [kColorConstants.klElevatedGrdClr1, kColorConstants.klElevatedGrdClr2],
                begin: Alignment.bottomLeft,
                end: Alignment.topRight,
              ),
            ),
          ),
          // AppBar content
          AppBar(
            leading: GestureDetector(onTap:Get.back,child: ImageIcon(AssetImage('assets/icons/leftArrow.png')),),
            backgroundColor: Colors.transparent,
            elevation: 0,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(coachName,style: Theme.of(context).textTheme.bodyLarge!.copyWith(color: kColorConstants.klPrimaryColor),),
                const Text(
                  'Coach (Offline)',
                  style: TextStyle(fontSize: 12, color: Colors.white70),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}