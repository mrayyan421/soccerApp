import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String firstName;
  final String lastName;
  final String email;
  final String role;
  final String gender;
  final DateTime? dob;
  final List<String> interests;
  final DateTime createdAt;
  final String? phoneNumber;
  String? profilePic;
  String? goalPic;
  final List<String> favoriteProductIds;
  final List<String> orderIds;
  final List<String> ordersPlaced;
  final String? shopName;
  final String? goals;
  final dynamic height;
  final dynamic weight;
  final List<String> postIds;       // Posts created by this user
  final List<String> commentIds;    // Comments made by this user

  UserModel({
    required this.uid,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.role,
    required this.gender,
    this.interests = const [],
    this.dob,
    this.phoneNumber,
    this.profilePic,
    this.goalPic,
    required this.createdAt,
    this.favoriteProductIds = const [],
    this.orderIds = const [],
    this.ordersPlaced = const [],
    this.shopName = 'Globul',
    this.goals = '',
    this.height = '',
    this.weight = '',
    this.postIds = const [],
    this.commentIds = const [],

  });

  static const String roleHighSchoolPlayer = 'High Schooler';
  static const String roleMiddleSchoolPlayer = 'Middle Schooler';
  static const String semiProPlayer = 'Semi-Professional';
  static const String youthAcademyPlayer = 'Youth Academician';
  static const String roleFan = 'Soccer Fan';
  static const String roleCoach = 'Soccer Coach';
  static const String roleTrainer = 'Trainer';
  static const String roleOther = 'Other';

  /// Get roles
  static List<String> get allRoles => [
    roleHighSchoolPlayer,
    roleMiddleSchoolPlayer,
    semiProPlayer,
    youthAcademyPlayer,
    roleFan,
    roleCoach,
    roleTrainer,
    roleOther,
  ];

  // Convert UserModel to JSON for storage
  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'role': role,
      'gender': gender,
      'dob': dob?.toIso8601String(),
      'interests': interests,
      'goals': goals,
      'goalPic': goalPic,
      'phoneNumber': phoneNumber,
      'createdAt': createdAt.toIso8601String(),
      'profilePictureUrl': profilePic,
      'favoriteProductIds': favoriteProductIds,
      'orderIds': orderIds,
      'ordersPlaced': ordersPlaced,
      'shopName': shopName,
      'height': height,
      'weight': weight,
      'postIds': postIds,
      'commentIds': commentIds,
    };
  }

  factory UserModel.empty() {
    return UserModel(
      uid: '',
      firstName: '',
      lastName: '',
      email: '',
      role: '',
      gender: '',
      interests: [],
      goals: '',
      phoneNumber: '',
      dob: null,
      createdAt: DateTime.now(),
      profilePic: '',
      height: '',
      weight: '',
      goalPic: '',
      favoriteProductIds: [],
      orderIds: [],
      shopName: '',
      ordersPlaced: [],
    );
  }

  // Create UserModel from JSON with proper type handling
  factory UserModel.fromJson(Map<String, dynamic> json) {
    // Handle dob - it could be Timestamp or String
    DateTime? dob;
    if (json['dob'] != null) {
      if (json['dob'] is Timestamp) {
        dob = (json['dob'] as Timestamp).toDate();
      } else if (json['dob'] is String) {
        dob = DateTime.tryParse(json['dob']);
      }
    }

    // Handle createdAt - it could be Timestamp or String
    DateTime createdAt;
    if (json['createdAt'] != null) {
      if (json['createdAt'] is Timestamp) {
        createdAt = (json['createdAt'] as Timestamp).toDate();
      } else if (json['createdAt'] is String) {
        createdAt = DateTime.parse(json['createdAt']);
      } else {
        createdAt = DateTime.now();
      }
    } else {
      createdAt = DateTime.now();
    }

    // Handle interests - ensure it's always a List<String>
    List<String> interests = [];
    if (json['interests'] != null) {
      if (json['interests'] is List) {
        interests = List<String>.from(
            json['interests'].map((item) => item.toString()));
      }
    }

    // Handle height and weight - they could be String or Map
    dynamic height = json['height'] ?? '';
    dynamic weight = json['weight'] ?? '';

    return UserModel(
      uid: json['uid']?.toString() ?? '',
      firstName: json['firstName']?.toString() ?? '',
      lastName: json['lastName']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      role: json['role']?.toString() ?? '',
      gender: json['gender']?.toString() ?? '',
      dob: dob,
      interests: interests,
      goals: json['goals']?.toString() ?? '',
      goalPic: json['goalPic']?.toString(),
      phoneNumber: json['phoneNumber']?.toString(),
      profilePic: json['profilePictureUrl']?.toString() ?? json['profilePic']?.toString(),
      createdAt: createdAt,
      favoriteProductIds: List<String>.from(json['favoriteProductIds'] ?? []),
      orderIds: List<String>.from(json['orderIds'] ?? []),
      ordersPlaced: List<String>.from(json['ordersPlaced'] ?? []),
      shopName: json['shopName']?.toString() ?? 'Globul',
      height: height,
      weight: weight,
    );
  }

  /// Factory method to create a UserModel from a Firebase document snapshot.
  factory UserModel.fromSnapshot(DocumentSnapshot<Map<String, dynamic>> document) {
    if (document.data() != null) {
      return UserModel.fromJson(document.data()!);
    } else {
      return UserModel.empty();
    }
  }

  // Helper methods to extract height and weight values safely
  String get heightValue {
    if (height == null) return '';
    if (height is String) return height as String;
    if (height is Map<String, dynamic>) {
      return (height as Map<String, dynamic>)['height']?.toString() ?? '';
    }
    return height.toString();
  }

  String get weightValue {
    if (weight == null) return '';
    if (weight is String) return weight as String;
    if (weight is Map<String, dynamic>) {
      return (weight as Map<String, dynamic>)['weight']?.toString() ?? '';
    }
    return weight.toString();
  }

  // Method to update favorites
  UserModel updateFavorites(List<String> newFavorites) {
    return copyWith(favoriteProductIds: newFavorites);
  }

  UserModel updateOrderIds(List<String> newOrderIds) {
    return copyWith(orderIds: newOrderIds);
  }

  // Safe image URL getter
  String? get safeImageUrl {
    if (profilePic == null) return null;
    if (profilePic!.contains('firebasestorage')) {
      return profilePic!.replaceAll(' ', '%20').replaceAll('&token=', '?token=');
    }
    return profilePic;
  }

  /// Copy with method
  UserModel copyWith({
    String? uid,
    String? firstName,
    String? lastName,
    String? email,
    String? role,
    String? gender,
    DateTime? dob,
    String? goals,
    List<String>? interests,
    String? phoneNumber,
    String? profilePic,
    String? goalPic,
    dynamic height,
    dynamic weight,
    DateTime? createdAt,
    List<String>? favoriteProductIds,
    List<String>? orderIds,
    List<String>? ordersPlaced,
    String? shopName,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      role: role ?? this.role,
      gender: gender ?? this.gender,
      dob: dob ?? this.dob,
      goals: goals ?? this.goals,
      interests: interests ?? this.interests,
      height: height ?? this.height,
      weight: weight ?? this.weight,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      profilePic: profilePic ?? this.profilePic,
      goalPic: goalPic ?? this.goalPic,
      createdAt: createdAt ?? this.createdAt,
      favoriteProductIds: favoriteProductIds ?? this.favoriteProductIds,
      orderIds: orderIds ?? this.orderIds,
      ordersPlaced: ordersPlaced ?? this.ordersPlaced,
      shopName: shopName ?? this.shopName,
    );
  }
}

