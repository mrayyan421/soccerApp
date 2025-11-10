import 'package:flutter/material.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';

import '../../../../features/authentication/controllers/registrationController.dart';
import '../../../../utils/constants/colorConstants.dart';
import '../../textWidgetRegistrationScreen.dart';

class TermsAndConditions extends StatelessWidget {
  const TermsAndConditions({
    super.key,
    required this.controller,
  });

  final RegistrationController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const textWidgetRegistrationScreen(
            text: 'I accept the ',
            clr: Colors.black87,
          ),
          GestureDetector(
            onTap: () =>                                 controller.privacyPolicyPageNav(),
            child: const textWidgetRegistrationScreen(
              text: 'Terms & Conditions',
              clr: kColorConstants.klHyperTextColor,
            ),
          ),
          Obx(() => Checkbox(
            value: controller.isTermsAccepted.value,
            onChanged: (value) {
              controller.isTermsAccepted.value = value ?? false;
              //Debug this!!!!!            // loginCtrl.
            },
          )),
        ],
      ),
    );
  }
}