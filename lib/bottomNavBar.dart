import 'package:b_t_b/features/news/screens/venueScreen.dart';
import 'package:b_t_b/features/personalization/controllers/userController.dart';
import 'package:b_t_b/features/personalization/screens/chatScreen/chatManagement.dart';
import 'package:b_t_b/features/personalization/screens/events/eventsScreen.dart';
import 'package:b_t_b/features/personalization/screens/settings/profileScreen.dart';
import 'package:b_t_b/utils/constants/colorConstants.dart';
import 'package:b_t_b/utils/theme/customThemes/textTheme.dart';
import 'package:b_t_b/utils/theme/theme.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'features/home/screens/home/home.dart';

class NavigationMenu extends StatelessWidget {
  const NavigationMenu({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(NavigationController());

    return Scaffold(
      extendBody: true, // allows the nav bar to float over body
      backgroundColor: Colors.grey[100],
      body: Obx(() => controller.screens[controller.selectedIndex.value]),
      bottomNavigationBar: Obx(
            () => Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              BoxShadow(
                color: Colors.blueGrey.withOpacity(0.15),
                blurRadius: 15,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(30),
            child: BottomNavigationBar(
              type: BottomNavigationBarType.fixed,
              currentIndex: controller.selectedIndex.value,
              onTap: (index) {
                controller.selectedIndex.value = index;
              },
              backgroundColor: kColorConstants.klPrimaryColor,
              elevation: 2,
              selectedItemColor: kColorConstants.klAntiqueWhiteColor,
              selectedIconTheme: const IconThemeData(size: 24,color: kColorConstants.klAntiqueWhiteColor),
              unselectedIconTheme: const IconThemeData(size: 14,color: kColorConstants.klAntiqueWhiteColor),
              unselectedItemColor: kColorConstants.klAntiqueWhiteColor,
              selectedLabelStyle: kTextTheme.lightTextTheme.displaySmall!
                  .copyWith(fontWeight: FontWeight.w600, fontSize: 12),
              unselectedLabelStyle: kTextTheme.lightTextTheme.displaySmall!
                  .copyWith(fontWeight: FontWeight.w400, fontSize: 11),
              items: const [
                BottomNavigationBarItem(
                  icon: ImageIcon(AssetImage('assets/icons/home.png')),
                  label: 'Home',
                ),
                BottomNavigationBarItem(
                  icon: ImageIcon(AssetImage('assets/icons/globalChat.png')),
                  label: 'Global Text',
                ),
                BottomNavigationBarItem(
                  icon: ImageIcon(AssetImage('assets/icons/events.png')),
                  label: 'Events',
                ),
                BottomNavigationBarItem(
                  icon: ImageIcon(AssetImage('assets/icons/location.png')),
                  label: 'Stadiums',
                ),
                BottomNavigationBarItem(
                  icon: ImageIcon(AssetImage('assets/icons/acct.png')),
                  label: 'Profile',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class NavigationController extends GetxController {
  final Rx<int> selectedIndex = 0.obs;

  List<Widget> get screens {
    final user = UserController.instance.user.value;
    if (user.role == 'Seller') {
      return [
        const HomeScreen(),
        ChatListScreen(),
        EventsScreen(),
        // FixturesNewsScreen(),
        VenuesScreen(),
        ProfileScreen(),
      ];
    } else {
      return [
        const HomeScreen(),
        ChatListScreen(),
        EventsScreen(),
        VenuesScreen(),
        ProfileScreen(),
      ];
    }
  }
///todo: remove this test widget after app completed
  Widget _comingSoonWidget() => Container(
    alignment: Alignment.center,
    child: Text('Coming Soon',
        style: kAppTheme.lightTheme.textTheme.titleLarge),
  );
}