/*
import 'package:cloud_firestore/cloud_firestore.dart';

//TODO: this Model class defines the UserModel, its properties, & formats them in json format

class UserModel {
  final String uid;
  final String firstName;
  final String lastName;
  final String email;
  final String role;
  final String gender;
  final DateTime? dob;
  final List<String> interests;
  final DateTime createdAt;
  final String? phoneNumber;
   String? profilePic;
   String? goalPic;
  final List<String> favoriteProductIds;
  final List<String> orderIds;
  final List<String> ordersPlaced;
  final String? shopName;
  final String? goals;
  final String? height;
  final String? weight;

  UserModel({
    required this.uid,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.role,
    required this.gender,
    this.interests=const [],
    this.dob,
    this.phoneNumber,
    this.profilePic,
    this.goalPic,
    required this.createdAt,
    this.favoriteProductIds = const [],
    this.orderIds = const [],
    this.ordersPlaced = const [],
    this.shopName='Globul',
    this.goals='',
    this.height='',
    this.weight=''


  });

  static const String roleHighSchoolPlayer = 'High Schooler';
  static const String roleMiddleSchoolPlayer = 'Middle Schooler';
  // static const String roleNbaPlayer = 'NBA Player';
  // static const String roleWnbaPlayer = 'WNBA Player';
  static const String semiProPlayer = 'Semi-Professional';
  static const String youthAcademyPlayer = 'Youth Academician';
  static const String roleFan = 'Soccer Fan';
  static const String roleCoach = 'Soccer Coach';
  // static const String roleInternationalPro = 'International Player M';
  // static const String roleBasketballPlayerWoman = 'International Player F';
  // static const String roleElementaryPlayer = 'Elementary Schooler';
  static const String roleTrainer = 'Trainer';
  static const String roleOther = 'Other';



  ///get roles
  static List<String> get allRoles => [
    // roleNbaPlayer,
    // roleWnbaPlayer,
    // roleInternationalPro,
    // roleBasketballPlayerWoman,
    roleHighSchoolPlayer,
    roleMiddleSchoolPlayer,
    semiProPlayer,
    youthAcademyPlayer,
    // roleElementaryPlayer,
    roleFan,
    roleCoach,
    roleTrainer,
    roleOther,
  ];

  // Convert UserModel to JSON for storage
  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'firstName': firstName,
      'lastName':   lastName,
      'email': email,
      'role': role,
      'gender':gender,
      'dob': dob?.toIso8601String(),
      'interests':interests,
      'goals':goals,
      'goalPic':goalPic,
      'phoneNumber': phoneNumber,
      'createdAt': createdAt.toIso8601String(),
      'profilePictureUrl': profilePic,
      'favoriteProductIds': favoriteProductIds,
      'orderIds': orderIds,
      'ordersPlaced': ordersPlaced,
      'shopName':shopName,
      'height':height,
      'weight':weight
    };
  }


  factory UserModel.empty() {
    return UserModel(
      uid: '',firstName: '',lastName:'',email: '',role: '',gender:'',interests:[],goals:'',phoneNumber: '',dob:null,createdAt: DateTime.now(),profilePic: '',height:'',weight:'',goalPic:'',favoriteProductIds: [],orderIds: [],shopName: '',ordersPlaced: []
    );
  }
  // Create UserModel from JSON
  /// Factory method to create a UserModel from a Firebase document snapshot.
  factory UserModel.fromSnapshot(DocumentSnapshot<Map<String, dynamic>> document) {
    if (document.data() != null) {
      final data = document.data()!;
      return UserModel(
        uid: document.id,
        firstName: data['firstName'] ?? '',
        lastName: data['lastName'] ?? '',
        email: data['email'] ?? '',
        role: data['role'],
        gender: data['gender'],
        goals: data['goals'],
          goalPic:data['goalPic']??'',
          dob: data['dob'] != null ? DateTime.parse(data['dob']) : null,
          interests: List<String>.from(data['interests'] ?? []),
        height: data['height']??'',
        weight: data['weight']??'',
        phoneNumber: data['phoneNumber'] ?? 'Phone Number',
        createdAt: DateTime.parse(data['createdAt']),
        profilePic: data['profilePictureUrl'] ?? '',
          favoriteProductIds: List<String>.from(data['favoriteProductIds'] ?? []),
          orderIds: List<String>.from(data['orderIds'] ?? []),
          ordersPlaced: List<String>.from(data['orderPlaced'] ?? []),
        shopName: data['shopName'] ?? 'Globul'
      );
    } else {
      return UserModel.empty();
    }
  }
  // Method
  // k, to update favorites
  UserModel updateFavorites(List<String> newFavorites) {
    return UserModel(
      uid: uid,
      firstName: firstName,
      lastName: lastName,
      email: email,
      role: role,
      gender: gender,
      dob: dob,
      goals: goals,
      goalPic: goalPic,
      interests: interests,
      phoneNumber: phoneNumber,
      profilePic: profilePic,
      createdAt: createdAt,
      favoriteProductIds: newFavorites,
      orderIds: orderIds,
      ordersPlaced: ordersPlaced,
      shopName: shopName
    );
  }
  UserModel updateOrderIds(List<String> newOrderIds) {
    return UserModel(
      uid: uid,
      firstName: firstName,
      lastName: lastName,
      email: email,
      role: role,
      gender: gender,
      dob: dob,
      interests: interests,
      phoneNumber: phoneNumber,
      profilePic: profilePic,
      createdAt: createdAt,
      favoriteProductIds: favoriteProductIds,
      orderIds: newOrderIds,
      ordersPlaced: ordersPlaced,
      shopName: shopName
    );
  }
  // In your UserModel or ProductModel
  String? get safeImageUrl {
    if (profilePic!.contains('firebasestorage')) {
      return profilePic!.replaceAll(' ', '%20') // Encode spaces
          .replaceAll('&token=', '?token='); // Fix token param
    }
    return profilePic;
  }
  ///copy with mthd
  UserModel copyWith({
    String? uid,
    String? firstName,
    String? lastName,
    String? email,
    String? role,
    String? gender,
    DateTime? dob,
    String? goals,
    List<String>?interests,
    String? phoneNumber,
    String? profilePic,
    String? goalPic,
    String? height,
    String? weight,
    DateTime? createdAt,
    List<String>? favoriteProductIds,
    List<String>? orderIds,
    List<String>? ordersPlaced,
    String? shopName,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      role: role ?? this.role,
      gender: gender ?? this.gender,
      dob: dob ?? this.dob,
      goals: goals?? this.goals,
      interests: interests??this.interests,
      height: height??this.height,
      weight:  weight?? this.weight,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      profilePic: profilePic ?? this.profilePic,
      goalPic: goalPic ?? this.goalPic,
      createdAt: createdAt ?? this.createdAt,
      favoriteProductIds: favoriteProductIds ?? this.favoriteProductIds,
      orderIds: orderIds ?? this.orderIds,
      ordersPlaced: ordersPlaced ?? this.ordersPlaced,
      shopName: shopName ?? this.shopName,
    );
  }

}*/


