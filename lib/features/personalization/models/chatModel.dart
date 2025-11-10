import 'package:cloud_firestore/cloud_firestore.dart';

enum MessageType { direct, newsFeed, area }

class ChatMessage {
  final String id;
  final String senderId;
  final String? receiverId;
  final MessageType messageType;
  final String content;
  final List<String> attachments; // urls
  final Timestamp timestamp;
  final Map<String, dynamic>? meta;
  // Add these new fields for local image handling
  final List<String>? localImagePaths; // Local file paths before upload
  final List<String>? attachmentTypes; // Add this for file type information
  final List<String>? attachmentNames; // Add this for file names
  final bool hasImages; // Helper getter

  ChatMessage({
    required this.id,
    required this.senderId,
    this.receiverId,
    required this.messageType,
    required this.content,
    this.attachments = const [],
    required this.timestamp,
    this.meta,
    this.localImagePaths,
    this.attachmentTypes, // Add to constructor
    this.attachmentNames, // Add to constructor
  }) : hasImages = attachments.isNotEmpty || (localImagePaths?.isNotEmpty ?? false);

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'senderId': senderId,
      'receiverId': receiverId,
      'messageType': messageType.name,
      'content': content,
      'attachments': attachments,
      'timestamp': timestamp,
      'meta': meta ?? {},
      'localImagePaths': localImagePaths,
      'attachmentTypes': attachmentTypes, // Include in serialization
      'attachmentNames': attachmentNames, // Include in serialization
    };
  }

  factory ChatMessage.fromFirestore(Map<String, dynamic> map) {
    return ChatMessage(
      id: map['id'] ?? '',
      senderId: map['senderId'] ?? '',
      receiverId: map['receiverId'],
      messageType: _parseMessageType(map['messageType'] ?? map['type'] ?? 'direct'),
      // Handle both 'text' and 'content' fields from Firestore
      content: map['text'] ?? map['content'] ?? '',
      attachments: List<String>.from(map['attachments'] ?? []),
      timestamp: _parseTimestamp(map['timestamp']),
      meta: map['meta'] as Map<String, dynamic>?,
      localImagePaths: map['localImagePaths'] != null ? List<String>.from(map['localImagePaths']) : null,
      attachmentTypes: map['attachmentTypes'] != null ? List<String>.from(map['attachmentTypes']) : null,
      attachmentNames: map['attachmentNames'] != null ? List<String>.from(map['attachmentNames']) : null,
    );
  }

  static Timestamp _parseTimestamp(dynamic timestamp) {
    if (timestamp is Timestamp) {
      return timestamp;
    } else if (timestamp is String) {
      return Timestamp.fromDate(DateTime.parse(timestamp));
    } else {
      return Timestamp.now();
    }
  }

  static MessageType _parseMessageType(String s) {
    switch (s) {
      case 'newsFeed':
        return MessageType.newsFeed;
      case 'area':
        return MessageType.area;
      default:
        return MessageType.direct;
    }
  }
}

/*enum MessageType { direct, newsFeed, area }

class ChatMessage {
  final String id;
  final String senderId;
  final String? receiverId;
  final MessageType messageType;
  final String content;
  final List<String> attachments; // urls
  final Timestamp timestamp;
  final Map<String, dynamic>? meta;
  // Add these new fields for local image handling
  final List<String>? localImagePaths; // Local file paths before upload
  final bool hasImages; // Helper getter

  ChatMessage({
    required this.id,
    required this.senderId,
    this.receiverId,
    required this.messageType,
    required this.content,
    this.attachments = const [],
    required this.timestamp,
    this.meta,
    this.localImagePaths, // Add this new parameter
  }) : hasImages = attachments.isNotEmpty || (localImagePaths?.isNotEmpty ?? false);

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'senderId': senderId,
      'receiverId': receiverId,
      'messageType': messageType.name,
      'content': content,
      'attachments': attachments,
      'timestamp': timestamp,
      'meta': meta ?? {},
      'localImagePaths': localImagePaths, // Include in serialization
    };
  }

  factory ChatMessage.fromFirestore(Map<String, dynamic> map) {
    return ChatMessage(
      id: map['id'] ?? '',
      senderId: map['senderId'] ?? '',
      receiverId: map['receiverId'],
      messageType: _parseMessageType(map['messageType'] ?? 'direct'),
      content: map['content'] ?? '',
      attachments: List<String>.from(map['attachments'] ?? []),
      timestamp: map['timestamp'] is Timestamp ? map['timestamp'] : Timestamp.fromDate(DateTime.parse(map['timestamp'] ?? DateTime.now().toIso8601String())),
      meta: map['meta'] as Map<String, dynamic>?,
      localImagePaths: map['localImagePaths'] != null ? List<String>.from(map['localImagePaths']) : null,
    );
  }

  static MessageType _parseMessageType(String s) {
    switch (s) {
      case 'newsFeed':
        return MessageType.newsFeed;
      case 'area':
        return MessageType.area;
      default:
        return MessageType.direct;
    }
  }
  factory ChatMessage.empty(){
    return ChatMessage(id: '', senderId: '', messageType: MessageType.direct, content: '', timestamp: Timestamp.now());
  }
}*/