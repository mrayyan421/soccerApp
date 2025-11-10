// features/live_streaming/views/live_streaming_screen.dart
/*import 'package:b_t_b/features/liveStream/controllers/liveStreamingController.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zego_uikit_prebuilt_live_streaming/zego_uikit_prebuilt_live_streaming.dart';

class LiveStreamingScreen extends StatelessWidget {
  final String streamId;
  final bool isHost;
  final String streamTitle;

  const LiveStreamingScreen({
    Key? key,
    required this.streamId,
    required this.isHost,
    required this.streamTitle,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(LiveStreamController());

    return Scaffold(
      body: ZegoUIKitPrebuiltLiveStreaming(
        appID: controller.appId,
        appSign: controller.appSign,
        userID: controller.currentUserId,
        userName: controller.currentUserName,
        liveID: streamId,
        config: isHost
            ? ZegoUIKitPrebuiltLiveStreamingConfig.host()
            : ZegoUIKitPrebuiltLiveStreamingConfig.audience(),
      ),
    );
  }
}*/