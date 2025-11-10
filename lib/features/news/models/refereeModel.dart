// models/referee_model.dart
class Referee {
  final int id;
  final int sportId;
  final int? countryId;
  final String commonName;
  final String? firstName;
  final String? lastName;
  final String name;
  final String displayName;
  final String imagePath;
  final int? height;
  final int? weight;
  final String? dateOfBirth;
  final String? gender;

  Referee({
    required this.id,
    required this.sportId,
    this.countryId,
    required this.commonName,
    this.firstName,
    this.lastName,
    required this.name,
    required this.displayName,
    required this.imagePath,
    this.height,
    this.weight,
    this.dateOfBirth,
    this.gender,
  });

  factory Referee.fromJson(Map<String, dynamic> json) {
    return Referee(
      id: json['id'] ?? 0,
      sportId: json['sport_id'] ?? 1,
      countryId: json['country_id'],
      commonName: json['common_name'] ?? '',
      firstName: json['firstname'],
      lastName: json['lastname'],
      name: json['name'] ?? '',
      displayName: json['display_name'] ?? '',
      imagePath: json['image_path'] ?? '',
      height: json['height'],
      weight: json['weight'],
      dateOfBirth: json['date_of_birth'],
      gender: json['gender'],
    );
  }

  String get fullName {
    if (firstName != null && lastName != null) {
      return '$firstName $lastName';
    } else if (firstName != null) {
      return firstName!;
    } else if (lastName != null) {
      return lastName!;
    } else {
      return displayName;
    }
  }

  int? get age {
    if (dateOfBirth == null) return null;
    try {
      final birthDate = DateTime.parse(dateOfBirth!);
      final now = DateTime.now();
      int age = now.year - birthDate.year;

      if (now.month < birthDate.month ||
          (now.month == birthDate.month && now.day < birthDate.day)) {
        age--;
      }
      return age;
    } catch (e) {
      return null;
    }
  }

  bool get hasImage => !imagePath.contains('placeholder');

  String get type => 'Referee';

  @override
  String toString() {
    return 'Referee{id: $id, name: $name, commonName: $commonName}';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is Referee &&
              runtimeType == other.runtimeType &&
              id == other.id;

  @override
  int get hashCode => id.hashCode;
}

class RefereesResponse {
  final List<Referee> data;
  final Pagination pagination;
  final List<dynamic> subscription;
  final Map<String, dynamic> rateLimit;
  final String timezone;

  RefereesResponse({
    required this.data,
    required this.pagination,
    required this.subscription,
    required this.rateLimit,
    required this.timezone,
  });

  factory RefereesResponse.fromJson(Map<String, dynamic> json) {
    return RefereesResponse(
      data: (json['data'] as List)
          .map((refereeJson) => Referee.fromJson(refereeJson))
          .toList(),
      pagination: Pagination.fromJson(json['pagination']),
      subscription: json['subscription'] ?? [],
      rateLimit: json['rate_limit'] ?? {},
      timezone: json['timezone'] ?? 'UTC',
    );
  }
}

class Pagination {
  final int count;
  final int perPage;
  final int currentPage;
  final String? nextPage;
  final bool hasMore;

  Pagination({
    required this.count,
    required this.perPage,
    required this.currentPage,
    this.nextPage,
    required this.hasMore,
  });

  factory Pagination.fromJson(Map<String, dynamic> json) {
    return Pagination(
      count: json['count'] ?? 0,
      perPage: json['per_page'] ?? 0,
      currentPage: json['current_page'] ?? 1,
      nextPage: json['next_page'],
      hasMore: json['has_more'] ?? false,
    );
  }
}