import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:b_t_b/utils/constants/colorConstants.dart';

class LoginCheckboxRow extends StatelessWidget {
  final RxBool rememberMe;
  final VoidCallback onForgotTap;

  const LoginCheckboxRow({
    super.key,
    required this.rememberMe,
    required this.onForgotTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Obx(() => Row(
          children: [
            Checkbox(
              value: rememberMe.value,
              onChanged: (value) => rememberMe.value = value!,
            ),
            Text("Remember Me",
                style: Theme.of(context).textTheme.bodySmall),
          ],
        )),
        TextButton(
          onPressed: onForgotTap,
          child:  Text(
            "Forgot Password?",
            style: Theme.of(context).textTheme.displaySmall!.copyWith(
              color: kColorConstants.klHyperTextColor,
              fontStyle: FontStyle.italic,
              fontWeight: FontWeight.w400,
            ),
          ),
        )
      ],
    );
  }
}
