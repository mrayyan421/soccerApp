// features/personalization/models/comment_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class CommentModel {
  final String id;
  final String postId;
  final String userId;
  final String userName;
  final String userRole;
  final String? userProfilePic;
  final String message;
  final Timestamp timestamp;
  final int likes;

  CommentModel({
    required this.id,
    required this.postId,
    required this.userId,
    required this.userName,
    required this.userRole,
    this.userProfilePic,
    required this.message,
    required this.timestamp,
    this.likes = 0,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'postId': postId,
      'userId': userId,
      'userName': userName,
      'userRole':userRole,
      'userProfilePic': userProfilePic,
      'message': message,
      'timestamp': timestamp,
      'likes': likes,
    };
  }

  factory CommentModel.fromJson(Map<String, dynamic> json) {
    return CommentModel(
      id: json['id'] ?? '',
      postId: json['postId'] ?? '',
      userId: json['userId'] ?? '',
      userName: json['userName'] ?? '',
      userRole:json['userRole']??'',
      userProfilePic: json['userProfilePic'],
      message: json['message'] ?? '',
      timestamp: json['timestamp'] as Timestamp,
      likes: json['likes'] ?? 0,
    );
  }

  factory CommentModel.fromSnapshot(DocumentSnapshot doc) {
    return CommentModel.fromJson({...doc.data() as Map<String, dynamic>, 'id': doc.id});
  }
}