// features/live_streaming/models/live_stream_model.dart
class LiveStreamModel {
  final String streamId;
  final String hostId;
  final String hostName;
  final String? hostProfilePic;
  final String title;
  final DateTime startTime;
  final int viewerCount;
  final bool isLive;
  final List<String> coHostIds;
  final List<String> likerIds;
  final List<String> commenterIds;

  LiveStreamModel({
    required this.streamId,
    required this.hostId,
    required this.hostName,
    this.hostProfilePic,
    required this.title,
    required this.startTime,
    this.viewerCount = 0,
    this.isLive = false,
    this.coHostIds = const [],
    this.likerIds = const [],
    this.commenterIds = const [],
  });

  factory LiveStreamModel.fromMap(Map<String, dynamic> map) {
    return LiveStreamModel(
      streamId: map['streamId'] ?? '',
      hostId: map['hostId'] ?? '',
      hostName: map['hostName'] ?? '',
      hostProfilePic: map['hostProfilePic'],
      title: map['title'] ?? '',
      startTime: map['startTime'] != null
          ? DateTime.parse(map['startTime'])
          : DateTime.now(),
      viewerCount: map['viewerCount'] ?? 0,
      isLive: map['isLive'] ?? false,
      coHostIds: List<String>.from(map['coHostIds'] ?? []),
      likerIds: List<String>.from(map['likerIds'] ?? []),
      commenterIds: List<String>.from(map['commenterIds'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'streamId': streamId,
      'hostId': hostId,
      'hostName': hostName,
      'hostProfilePic': hostProfilePic,
      'title': title,
      'startTime': startTime.toIso8601String(),
      'viewerCount': viewerCount,
      'isLive': isLive,
      'coHostIds': coHostIds,
      'likerIds': likerIds,
      'commenterIds': commenterIds,
    };
  }

  LiveStreamModel copyWith({
    String? streamId,
    String? hostId,
    String? hostName,
    String? hostProfilePic,
    String? title,
    DateTime? startTime,
    int? viewerCount,
    bool? isLive,
    List<String>? coHostIds,
    List<String>? likerIds,
    List<String>? commenterIds,
  }) {
    return LiveStreamModel(
      streamId: streamId ?? this.streamId,
      hostId: hostId ?? this.hostId,
      hostName: hostName ?? this.hostName,
      hostProfilePic: hostProfilePic ?? this.hostProfilePic,
      title: title ?? this.title,
      startTime: startTime ?? this.startTime,
      viewerCount: viewerCount ?? this.viewerCount,
      isLive: isLive ?? this.isLive,
      coHostIds: coHostIds ?? this.coHostIds,
      likerIds: likerIds ?? this.likerIds,
      commenterIds: commenterIds ?? this.commenterIds,
    );
  }
}