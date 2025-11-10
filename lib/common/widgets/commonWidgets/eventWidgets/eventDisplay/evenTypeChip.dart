// common/widgets/commonWidgets/eventWidgets/event_type_chip.dart
import 'package:b_t_b/utils/constants/colorConstants.dart';
import 'package:flutter/material.dart';

import 'eventStatus.dart';

class EventTypeChip extends StatelessWidget {
  final String eventType;
  final bool isUpcoming;
  final bool isActive;

  const EventTypeChip({
    super.key,
    required this.eventType,
    required this.isUpcoming,
    this.isActive = true,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      // mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Event Type Chip
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 4,
          ),
          decoration: BoxDecoration(
            color: _getEventTypeColor(eventType),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            eventType,
            style: Theme.of(context).textTheme.bodySmall!.copyWith(color: Colors.white,fontWeight:FontWeight.bold,fontSize: 11),
          ),
        ),
        const SizedBox(width: 6),
        // Event Status Chip
        EventStatus(
          isUpcoming: isUpcoming,
          isActive: isActive,
        ),
      ],
    );
  }

  Color _getEventTypeColor(String eventType) {
    switch (eventType.toLowerCase()) {
      case 'conference':
        return Colors.blue;
      case 'workshop':
        return Colors.green;
      case 'meeting':
        return Colors.orange;
      case 'social':
        return Colors.purple;
      case 'sports':
        return Colors.red;
      default:
        return kColorConstants.klElevatedGrdClr1;
    }
  }
}