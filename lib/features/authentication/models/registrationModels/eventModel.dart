// features/authentication/models/registrationModels/eventModel.dart
class Event {
  final String id;
  final String title;
  final String description;
  final DateTime dateTime;
  final String location;
  final List<String> attachments;
  final String eventType;
  final String userId;
  final String userEmail;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isActive;

  Event({
    required this.id,
    required this.title,
    required this.description,
    required this.dateTime,
    required this.location,
    required this.attachments,
    required this.eventType,
    required this.userId,
    required this.userEmail,
    required this.createdAt,
    required this.updatedAt,
    this.isActive = true,
  });

  // Convert to Map for Firebase - Store dates as ISO strings (KEEP THIS)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'dateTime': dateTime.toIso8601String(), // Store as ISO string
      'location': location,
      'attachments': attachments,
      'eventType': eventType,
      'userId': userId,
      'userEmail': userEmail,
      'createdAt': createdAt.toIso8601String(), // Store as ISO string
      'updatedAt': updatedAt.toIso8601String(), // Store as ISO string
      'isActive': isActive,
    };
  }

  // Create from Map from Firebase - Handle both ISO strings and integers (KEEP THIS)
  factory Event.fromMap(Map<String, dynamic> map) {
    return Event(
      id: map['id']?.toString() ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      dateTime: _parseDateTime(map['dateTime']),
      location: map['location'] ?? '',
      attachments: List<String>.from(map['attachments'] ?? []),
      eventType: map['eventType'] ?? '',
      userId: map['userId'] ?? '',
      userEmail: map['userEmail'] ?? '',
      createdAt: _parseDateTime(map['createdAt']),
      updatedAt: _parseDateTime(map['updatedAt']),
      isActive: map['isActive'] ?? true,
    );
  }

  // Helper method to parse both ISO strings and milliseconds (KEEP THIS)
  static DateTime _parseDateTime(dynamic dateTime) {
    if (dateTime is String) {
      // Try to parse as ISO string
      try {
        return DateTime.parse(dateTime);
      } catch (e) {
        print('⚠️ Failed to parse ISO string: $dateTime');
        return DateTime.now();
      }
    } else if (dateTime is int) {
      // Handle milliseconds since epoch
      return DateTime.fromMillisecondsSinceEpoch(dateTime);
    } else {
      // Fallback for any other type
      print('⚠️ Unknown dateTime format: $dateTime (${dateTime.runtimeType})');
      return DateTime.now();
    }
  }

  // Create empty event (KEEP THIS)
  factory Event.empty() {
    return Event(
      id: '',
      title: '',
      description: '',
      dateTime: DateTime.now(),
      location: '',
      attachments: [],
      eventType: '',
      userId: '',
      userEmail: '',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }
}