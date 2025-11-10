// common/widgets/commonWidgets/eventWidgets/event_date_badge.dart
import 'package:b_t_b/utils/constants/colorConstants.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class EventDateBadge extends StatelessWidget {
  final DateTime date;
  final bool isUpcoming;

  const EventDateBadge({
    super.key,
    required this.date,
    required this.isUpcoming,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 60,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: isUpcoming
            ? kColorConstants.klElevatedGrdClr1.withOpacity(0.1)
            : Colors.grey[200],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isUpcoming
              ? kColorConstants.klElevatedGrdClr1.withOpacity(0.3)
              : Colors.grey[300]!,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            DateFormat('MMM').format(date).toUpperCase(),
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: isUpcoming
                  ? kColorConstants.klElevatedGrdClr1
                  : Colors.grey[600],
            ),
          ),
          Text(
            DateFormat('dd').format(date),
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: isUpcoming
                  ? kColorConstants.klElevatedGrdClr1
                  : Colors.grey[800],
            ),
          ),
          Text(
            DateFormat('EEE').format(date),
            style: TextStyle(
              fontSize: 9,
              color: isUpcoming
                  ? kColorConstants.klElevatedGrdClr1
                  : Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }
}