
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../features/news/models/venueModel.dart';

class VenueCard extends StatelessWidget {
  final VenueModel venue;
  final VoidCallback onTap;

  const VenueCard({
    super.key,
    required this.venue,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
                VenueImageBadge(venue: venue),
                const SizedBox(width: 16),
                Expanded(
                  child: VenueDetailsContent(venue: venue),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class VenueImageBadge extends StatelessWidget {
  final VenueModel venue;

  const VenueImageBadge({super.key, required this.venue});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 60,
      height: 60,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.grey[300]!,
        ),
      ),
      child: venue.imagePath != null
          ? ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: CachedNetworkImage(
          imageUrl: venue.imagePath!,
          fit: BoxFit.cover,
          placeholder: (context, url) => Container(
            color: Colors.grey[300],
            child: const Icon(Icons.stadium, color: Colors.grey, size: 20),
          ),
          errorWidget: (context, url, error) => Container(
            color: Colors.grey[300],
            child: const Icon(Icons.stadium, color: Colors.grey, size: 20),
          ),
        ),
      )
          : Container(
        color: Colors.grey[300],
        child: const Icon(Icons.stadium, color: Colors.grey, size: 20),
      ),
    );
  }
}

class VenueDetailsContent extends StatelessWidget {
  final VenueModel venue;

  const VenueDetailsContent({super.key, required this.venue});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Title and Status
        Row(
          children: [
            Expanded(
              child: Text(
                venue.name,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            VenueStatusChip(venue: venue),
          ],
        ),
        const SizedBox(height: 8),

        // Venue Type Chip
        VenueTypeChip(venue: venue),
        const SizedBox(height: 8),

        // Location and City
        Row(
          children: [
            Icon(Icons.location_on, size: 14, color: Colors.grey[600]),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                venue.cityName,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),

        // Address
        Row(
          children: [
            Icon(Icons.pin_drop, size: 14, color: Colors.grey[600]),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                venue.address,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        // Venue Info Chips
        VenueInfoChips(venue: venue),
      ],
    );
  }
}

class VenueStatusChip extends StatelessWidget {
  final VenueModel venue;

  const VenueStatusChip({super.key, required this.venue});

  @override
  Widget build(BuildContext context) {
    bool isAvailable = true; // Add your status logic here

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isAvailable ? Colors.green[50]! : Colors.grey[200]!,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isAvailable ? Colors.green[100]! : Colors.grey[300]!,
        ),
      ),
      child: Text(
        isAvailable ? 'Available' : 'Closed',
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: isAvailable ? Colors.green[700]! : Colors.grey[600]!,
        ),
      ),
    );
  }
}

class VenueTypeChip extends StatelessWidget {
  final VenueModel venue;

  const VenueTypeChip({super.key, required this.venue});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.blue[50]!,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Colors.blue[100]!,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            venue.nationalTeam ? Icons.flag : Icons.sports_soccer,
            size: 12,
            color: Colors.blue[700],
          ),
          const SizedBox(width: 4),
          Text(
            venue.nationalTeam ? 'National' : 'Club',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: Colors.blue[700],
            ),
          ),
        ],
      ),
    );
  }
}

class VenueInfoChips extends StatelessWidget {
  final VenueModel venue;

  const VenueInfoChips({super.key, required this.venue});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Capacity Chip
        VenueInfoChip(
          icon: Icons.people,
          text: '${(venue.capacity / 1000).toStringAsFixed(1)}K',
          color: Colors.blue,
        ),
        const SizedBox(width: 8),

        // Surface Chip
        VenueInfoChip(
          icon: Icons.grass,
          text: venue.surface,
          color: Colors.green,
        ),
      ],
    );
  }
}

class VenueInfoChip extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;

  const VenueInfoChip({
    super.key,
    required this.icon,
    required this.text,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              fontSize: 10,
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}