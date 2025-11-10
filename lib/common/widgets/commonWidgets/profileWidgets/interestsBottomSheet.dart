// common/widgets/commonWidgets/profileWidgets/interests_bottom_sheet.dart
import 'package:b_t_b/features/personalization/controllers/userController.dart';
import 'package:b_t_b/utils/constants/colorConstants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class InterestsBottomSheet extends StatelessWidget {
  InterestsBottomSheet({super.key});

  final UserController userController = Get.find();
  final List<String> availableInterests = const [
    'Athletics',
    'Fitness',
    'Health',
    'Running',
    'Yoga',
    'Soccer'
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 16,
        right: 16,
        top: 16,
      ),
      child: Obx(
            () => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Edit Interests',
              style: Theme.of(context).textTheme.titleMedium!.copyWith(
                color: kColorConstants.klAntiqueWhiteColor,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: availableInterests.map((interest) {
                final selected = userController.interests.contains(interest);
                return ChoiceChip(
                  label: Text(interest),
                  selected: selected,
                  onSelected: (_) {
                    userController.toggleInterest(interest);
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () async {
                await userController.updateUserInterests(
                  userController.interests.toList(),
                );
                Future.delayed(const Duration(milliseconds: 300), () {
                  if (Navigator.canPop(context)) Navigator.pop(context);
                });
              },
              child: const Text('Save Interests'),
            ),
          ],
        ),
      ),
    );
  }
}