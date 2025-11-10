// common/widgets/venueWidgets/venue_empty_search.dart
import 'package:flutter/material.dart';

class VenueEmptySearch extends StatelessWidget {
  const VenueEmptySearch({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'No venues found',
            style: TextStyle(fontSize: 18, color: Colors.grey[600]),
          ),
          const SizedBox(height: 8),
          Text(
            'Try different search terms',
            style: TextStyle(color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }
}