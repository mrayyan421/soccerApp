// common/widgets/commonWidgets/eventWidgets/events_empty_state.dart
import 'package:b_t_b/utils/constants/colorConstants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class EventsEmptyState extends StatelessWidget {
  final VoidCallback onCreateEvent;

  const EventsEmptyState({
    super.key,
    required this.onCreateEvent,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.event_note,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 20),
          Text(
            'No Events Yet',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Create your first event to get started',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: onCreateEvent,
            style: ElevatedButton.styleFrom(
              backgroundColor: kColorConstants.klElevatedGrdClr1,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            child: const Text(
              'Create Event',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}