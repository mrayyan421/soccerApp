import 'package:b_t_b/utils/device/deviceComponents.dart';
import 'package:b_t_b/features/news/models/venueModel.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../utils/constants/size.dart';

class VenueDetailsSheet extends StatelessWidget {
  final VenueModel venue;
  final BuildContext context;

  const VenueDetailsSheet({
    super.key,
    required this.venue,
    required this.context,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Column(
        children: [
          // Drag handle
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Container(
              width: 60,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Venue Image
                  if (venue.imagePath != null) ...[
                    Container(
                      width: double.infinity,
                      height: 200,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: Colors.grey[200],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: CachedNetworkImage(
                          imageUrl: venue.imagePath!,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],

                  // Venue Name
                  Center(
                    child: Text(
                      venue.name,
                      style: Theme.of(context).textTheme.bodyLarge
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Venue Details Grid - Fixed height and spacing
                  SizedBox(
                    height: 120, // Fixed height to prevent overflow
                    child: GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 8, // Reduced spacing
                      mainAxisSpacing: 8,  // Reduced spacing
                      childAspectRatio: 3.2, // Adjusted aspect ratio
                      children: [
                        _buildDetailItem(Icons.location_city, 'City', venue.cityName),
                        _buildDetailItem(Icons.people, 'Capacity', '${venue.capacity}'),
                        _buildDetailItem(Icons.grass, 'Surface', venue.surface),
                        _buildDetailItem(Icons.pin_drop, 'Type',
                            venue.nationalTeam ? 'National' : 'Club'),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Address
                  _buildSectionTitle('Address'),
                  const SizedBox(height: 8),
                  Text(
                    venue.address,
                    style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                  ),

                  const SizedBox(height: 20),

                  // Coordinates
                  _buildSectionTitle('Coordinates'),
                  const SizedBox(height: 8),
                  Text(
                    'Latitude: ${venue.latitude}\nLongitude: ${venue.longitude}',
                    style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                  ),

                  // Add some bottom padding to ensure content doesn't get cut off
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailItem(IconData icon, String title, String value) {
    return Container(
      padding:  const EdgeInsets.all(kSizes.smallPadding), // Reduced padding
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.blue[700]), // Slightly smaller icon
          const SizedBox(width: 6), // Reduced spacing
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 11, // Smaller font
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 12, // Smaller font
                    fontWeight: FontWeight.bold,
                    color: Colors.blue[700],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: Colors.blue,
      ),
    );
  }
}