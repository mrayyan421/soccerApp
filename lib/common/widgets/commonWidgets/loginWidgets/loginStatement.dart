import 'package:b_t_b/utils/constants/size.dart';
import 'package:flutter/material.dart';

import '../../../../features/authentication/controllers/initialScreenControllers.dart';
import '../../../../utils/constants/colorConstants.dart';


class LoginStatetment extends StatelessWidget {
  final VoidCallback onTap;
  final String navVar;
  final String statement;
  const LoginStatetment({
    super.key,
    required this.onTap,
    required this.statement,
    required this.navVar
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Text.rich(
        TextSpan(
          text: statement,
          style: Theme.of(context).textTheme.bodySmall,
          children: [
            // SizedBox(width: kSizes.smallPadding,),
            TextSpan(
                text: '  '+navVar,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: kColorConstants.klHyperTextColor,
                    fontStyle: FontStyle.italic,
                    fontWeight: FontWeight.w700
                )
            )
          ],
        ),
      ),
    );
  }
}