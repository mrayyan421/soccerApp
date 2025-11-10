// common/widgets/commonWidgets/profileWidgets/goals_bottom_sheet.dart
import 'package:b_t_b/features/personalization/controllers/userController.dart';
import 'package:b_t_b/utils/constants/colorConstants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../loaders/basicLoaders.dart';

class GoalsBottomSheet extends StatefulWidget {
  final ScrollController scrollController;
  const GoalsBottomSheet({super.key, required this.scrollController});

  @override
  State<GoalsBottomSheet> createState() => _GoalsBottomSheetState();
}

class _GoalsBottomSheetState extends State<GoalsBottomSheet> {
  final UserController userController = Get.find();
  late TextEditingController goalsController;

  @override
  void initState() {
    super.initState();
    goalsController = TextEditingController(
      text: userController.user.value.goals ?? '',
    );
  }

  @override
  void dispose() {
    goalsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 16,
          right: 16,
          top: 16,
        ),
        child: SingleChildScrollView(
          controller: widget.scrollController,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Edit Your Goals',
                style: Theme.of(context).textTheme.titleMedium!.copyWith(
                  color: kColorConstants.klAntiqueWhiteColor,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: goalsController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Your Goals',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () async {
                  final newGoal = goalsController.text.trim();
                  if (newGoal.isNotEmpty) {
                    await userController.updateUserGoals(newGoal);
                    Navigator.pop(context);
                  } else {
                    kLoaders.warningSnackBar(
                      title: 'Empty Field',
                      message: 'Please enter a goal before saving.',
                    );
                  }
                },
                child: const Text('Save'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}