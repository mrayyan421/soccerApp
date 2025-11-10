// features/players/models/player_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class PlayerModel {
  final String id;
  final String name;
  final String country;
  final String position;
  final String description;
  final String category;
  final String? imageUrl;
  final int? rating;
  final DateTime? createdAt;

  PlayerModel({
    required this.id,
    required this.name,
    required this.country,
    required this.position,
    required this.description,
    required this.category,
    this.imageUrl,
    this.rating,
    this.createdAt,
  });

  factory PlayerModel.fromJson(Map<String, dynamic> json) {
    return PlayerModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      country: json['country'] ?? '',
      position: json['position'] ?? '',
      description: json['description'] ?? '',
      category: json['category'] ?? '',
      imageUrl: json['imageUrl'],
      rating: json['rating'],
      createdAt: json['createdAt'] != null
          ? (json['createdAt'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'country': country,
      'position': position,
      'description': description,
      'category': category,
      'imageUrl': imageUrl,
      'rating': rating,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : null,
    };
  }
}