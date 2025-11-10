// common/widgets/commonWidgets/eventWidgets/events_header.dart
import 'package:b_t_b/utils/constants/colorConstants.dart';
import 'package:flutter/material.dart';

import 'eventStatItemWidget.dart';

class EventsHeader extends StatelessWidget {
  final int totalEvents;
  final int upcomingEvents;

  const EventsHeader({
    super.key,
    required this.totalEvents,
    required this.upcomingEvents,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            kColorConstants.klElevatedGrdClr1.withOpacity(0.8),
            kColorConstants.klElevatedGrdClr2.withOpacity(0.8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          EventStatItem(
            icon: Icons.event,
            value: totalEvents.toString(),
            label: 'Total Events',
            color: Colors.white,
          ),
          EventStatItem(
            icon: Icons.upcoming,
            value: upcomingEvents.toString(),
            label: 'Upcoming',
            color: Colors.white,
          ),
        ],
      ),
    );
  }
}