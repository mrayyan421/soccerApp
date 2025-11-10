import 'package:b_t_b/data/repositories/authenticationRepository/authenticationRepository.dart';
import 'package:b_t_b/features/news/screens/mainDisplay/footBallerList.dart';
import 'package:b_t_b/features/personalization/controllers/userController.dart';
import 'package:b_t_b/utils/constants/colorConstants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../features/personalization/screens/events/personalEventDetailsScreen.dart';

class CustomAppbar extends StatelessWidget implements PreferredSizeWidget {
  final bool isHome;
  final Color gradientClr1;
  final Color gradientClr2;
  const CustomAppbar({super.key, this.isHome = true,    required this.gradientClr1,
    required this.gradientClr2,});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  void _showLogoutConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Logout"),
          content: const Text("Are you sure you want to logout?"),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close dialog
              },
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close dialog
                AuthenticationRepository.instance.logout();
              },
              child: const Text(
                "Logout",
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.transparent, // ✅ transparent
      elevation: 0,
      automaticallyImplyLeading: false,

      // ✅ Gradient background
      flexibleSpace: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [gradientClr1, gradientClr2],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
        ),
      ),
      // ✅ Leading: Back button if not home
      leading: isHome
          ? Image.asset(
        'assets/logo/logo.png',
        height: 30,
      )
          :GestureDetector(
        onTap: () => Get.back(),
        child: ImageIcon(color: Colors.white,
          AssetImage('assets/icons/leftArrow.png'),
        ),
      ),


      // ✅ Actions: Home → add, search, chat | Otherwise → just logo
      actions: isHome
          ? [
        GestureDetector(
          onTap: () {
            _showLogoutConfirmation(context);
          },
          child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8.0),
              child: Icon(Icons.logout,size: 24,)
          ),
        ),
        GestureDetector(
          onTap: () {
            print("Chat tapped");
            // TODO: Add navigation for chat
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: GestureDetector(
              child: Image.asset(
                'assets/icons/add.png',
                height: 24,
              ),
              onTap: ()=>Get.to(FootballerListView(),transition: Transition.leftToRightWithFade),
            ),
          ),
        ),
        GestureDetector(
          onTap: () =>Get.to(()=>EventsDisplayScreen(),transition: Transition.rightToLeftWithFade),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Image.asset(
              'assets/icons/calendar.png',
              height: 24,
            ),
          ),
        ),

      ]
          : [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12.0),
          child: Image.asset(
            'assets/logo/logo.png',
            height: 80,
          ),
        ),
      ],
    );
  }
}