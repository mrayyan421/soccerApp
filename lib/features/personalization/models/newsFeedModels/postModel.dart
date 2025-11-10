// features/personalization/models/post_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class PostModel {
  final String id;
  final String userId;
  final String userName;
  final String? userProfilePic;
  final String? userRole;
  final String audience; // 'Nearby', 'Followers', 'Global'
  final String? selectedArea;
  final String message;
  final List<String> attachments;
  final GeoPoint? location;
  final String? country;
  final Timestamp timestamp;
  final int likes;
  final int commentsCount;
  final bool isDraft;

  PostModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userRole,
    this.userProfilePic,
    required this.audience,
    this.selectedArea,
    required this.message,
    this.attachments = const [],
    this.location,
    this.country,
    required this.timestamp,
    this.likes = 0,
    this.commentsCount = 0,
    this.isDraft = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'userName': userName,
      'userProfilePic': userProfilePic,
      'userRole':userRole,
      'audience': audience,
      'selectedArea': selectedArea,
      'message': message,
      'attachments': attachments,
      'location': location,
      'country': country,
      'timestamp': timestamp,
      'likes': likes,
      'commentsCount': commentsCount,
      'isDraft': isDraft,
    };
  }

  factory PostModel.fromJson(Map<String, dynamic> json) {
    return PostModel(
      id: json['id'] ?? '',
      userId: json['userId'] ?? '',
      userName: json['userName'] ?? '',
      userProfilePic: json['userProfilePic'],
      userRole: json['userRole']??'',
      audience: json['audience'] ?? 'Global',
      selectedArea: json['selectedArea'],
      message: json['message'] ?? '',
      attachments: List<String>.from(json['attachments'] ?? []),
      location: json['location'],
      country: json['country'],
      timestamp: json['timestamp'] as Timestamp,
      likes: json['likes'] ?? 0,
      commentsCount: json['commentsCount'] ?? 0,
      isDraft: json['isDraft'] ?? false,
    );
  }

  factory PostModel.fromSnapshot(DocumentSnapshot doc) {
    return PostModel.fromJson({...doc.data() as Map<String, dynamic>, 'id': doc.id});
  }
}