// common/widgets/commonWidgets/eventWidgets/event_card.dart
import 'package:b_t_b/features/authentication/models/registrationModels/eventModel.dart';
import 'package:b_t_b/utils/constants/colorConstants.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'eventDateBadgeWidget.dart';
import 'eventDetailsWidget.dart';

// Alternative: Add chip directly in EventCard without modifying EventDetails
class EventCard extends StatelessWidget {
  final Event event;
  final VoidCallback onTap;
  final bool isUpcoming;
  final Widget? eventTypeChip;

  const EventCard({
    super.key,
    required this.event,
    required this.onTap,
    required this.isUpcoming,
    this.eventTypeChip,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                EventDateBadge(
                  date: event.dateTime,
                  isUpcoming: isUpcoming,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Add chip above EventDetails
                      if (eventTypeChip != null) ...[
                        eventTypeChip!,
                        const SizedBox(height: 8),
                      ],
                      EventDetails(
                        event: event,
                        isUpcoming: isUpcoming,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}