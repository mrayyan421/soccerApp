// common/widgets/commonWidgets/eventWidgets/event_status.dart
import 'package:flutter/material.dart';

class EventStatus extends StatelessWidget {
  final bool isUpcoming;
  final bool isActive;

  const EventStatus({
    super.key,
    required this.isUpcoming,
    this.isActive = true,
  });

  @override
  Widget build(BuildContext context) {
    String statusText;
    Color backgroundColor;
    Color textColor;

    if (!isActive) {
      statusText = 'Cancelled';
      backgroundColor = Colors.grey[200]!;
      textColor = Colors.grey[600]!;
    } else if (isUpcoming) {
      statusText = 'Upcoming';
      backgroundColor = Colors.green[50]!;
      textColor = Colors.green[700]!;
    } else {
      statusText = 'Active';
      backgroundColor = Colors.blue[50]!;
      textColor = Colors.blue[700]!;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: textColor.withOpacity(0.3),
        ),
      ),
      child: Text(
        statusText,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          fontStyle: FontStyle.italic,
          color: textColor,
        ),
      ),
    );
  }
}