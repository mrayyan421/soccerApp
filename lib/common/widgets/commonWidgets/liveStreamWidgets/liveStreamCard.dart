// features/live_streaming/widgets/live_stream_card.dart
/*import 'package:b_t_b/features/liveStream/controllers/liveStreamingController.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../features/liveStream/models/liveStreamModel.dart';

class LiveStreamCard extends StatelessWidget {
  final LiveStreamModel stream;
  final bool isCompact;

  const LiveStreamCard({
    Key? key,
    required this.stream,
    this.isCompact = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(LiveStreamController());

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundImage: stream.hostProfilePic != null
              ? NetworkImage(stream.hostProfilePic!)
              : const AssetImage('assets/default_avatar.png') as ImageProvider,
        ),
        title: Text(
          stream.title,
          style: Theme.of(context).textTheme.bodyMedium!.copyWith(
            fontWeight: FontWeight.bold,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          '${stream.hostName} • ${stream.viewerCount} viewers',
          style: Theme.of(context).textTheme.displaySmall,
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'LIVE',
                style: Theme.of(context).textTheme.displaySmall!.copyWith(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              icon: const Icon(Icons.play_arrow_rounded),
              onPressed: () => controller.joinLiveStream(stream),
            ),
          ],
        ),
        onTap: () => controller.joinLiveStream(stream),
      ),
    );
  }
}*/