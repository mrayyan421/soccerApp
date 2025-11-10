// common/widgets/venueWidgets/venue_error_widget.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../features/news/controllers/venueController.dart';

class VenueErrorWidget extends StatelessWidget {
  final VenueController venueController;

  const VenueErrorWidget({super.key, required this.venueController});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'Failed to load venues',
            style: TextStyle(fontSize: 18, color: Colors.grey[600]),
          ),
          const SizedBox(height: 8),
          Text(
            venueController.errorMessage.value,
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey[500]),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: venueController.refreshVenues,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}