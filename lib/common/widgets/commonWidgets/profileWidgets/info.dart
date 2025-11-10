import 'package:b_t_b/utils/constants/colorConstants.dart';
import 'package:flutter/material.dart';

class InfoSection extends StatelessWidget {
  final String title;
  final String content;
  final VoidCallback? onEdit;
  final TextStyle? contentStyle; // 👈 Add this

  const InfoSection({
    super.key,
    required this.title,
    required this.content,
    this.onEdit,
    this.contentStyle, // 👈 Include in constructor
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium!.copyWith(
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
              if (onEdit != null)
                IconButton(
                  style: IconButtonTheme.of(context).style,
                  icon: const Icon(Icons.edit, size: 28, ),
                  onPressed: onEdit,
                  tooltip: 'Edit $title',
                  padding: const EdgeInsets.all(3.0),
                  constraints: const BoxConstraints(),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            content,
            style: contentStyle ?? TextStyle(color: Colors.grey[700], fontSize: 14), // 👈 Use custom style
          ),
        ],
      ),
    );
  }
}
