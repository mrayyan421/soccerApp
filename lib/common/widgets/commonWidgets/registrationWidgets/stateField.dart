import 'package:flutter/material.dart';
import 'package:b_t_b/utils/constants/colorConstants.dart';

class StateField extends StatelessWidget {
  final String title;
  final bool isSelected;

  const StateField({
    Key? key,
    required this.title,
    required this.isSelected,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        gradient: isSelected
            ? const LinearGradient(
          colors: [
            kColorConstants.klElevatedGrdClr1,
            kColorConstants.klElevatedGrdClr2,
          ],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        )
            : null,
        color: isSelected ? null : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300, width: 1),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.black,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          if (isSelected)
            const Icon(Icons.check_circle, color: Colors.white),
        ],
      ),
    );
  }
}
