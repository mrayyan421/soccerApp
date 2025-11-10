import 'package:flutter/material.dart';

import '../../features/authentication/controllers/interestController.dart';
import '../constants/colorConstants.dart';

Widget buildPosterPreview(InterestController controller) {
  switch (controller.userPosterType.value) {
    case "image":
      return ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Image.file(
          controller.userPoster.value!,
          fit: BoxFit.cover,
          width: double.infinity,
        ),
      );

    case "video":
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.videocam, size: 40, color: Colors.grey),
            const SizedBox(height: 10),
            Text(controller.userPosterName.value,
                style: const TextStyle(fontWeight: FontWeight.bold,color: kColorConstants.klShapeColor)),
          ],
        ),
      );

    case "pdf":
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.picture_as_pdf, size: 40, color: Colors.red),
            const SizedBox(height: 10),
            Text(controller.userPosterName.value,
                style: const TextStyle(fontWeight: FontWeight.bold,color: kColorConstants.klShapeColor)),
          ],
        ),
      );

    default:
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.insert_drive_file, size: 40, color: Colors.grey),
            const SizedBox(height: 10),
            Text(controller.userPosterName.value,
                style: const TextStyle(fontWeight: FontWeight.bold,color: kColorConstants.klShapeColor)),
          ],
        ),
      );
  }
}
