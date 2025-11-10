import 'package:b_t_b/features/authentication/screens/registration/resgistration6.dart';
import 'package:b_t_b/features/personalization/controllers/addressController.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/widgets/commonWidgets/registrationWidgets/fileUploadBox.dart';
import '../../../../common/widgets/commonWidgets/registrationWidgets/textfield.dart';
import '../../../../common/widgets/customizedShapes/appBar.dart';
import '../../../../utils/constants/colorConstants.dart';
import '../../../personalization/controllers/userController.dart';
import '../../../personalization/screens/events/mapPicker.dart';
import '../../controllers/eventController.dart';
import '../../../personalization/screens/chatScreen/mapPicker.dart';

class RegistrationPage10 extends StatelessWidget {
  final controller = Get.put(EventController());
  final addressController = Get.put(AddressController());

  RegistrationPage10({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppbar(gradientClr1: kColorConstants.klElevatedGrdClr1, gradientClr2: kColorConstants.klElevatedGrdClr2,isHome: false,),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Hero(
              tag:'LoginScreenTag',
              child: CircleAvatar(
                radius: 50,
                backgroundImage: UserController.instance.user.value.profilePic != null && UserController.instance.user.value.profilePic!.isNotEmpty
                    ? CachedNetworkImageProvider(UserController.instance.user.value.safeImageUrl ?? '')
                    : const AssetImage('assets/icons/acct.png') as ImageProvider,
              ),
            ),
            const SizedBox(height: 16),
            const Text("Post an Event", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),

            const SizedBox(height: 20),
            CustomTextField(
              label: "Event Title",
              hint: "Enter event title",
              onChanged: controller.updateTitle,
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
                          initialDate: DateTime.now(),
                          firstDate: DateTime(2019),
                          lastDate: DateTime(2100),
                        );
                        if (picked != null) controller.updateDateTime(picked);
                      },
                      child: Obx(() => Text(
                        controller.dateTime.value.toString().split(" ").first,
                        style: const TextStyle(fontWeight:FontWeight.w500,color: Colors.white),
                      )),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Obx(() => GestureDetector(
                    onTap: () {
                      Get.to(() => MapPickerPageEvents());
                    },
                    child: Container(
                      height: 50,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade400),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      alignment: Alignment.centerLeft,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Text(
                        controller.selectedPlace.value.isEmpty
                            ? 'Select location'
                            : controller.selectedPlace.value,
                        style: const TextStyle(color: Colors.black87),
                      ),
                    ),
                  )),
                ),
              ],
            ),


            const SizedBox(height: 20),
            DropdownButtonFormField<String>(
              items: ['Campaign', 'Webinar', 'Workshop','Other']
                  .map((type) => DropdownMenuItem(value: type, child: Text(type)))
                  .toList(),
              onChanged: (val) => controller.updateEventType(val ?? ""),
              decoration: const InputDecoration(labelText: "Event Type"),
            ),

            const SizedBox(height: 20),
            CustomTextField(
              label: "Description",
              hint: "Write description",
              maxLines: 4,
              onChanged: controller.updateDescription,
            ),

            const SizedBox(height: 20),
            Obx(() => FileUploadBox(
              onTap: controller.pickFiles,
              files: controller.attachments.map((f) => f.path).toList(),
            )),

            const SizedBox(height: 30),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: controller.createEvent,
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.zero, // remove default padding
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 4,
                      backgroundColor: Colors.transparent, // important
                      shadowColor: Colors.transparent,
                    ),
                    child: Ink(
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
                      child: Container(
                        alignment: Alignment.center,
                        constraints: const BoxConstraints(minHeight: 45),
                        child: const Text(
                          "Post Event",
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  )
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      ///TODO: implement draft in controller by saving feilds locally in controller.
                      Get.to(const RegistrationPage6(),transition:Transition.leftToRightWithFade);
                    },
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
}
