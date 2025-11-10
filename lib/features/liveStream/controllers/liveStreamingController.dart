// features/live_streaming/controllers/live_stream_controller.dart
/*import 'package:get/get.dart';
import 'package:zego_uikit_prebuilt_live_streaming/zego_uikit_prebuilt_live_streaming.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../personalization/controllers/userController.dart';
import '../models/liveStreamModel.dart';
import '../screens/liveStreamScreen.dart';

class LiveStreamController extends GetxController {
  static LiveStreamController get instance => Get.find();

  final UserController _userController = Get.put(UserController());
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Reactive variables
  final Rx<LiveStreamModel?> currentStream = Rx<LiveStreamModel?>(null);
  final RxList<LiveStreamModel> liveStreams = <LiveStreamModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxInt totalLiveCount = 0.obs;

  // ZegoCloud credentials (Replace with your actual credentials)
  ///TODO: fetch from zego cloud account app
  final int appId = 307662545; // Get from ZegoCloud dashboard
  final String appSign = '8c46429cd25dea4458993cbc9d8719bbaaf4e9fb5e464fb3580e3ebc103dfd48'; // Get from ZegoCloud dashboard

  @override
  void onReady() {
    fetchLiveStreams();
    super.onReady();
  }

  // Start a new live stream
  Future<void> startLiveStream(String title) async {
    try {
      isLoading.value = true;

      final user = _userController.user.value;
      final streamId = '${user.uid}_${DateTime.now().millisecondsSinceEpoch}';

      final newStream = LiveStreamModel(
        streamId: streamId,
        hostId: user.uid,
        hostName: '${user.firstName} ${user.lastName}',
        hostProfilePic: user.profilePic,
        title: title,
        startTime: DateTime.now(),
        isLive: true,
        viewerCount: 0,
      );

      // Save to Firestore
      await _firestore
          .collection('LiveStreams')
          .doc(streamId)
          .set(newStream.toMap());

      currentStream.value = newStream;

      // Navigate to live streaming screen as host
      Get.to(
            () => LiveStreamingScreen(
          streamId: streamId,
          isHost: true,
          streamTitle: title,
        ),
      );

    } catch (e) {
      Get.snackbar('Error', 'Failed to start live stream: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // Join existing live stream
  void joinLiveStream(LiveStreamModel stream) {
    currentStream.value = stream;

    Get.to(
          () => LiveStreamingScreen(
        streamId: stream.streamId,
        isHost: false,
        streamTitle: stream.title,
      ),
    );
  }

  // Fetch all live streams
  Future<void> fetchLiveStreams() async {
    try {
      final snapshot = await _firestore
          .collection('LiveStreams')
          .where('isLive', isEqualTo: true)
          .get();

      liveStreams.value = snapshot.docs
          .map((doc) => LiveStreamModel.fromMap(doc.data()))
          .toList();

      totalLiveCount.value = liveStreams.length;

    } catch (e) {
      print('Error fetching live streams: $e');
    }
  }

  // Stream for real-time updates
  Stream<List<LiveStreamModel>> getLiveStreamsStream() {
    return _firestore
        .collection('LiveStreams')
        .where('isLive', isEqualTo: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => LiveStreamModel.fromMap(doc.data()))
        .toList());
  }

  // Update viewer count
  Future<void> updateViewerCount(String streamId, int count) async {
    await _firestore
        .collection('LiveStreams')
        .doc(streamId)
        .update({'viewerCount': count});
  }

  // End live stream
  Future<void> endLiveStream(String streamId) async {
    try {
      await _firestore
          .collection('LiveStreams')
          .doc(streamId)
          .update({
        'isLive': false,
        'endTime': DateTime.now().toIso8601String(),
      });

      currentStream.value = null;
      Get.back();

    } catch (e) {
      Get.snackbar('Error', 'Failed to end live stream: $e');
    }
  }

  // Get user-specific data
  String get currentUserId => _userController.user.value.uid;
  String get currentUserName =>
      '${_userController.user.value.firstName} ${_userController.user.value.lastName}';
  String? get currentUserProfilePic => _userController.user.value.profilePic;
}*/