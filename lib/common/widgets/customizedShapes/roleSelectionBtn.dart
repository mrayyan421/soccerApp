import 'package:flutter/material.dart';

import '../../../utils/constants/colorConstants.dart';

// Role Selection Button Widget
class RoleSelectionButton extends StatelessWidget {
  final String role;
  final String selectedRole;
  final VoidCallback onPressed;

  const RoleSelectionButton({
    required this.role,
    required this.selectedRole,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = role == selectedRole;

    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 5),
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: isSelected
                ? kColorConstants.klHyperTextColor
                : Colors.grey[300],
            foregroundColor: isSelected ? Colors.white : Colors.black87,
            padding: const EdgeInsets.symmetric(vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: Text(role),
        ),
      ),
    );
  }
}