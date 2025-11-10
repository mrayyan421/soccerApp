// common/widgets/commonWidgets/eventWidgets/event_details.dart
import 'package:b_t_b/features/authentication/models/registrationModels/eventModel.dart';
import 'package:b_t_b/utils/constants/colorConstants.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'eventStatus.dart';
import 'eventAttachmentPreview.dart';
import 'eventInfoRow.dart';

class EventDetails extends StatelessWidget {
  final Event event;
  final bool isUpcoming;

  const EventDetails({
    super.key,
    required this.event,
    required this.isUpcoming,
  });

  @override
  Widget build(BuildContext context) {
    final dateFormatted = DateFormat('MMM dd, yyyy').format(event.dateTime);
    final timeFormatted = DateFormat('hh:mm a').format(event.dateTime);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Title and Status
        Row(
          children: [
            Expanded(
              child: Text(
                event.title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        // Time and Location
        EventInfoRow(
          icon: Icons.access_time,
          text: '$dateFormatted • $timeFormatted',
        ),
        const SizedBox(height: 4),
        EventInfoRow(
          icon: Icons.location_on,
          text: event.location,
        ),
        const SizedBox(height: 8),

        // Description Preview
        if (event.description.isNotEmpty)
          Text(
            event.description,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),

        const SizedBox(height: 8),

        // Attachments Preview
        if (event.attachments.isNotEmpty)
          EventAttachmentsPreview(attachments: event.attachments),
      ],
    );
  }
}