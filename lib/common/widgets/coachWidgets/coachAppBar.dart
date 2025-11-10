import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';

import '../../../utils/constants/colorConstants.dart';

class FootballerAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;

  const FootballerAppBar({
    super.key,
    required this.title,
  });

  @override
  Size get preferredSize => Size.fromHeight(kToolbarHeight); // ✅ Required for PreferredSizeWidget

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium!.copyWith(
          fontSize: 22,
          color: Colors.white,
        ),
      ),
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
      automaticallyImplyLeading: false,
      flexibleSpace: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              kColorConstants.klElevatedGrdClr1,
              kColorConstants.klElevatedGrdClr2
            ],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
        ),
      ),
      leading: GestureDetector(
        onTap: () => Get.back(),
        child: const ImageIcon(
          color: Colors.white,
          AssetImage('assets/icons/leftArrow.png'),
        ),
      ),
    );
  }
}