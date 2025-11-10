// features/authentication/screens/events/eventsScreen.dart
import 'dart:io';
import 'package:b_t_b/common/widgets/commonWidgets/eventWidgets/dropDown.dart';
import 'package:b_t_b/common/widgets/commonWidgets/registrationWidgets/fileUploadBox.dart';
import 'package:b_t_b/common/widgets/commonWidgets/registrationWidgets/textfield.dart';
import 'package:b_t_b/common/widgets/customizedShapes/appBar.dart';
import 'package:b_t_b/common/widgets/loaders/basicLoaders.dart';
import 'package:b_t_b/utils/constants/colorConstants.dart';
import 'package:b_t_b/utils/constants/size.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../features/authentication/controllers/eventController.dart';
import '../chatScreen/mapPicker.dart';
import '../../../../features/personalization/controllers/userController.dart';
import '../../../authentication/screens/registration/resgistration6.dart';
import 'mapPicker.dart';

class EventsScreen extends StatelessWidget {
  EventsScreen({super.key});

  final  eventController = Get.put(EventController());
  final  userController = Get.put(UserController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppbar(
        gradientClr1: kColorConstants.klElevatedGrdClr1,
        gradientClr2: kColorConstants.klElevatedGrdClr2,
        // isHome: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const SizedBox(height: 16),
            const Text(
                "Post an Event",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)
            ),

            const SizedBox(height: 20),
            CustomTextField(
              label: "Event Title",
              hint: "Enter event title",
              onChanged: eventController.updateTitle,
            ),

            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          kColorConstants.klElevatedGrdClr1,
                          kColorConstants.klElevatedGrdClr2
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: eventController.dateTime.value,
                          firstDate: DateTime(1950),
                          lastDate: DateTime(2100),
                        );
                        if (picked != null) {
                          eventController.updateDateTime(picked);
                        }
                      },
                      child: Obx(() => Text(
                        "${eventController.dateTime.value.day}/${eventController.dateTime.value.month}/${eventController.dateTime.value.year}",
                        style: const TextStyle(fontWeight: FontWeight.w500, color: Colors.white),
                      )),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Obx(() => GestureDetector(
                    onTap: () => Get.to(() => MapPickerPageEvents(
                     /* onPlaceSelected: (placeName) {
                        eventController.updatePlace(placeName);
                      },*/
                    )),
                    child: Container(
                      height: 50,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade400),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      alignment: Alignment.centerLeft,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Text(
                        eventController.selectedPlace.value.isEmpty
                            ? 'Select location'
                            : eventController.selectedPlace.value,
                        style: const TextStyle(color: Colors.black87),
                      ),
                    ),
                  )),
                ),
              ],
            ),

            const SizedBox(height: 20),
            EventTypePicker(
              selectedType: eventController.eventType.value,
              onChanged: eventController.updateEventType,
            ),

            const SizedBox(height: 20),
            CustomTextField(
              label: "Description",
              hint: "Write description",
              maxLines: 4,
              onChanged: eventController.updateDescription,
            ),

            const SizedBox(height: 20),
            Obx(() => FileUploadBox(
              onTap: eventController.pickFiles,
              files: eventController.attachments.map((f) => f.path).toList(),
            )),

            const SizedBox(height: 30),
            Row(
              children: [
                Expanded(
                  child: Obx(() => Container(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          kColorConstants.klElevatedGrdClr1,
                          kColorConstants.klElevatedGrdClr2,
                        ],
                        begin: Alignment.bottomLeft,
                        end: Alignment.topRight,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ElevatedButton(
                      onPressed: eventController.isLoading.value ? null : _createEvent,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Container(
                        alignment: Alignment.center,
                        constraints: const BoxConstraints(minHeight: 45),
                        child: eventController.isLoading.value
                            ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                            : const Text(
                          "Post Event",
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  )),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton(
                    onPressed: (){
                      print('btn prsd');
                      Get.snackbar('title', 'message');
                    },
                    /*{
                      // Save as draft functionality
                      Get.to(const RegistrationPage6(), transition: Transition.leftToRightWithFade);
                    },*/
                    child: const Text("Save as Draft"),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }

  void _createEvent() async {
    // Set user info
    if (userController.user.value.uid.isEmpty) {
      kLoaders.errorSnackBar(title: 'Authentication Error', message: 'User not authenticated');
      return;
    }

    eventController.setUserInfo(
      userController.user.value.uid,
      userController.user.value.email,
    );

    // Validate fields
    if (eventController.title.value.isEmpty) {
      kLoaders.errorSnackBar(title: 'Validation Error', message: 'Please enter event title');
      return;
    }

    if (eventController.eventType.value.isEmpty) {
      kLoaders.errorSnackBar(title: 'Validation Error', message: 'Please select event type');
      return;
    }

    if (eventController.selectedPlace.value.isEmpty) {
      kLoaders.errorSnackBar(title: 'Validation Error', message: 'Please select location');
      return;
    }

    // Create event - snackbars are handled inside the controller
    await eventController.createEvent();
    /*Get.showSnackbar(  GetSnackBar(
      title: 'Success',
      message: 'Event created successfully!',
      duration: Duration(seconds: 3),
      snackPosition: SnackPosition.TOP, // Options: TOP, BOTTOM
      backgroundColor: Colors.green,
      margin: EdgeInsets.all(12),
      borderRadius: 8,
      icon: Icon(Icons.check_circle, color: Colors.white),
    ),
    );*/
  }
}