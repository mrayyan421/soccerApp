import 'dart:io';
import 'package:b_t_b/common/styles/boxShadow.dart';
import 'package:b_t_b/common/widgets/commonWidgets/popups/warningPopup.dart';
import 'package:b_t_b/common/widgets/loaders/basicLoaders.dart';
import 'package:b_t_b/features/personalization/controllers/userController.dart';
import 'package:b_t_b/features/personalization/screens/aboutUs/aboutUs.dart';
import 'package:b_t_b/features/personalization/screens/address/addressMain/address.dart';
import 'package:b_t_b/features/personalization/screens/sellerStory/sellerStoryScreen.dart';
import 'package:b_t_b/features/shop/controllers/homeController.dart';
import 'package:b_t_b/utils/constants/colorConstants.dart';
import 'package:b_t_b/utils/constants/size.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import '../../../../common/widgets/listTileWidgetSettingsScreen.dart';
import '../../../../common/widgets/commonWidgets/shimmers/shimmerEffect.dart';
import '../../../../data/repositories/authenticationRepository/authenticationRepository.dart';
import '../../controllers/sellerStoryController.dart';
import '../chatScreen/chatManagement.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  _SettingsScreenState createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _locationServicesEnabled = false;

  @override
  void initState() {
    super.initState();
    _checkLocationStatus();
  }

  Future<void> _checkLocationStatus() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    LocationPermission permission = await Geolocator.checkPermission();

    setState(() {
      _locationServicesEnabled = serviceEnabled &&
          (permission == LocationPermission.always ||
              permission == LocationPermission.whileInUse);
    });
  }

  Future<void> _showLocationPermissionDialog() async {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Location Access Required"),
          content: const Text(
            "BTB needs access to your location to provide personalized services. "
                "Would you like to enable location services?",
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(false);
                setState(() => _locationServicesEnabled = false);
              },
              child: const Text("Deny",style: TextStyle(color: kColorConstants.klAntiqueWhiteColor),),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop(true);
                await _requestLocationPermission();
              },
              child: const Text("Allow",style: TextStyle(color: kColorConstants.klAntiqueWhiteColor)),
            ),
          ],
        );
      },
    );
  }

  Future<void> _requestLocationPermission() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();

        if (permission == LocationPermission.denied) {
          throw Exception('Location permissions are denied');
        }
      }

      if (permission == LocationPermission.deniedForever) {
        throw Exception('Location permissions are permanently denied');
      }

      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        // Prompt user to enable location services
        if (Platform.isAndroid || Platform.isIOS) {
          await Geolocator.openLocationSettings();
        }
        throw Exception('Location services are disabled');
      }

      // Get current position
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.best,
      );

      setState(() => _locationServicesEnabled = true);
      kLoaders.customToast(
        message: "Lat: ${position.latitude.toStringAsFixed(4)}, Lng: ${position.longitude.toStringAsFixed(4)}",
      );

    } catch (e) {
      setState(() => _locationServicesEnabled = false);

      Get.snackbar(
        "Location Error",
        e.toString().replaceAll('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
    }
  }

  Future<void> _disableLocationServices() async {
    setState(() => _locationServicesEnabled = false);

    Get.snackbar(
      "Location Disabled",
      "You turned off location access",
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.orangeAccent,
      colorText: Colors.white,
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(UserController());

    return Scaffold(
      backgroundColor: kColorConstants.klPrimaryColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: kColorConstants.klPrimaryColor,
        title: const Text(
          "Settings",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
        ),
        centerTitle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
        ),
        leading: GestureDetector(
          onTap: () => Get.back(),
          child: const ImageIcon(
            AssetImage('assets/icons/leftArrow.png'),
            color: Colors.white,
          ),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(kSizes.mediumPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            /// 🟢 Profile Card with gradient dissolve effect
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Container(
                decoration: const BoxDecoration(
                  color: Color.fromRGBO(255,255,255,0.9),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Obx(() {
                    final user = controller.user.value;
                    final img = user.profilePic!.isNotEmpty
                        ? NetworkImage(user.profilePic!)
                        : const AssetImage('assets/icons/acct.png')
                    as ImageProvider;

                    return Column(
                      children: [
                        Hero(
                          tag: 'settingsProfileIconTag',
                          child: CircleAvatar(
                            radius: 45,
                            backgroundImage: img,
                          ),
                        ),
                        const SizedBox(height: 12),
                        controller.profileLoading.value
                            ? const ShimmerEffect(width: 100, height: 20)
                            : Text(
                          user.fullName,
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 6),
                        Chip(
                          label: Text("${user.role} Account"),
                          backgroundColor:
                          const Color.fromRGBO(256, 256, 256, 0.1),
                          labelStyle: TextStyle(
                            color: kColorConstants.klPrimaryColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 10),
                        OutlinedButton.icon(
                          onPressed: () =>
                              HomeController.instance.editCredentials(),
                          style: OutlinedButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            side: BorderSide(
                              color: kColorConstants.klPrimaryColor,
                            ),
                          ),
                          icon: const ImageIcon(
                            AssetImage('assets/icons/edit.png'),
                            size: 18,
                          ),
                          label: const Text("Edit Profile"),
                        ),
                      ],
                    );
                  }),
                ),
              ),
            ),

            const SizedBox(height: 10),

            /// 🟢 Settings Options Card
            Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: kColorConstants.klAntiqueWhiteColor.withOpacity(0.9),
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [kBoxShadow.verticalBoxShadow],
              ),
              child: Column(
                children: [
                  SettingsListTileWidget(
                    precedingIcon: 'assets/icons/chat.png',
                    title: "Chat Management",
                    subtitle: "Manage your Account here",
                    onTap: () => Get.to(
                      ChatManagementScreen(),
                      transition: Transition.leftToRightWithFade,
                      duration: const Duration(milliseconds: 700),
                    ),
                  ),
                  SettingsListTileWidget(
                    precedingIcon: 'assets/icons/customerManagement.png',
                    title: "Support & Help Center",
                    subtitle: "Contact 24/7 available support",
                    onTap: () => Get.to(
                      const AboutUsScreen(),
                      transition: Transition.leftToRightWithFade,
                      duration: const Duration(milliseconds: 700),
                    ),
                  ),
                  SettingsListTileWidget(
                    precedingIcon: 'assets/icons/location.png',
                    title: "Location Services",
                    subtitle: "Enable/Disable Location",
                    onTap: () => Get.to(const UserAddressScreen(), transition: Transition.downToUp),
                    trailing: Switch(
                      value: _locationServicesEnabled,
                      onChanged: (val) async {
                        if (val) {
                          await _showLocationPermissionDialog();
                        } else {
                          await _disableLocationServices();
                        }
                      },
                    ),
                  ),
                  // if (UserController.instance.user.value.role == 'Seller')
                    SettingsListTileWidget(
                      precedingIcon: 'assets/icons/analytics.png',
                      title: "Seller Story",
                      subtitle: "Add your experience & story",
                      onTap: () => Get.to(
                        SellerStoryScreen(),
                        transition: Transition.downToUp,
                        duration: const Duration(milliseconds: 700),
                      ),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 15),

            ElevatedButton.icon(
              onPressed: () {
                Get.dialog(
                  Warningpopup(
                    warningText: 'Are you sure you want to logout?',
                    confirmTxt: 'Logout',
                    onPressed: () async {
                      await AuthenticationRepository.instance.logout();
                      Get.back();
                    },
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              icon: const ImageIcon(
                AssetImage('assets/icons/leftArrow.png'),
                color: kColorConstants.klAntiqueWhiteColor,
              ),
              label: const Text(
                'Logout',
                style: TextStyle(fontSize: 16, color: kColorConstants.klAntiqueWhiteColor),
              ),
            ),
          ],
        ),
      ),
    );
  }
}