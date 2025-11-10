// common/widgets/commonWidgets/profileWidgets/date_picker_bottom_sheet.dart
import 'package:b_t_b/features/personalization/controllers/userController.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DatePickerBottomSheet {
  static Future<void> show(BuildContext context) async {
    final UserController userController = Get.find();

    final pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );

    if (pickedDate != null) {
      await userController.updateDateOfBirth(pickedDate);
    }
  }
}