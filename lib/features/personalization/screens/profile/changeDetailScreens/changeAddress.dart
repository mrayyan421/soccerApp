import 'package:b_t_b/common/widgets/customizedShapes/appBar.dart';
import 'package:b_t_b/utils/constants/size.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../utils/constants/colorConstants.dart';
import '../../../../../utils/validators/validator.dart';
import '../changeDetailControllers/updateNameController.dart';

class ChangeNameScreen extends StatelessWidget {
  const ChangeNameScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(UpdateNameController());

    return Scaffold(
      appBar: const CustomAppbar(isHome: false, gradientClr1: kColorConstants.klElevatedGrdClr1, gradientClr2: kColorConstants.klElevatedGrdClr2,),


      body: Padding(
        padding: const EdgeInsets.all(kSizes.largePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Headings
            Text(
              'Update Name',
              style: Theme.of(context).textTheme.labelMedium,
            ),

            const SizedBox(height: kSizes.mediumPadding),
            Form(
              key: controller.updateUserNameFormKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: controller.firstNameController,
                    validator: (value) => kValidator.validateEmptyText('fullName', value),
                    expands: false,
                    decoration: const InputDecoration(
                      labelText: 'Full Name',
                      prefixIcon: ImageIcon(AssetImage('assets/icons/fullName.png'),),
                    ),
                  ),

                  const SizedBox(height: kSizes.mediumPadding),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => controller.updateUserName(),
                      child: const Text('Save Changes'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}