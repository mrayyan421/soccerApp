import 'package:b_t_b/common/widgets/customizedShapes/appBar.dart';
import 'package:b_t_b/features/personalization/controllers/userController.dart';
import 'package:b_t_b/features/personalization/screens/profile/changeDetailControllers/updateShopNameController.dart';
import 'package:b_t_b/utils/constants/size.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../utils/constants/colorConstants.dart';
import '../../../../../utils/validators/validator.dart';

class ChangeShopName extends StatelessWidget {
  const ChangeShopName({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(UpdateShopNameController());

    return Scaffold(
      appBar: const CustomAppbar(isHome: false, gradientClr1: kColorConstants.klElevatedGrdClr1, gradientClr2: kColorConstants.klElevatedGrdClr2,),


      body: Padding(
        padding: const EdgeInsets.all(kSizes.largePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Headings
            Text(
              'Update Shop name',
              style: Theme.of(context).textTheme.labelMedium,
            ),

            const SizedBox(height: kSizes.mediumPadding),
            Form(
              key: controller.updateShopNameFormKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: controller.shopNameController,
                    validator: (value) => kValidator.validateEmptyText('fullName', value),
                    keyboardType: TextInputType.text,
                    expands: false,
                    decoration: InputDecoration(
                      labelText: UserController.instance.user.value.shopName,
                      prefixIcon: const ImageIcon(AssetImage('assets/icons/fullName.png'),),
                    ),
                  ),

                  const SizedBox(height: kSizes.mediumPadding),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => controller.updateShopName(),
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