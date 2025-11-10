// common/widgets/commonWidgets/profileWidgets/story_edit_bottom_sheet.dart
import 'package:b_t_b/features/personalization/controllers/sellerStoryController.dart';
import 'package:b_t_b/utils/constants/colorConstants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class StoryEditBottomSheet extends StatefulWidget {
  const StoryEditBottomSheet({super.key});

  @override
  State<StoryEditBottomSheet> createState() => _StoryEditBottomSheetState();
}

class _StoryEditBottomSheetState extends State<StoryEditBottomSheet> {
  final StoryController storyController = Get.find();
  late TextEditingController storyControllerText;

  @override
  void initState() {
    super.initState();
    storyControllerText = TextEditingController(
      text: storyController.sellerStory.value?.successStory ?? '',
    );
  }

  @override
  void dispose() {
    storyControllerText.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 16,
        right: 16,
        top: 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Edit My Story',
            style: Theme.of(context).textTheme.titleMedium!.copyWith(
              color: kColorConstants.klAntiqueWhiteColor,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: storyControllerText,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: 'Your Story',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () async {
              final storyText = storyControllerText.text.trim();
              if (storyText.isNotEmpty) {
                await storyController.updateStory(successStory: storyText);
                // ignore: use_build_context_synchronously
                Navigator.pop(context);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}