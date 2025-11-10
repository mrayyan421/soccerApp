import 'package:flutter/material.dart';

class HighlightBox extends StatelessWidget {
  final String title;
  final IconData? icon;
  final bool isSelected;

  const HighlightBox({
    Key? key,
    required this.title,
    this.icon,
    this.isSelected = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: BoxDecoration(
        border: Border.all(
          color: isSelected ? Colors.blue.shade700 : Colors.blue,
          width: 2,
        ),
        borderRadius: BorderRadius.circular(30),
        color: isSelected ? Colors.blue.shade700.withOpacity(0.2) : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) Icon(icon, color: Colors.blue),
          if (icon != null) const SizedBox(width: 8),
          Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.blue.shade800,
            ),
          ),
        ],
      ),
    );
  }
}
