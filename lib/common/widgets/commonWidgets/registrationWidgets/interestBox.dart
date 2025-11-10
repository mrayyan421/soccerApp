import 'package:flutter/material.dart';

import '../../../../features/authentication/models/registrationModels/interestModel.dart';

class InterestBox extends StatelessWidget {
  final Interest interest;
  final VoidCallback onTap;

  const InterestBox({Key? key, required this.interest, required this.onTap}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        decoration: BoxDecoration(
          color: interest.isSelected ? Colors.blue[800] : Colors.blue[300],
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            if (!interest.isSelected)
              BoxShadow(
                color: Colors.grey.withOpacity(0.3),
                blurRadius: 4,
                offset: const Offset(2, 2),
              ),
          ],
        ),
        child: Text(
          interest.name,
          style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }
}
