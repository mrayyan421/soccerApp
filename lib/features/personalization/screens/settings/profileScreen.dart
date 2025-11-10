import 'dart:io';
import 'package:b_t_b/common/widgets/commonWidgets/profileWidgets/countryPickerTile.dart';
import 'package:b_t_b/common/widgets/customizedShapes/appBar.dart';
import 'package:b_t_b/features/personalization/controllers/sellerStoryController.dart';
import 'package:b_t_b/utils/constants/colorConstants.dart';
import 'package:b_t_b/utils/device/deviceComponents.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/widgets/commonWidgets/profileWidgets/datePickerBottomSheet.dart';
import '../../../../common/widgets/commonWidgets/profileWidgets/goalsBottomSheet.dart';
import '../../../../common/widgets/commonWidgets/profileWidgets/header.dart';
import '../../../../common/widgets/commonWidgets/profileWidgets/info.dart';
import '../../../../common/widgets/commonWidgets/profileWidgets/interestsBottomSheet.dart';
import '../../../../common/widgets/commonWidgets/profileWidgets/photoGrid.dart';
import '../../../../common/widgets/commonWidgets/profileWidgets/roleSelectionBottomSheet.dart';
import '../../../../common/widgets/commonWidgets/profileWidgets/showStoryBottomSheet.dart';
import '../../../../common/widgets/commonWidgets/profileWidgets/statCardProfile.dart';
import '../../../../common/widgets/commonWidgets/profileWidgets/upcomingEvent.dart';
import '../../../../common/widgets/loaders/basicLoaders.dart';
import '../../../../utils/constants/size.dart';
import '../../controllers/userController.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final UserController userController = Get.find();
  final StoryController storyController = Get.put(StoryController());
  bool _initialDataLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  void _loadInitialData() {
    if (!_initialDataLoaded) {
      userController.fetchUserRecord().then((_) {
        if (mounted) {
          setState(() {
            _initialDataLoaded = true;
          });
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppbar(
        gradientClr1: kColorConstants.klElevatedGrdClr1,
        gradientClr2: kColorConstants.klElevatedGrdClr2,
      ),
      backgroundColor: Colors.grey[100],
      body: RefreshIndicator(
        onRefresh: () async {
          await userController.fetchUserRecord();
        },
        child: Obx(() {
          if (userController.profileLoading.value && !_initialDataLoaded) {
            return const Center(child: CircularProgressIndicator());
          }

          if (userController.user.value.uid.isEmpty && _initialDataLoaded) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.person_outline, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text(
                    'No user data found',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => userController.fetchUserRecord(),
                    child: const Text('Retry Loading Data'),
                  ),
                ],
              ),
            );
          }

          return SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              children: [
                // Header Section - Reduced height
                SizedBox(
                  height: 200, // Further reduced height
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      // Background Cover Image - Smaller
                      Container(
                        height: 120, // Reduced cover image height
                        width: double.infinity,
                        decoration: BoxDecoration(
                          image: DecorationImage(
                            image: AssetImage('assets/images/default_cover.jpg'),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),

                      // Profile Header Content - Positioned higher
                      Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        child: ProfileHeader(
                          coverImage: 'assets/images/default_cover.jpg',
                          avatarImage: userController.user.value.profilePic ?? '',
                          name: '${userController.user.value.firstName} ${userController.user.value.lastName}',
                          username: userController.user.value.email,
                        ),
                      ),
                    ],
                  ),
                ),

                // Content Section - Starts immediately after header
                Container(
                  margin: const EdgeInsets.only(top: 0), // Remove top margin
                  padding: const EdgeInsets.symmetric(horizontal: kSizes.mediumPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 10), // Reduced spacing

                      Obx(() {
                        if (storyController.sellerStory.value == null) {
                          return const SizedBox.shrink();
                        }
                        return InfoSection(
                          title: "My Story",
                          content: storyController.sellerStory.value!.successStory,
                          onEdit: () => _showStoryEditBottomSheet(context),
                        );
                      }),

                      // Date of Birth Section
                      InfoSection(
                        title: 'Date of Birth',
                        content: userController.user.value.dob != null
                            ? '${userController.user.value.dob!.day}/${userController.user.value.dob!.month}/${userController.user.value.dob!.year}'
                            : 'Select your date of birth',
                        onEdit: () => _showDatePickerBottomSheet(context),
                      ),

                      // 🧩 Interests Section
                      InfoSection(
                        title: "Interests",
                        content: userController.user.value.interests.isEmpty
                            ? "Add your interests"
                            : userController.user.value.interests.join(" | "),
                        onEdit: () => _showInterestsBottomSheet(context),
                      ),

                      // Goals Section
                      InfoSection(
                        title: 'Goals',
                        content: userController.user.value.goals?.isNotEmpty == true
                            ? userController.user.value.goals!
                            : 'Add your goals',
                        onEdit: () => _showGoalsBottomSheet(context),
                      ),

                      // 🆕 ROLE SECTION
                      InfoSection(
                        title: "Role",
                        content: userController.currentRoleDisplay,
                        onEdit: () => _showRoleSelectionBottomSheet(context),
                      ),

                      InfoSection(
                        title: 'Height',
                        content: userController.height.value.isNotEmpty
                            ? userController.height.value
                            : 'Add your height',
                        onEdit: _openHeightIncrease,
                      ),

                      InfoSection(
                        title: 'Weight',
                        content: userController.weight.value.isNotEmpty
                            ? userController.weight.value
                            : 'Add your weight',
                        onEdit: _openWeightIncrease,
                      ),

                      const CountryPickerTile(),

                      const SizedBox(height: 16), // Reduced spacing

                      ///TODO: update model with follower's following feilds and uncomment this after calling controller mthd in this
                      /*// 🧮 Stats Row
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            ProfileScreenStatCard(
                              label: "Followers",
                              value: "9.5k",// use variable here and controller method invoke for fetching followers
                              color: Colors.blue,
                            ),
                            SizedBox(width: 10),
                            ProfileScreenStatCard(
                              label: "Posts",
                              value: "7", // use variable here and controller method invoke for fetching posts
                              color: Colors.purple,
                            ),
                            SizedBox(width: 10),
                            ProfileScreenStatCard(
                              label: "Following", // use variable here and controller method invoke for fetching people being followed
                              value: "11",
                              color: Colors.teal,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16), // Reduced spacing

                      // 🖼️ Photo Grid
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Photos",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 8), // Reduced spacing
                            PhotoGrid(photos: [
                              'assets/images/pic1.jpg',
                              'assets/images/pic2.jpg',
                              'assets/images/pic3.jpg',
                            ]),
                          ],
                        ),
                      ),*/
                      const SizedBox(height: 16), // Reduced spacing

                      // 📅 Upcoming Event
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Upcoming Events",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 8), // Reduced spacing
                           /* UpcomingEventCard(
                              date: "28\nSept",
                              title: "High School Football Game",
                              image: 'assets/images/event.jpg',
                            ),*/
                          ],
                        ),
                      ),

                      const SizedBox(height: 30), // Reduced bottom padding
                    ],
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  // ... rest of your methods remain the same
  void _showRoleSelectionBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => RoleSelectionBottomSheet(),
    );
  }

  void _showStoryEditBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => const StoryEditBottomSheet(),
    );
  }

  void _showDatePickerBottomSheet(BuildContext context) {
    DatePickerBottomSheet.show(context);
  }

  void _showInterestsBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => InterestsBottomSheet(),
    );
  }

  void _showGoalsBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        minChildSize: 0.4,
        maxChildSize: 0.95,
        builder: (context, scrollController) {
          return GoalsBottomSheet(scrollController: scrollController);
        },
      ),
    );
  }

  void _openHeightIncrease() {
    final UserController userController = Get.find();

    int currentHeight = 170;
    if (userController.height.value.isNotEmpty) {
      final match = RegExp(r'(\d+)').firstMatch(userController.height.value);
      if (match != null) {
        currentHeight = int.tryParse(match.group(1)!) ?? 170;
      }
    }

    final selectedHeight = currentHeight.obs;

    Get.dialog(
      AlertDialog(
        title: const Text('Set Height'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Obx(() => Text(
              '${selectedHeight.value} cm',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            )),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.remove_circle_outline, size: 32),
                  color: Colors.red,
                  onPressed: () {
                    if (selectedHeight.value > 100) {
                      selectedHeight.value--;
                    }
                  },
                ),
                const SizedBox(width: 20),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline, size: 32),
                  color: Colors.green,
                  onPressed: () {
                    if (selectedHeight.value < 250) {
                      selectedHeight.value++;
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 10),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              userController.updateUserHeight('${selectedHeight.value} cm');
              Get.back();
            },
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }

  void _openWeightIncrease() {
    final UserController userController = Get.find();

    int currentWeight = 50;
    if (userController.weight.value.isNotEmpty) {
      final match = RegExp(r'(\d+)').firstMatch(userController.weight.value);
      if (match != null) {
        currentWeight = int.tryParse(match.group(1)!) ?? 50;
      }
    }

    final selectedWeight = currentWeight.obs;

    Get.dialog(
      AlertDialog(
        title: const Text('Set Weight'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Obx(() => Text(
              '${selectedWeight.value} kg',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            )),
            const SizedBox(height: 20),
            Obx(() => Text(
              '${selectedWeight.value} kg (${_calculateBMI(selectedWeight.value)} BMI)',
              style: TextStyle(
                fontSize: 14,
                color: _getBMIColor(selectedWeight.value),
              ),
            )),
            const SizedBox(height: 20),
            Obx(() => Slider(
              value: selectedWeight.value.toDouble(),
              min: 50,
              max: 200,
              divisions: 150,
              label: '${selectedWeight.value} kg',
              onChanged: (value) {
                selectedWeight.value = value.round();
              },
            )),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              userController.updateUserWeight('${selectedWeight.value} kg');
              Get.back();
            },
            child: const Text('Save Weight'),
          ),
        ],
      ),
    );
  }

  String _calculateBMI(int weight) {
    final heightInMeters = 1.70;
    final bmi = weight / (heightInMeters * heightInMeters);
    return bmi.toStringAsFixed(1);
  }

  Color _getBMIColor(int weight) {
    final heightInMeters = 1.70;
    final bmi = weight / (heightInMeters * heightInMeters);

    if (bmi < 18.5) return Colors.orange;
    if (bmi < 25) return Colors.green;
    if (bmi < 30) return Colors.orange;
    return Colors.red;
  }
}