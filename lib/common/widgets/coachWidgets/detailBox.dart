import 'package:flutter/material.dart';


class footballerCardDetailScreen extends StatelessWidget {
  final String title;
  final Color? boxColor;
  final Color? textColor;
  const footballerCardDetailScreen({
    super.key, required this.title, this.boxColor=Colors.orangeAccent,this.textColor=Colors.orange
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: boxColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        title,
        style: TextStyle(
          color: textColor,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }
}