class Coach {
  final int id;
  final int playerId;
  final int sportId;
  final int countryId;
  final int nationalityId;
  final int? cityId;
  final String commonName;
  final String firstName;
  final String lastName;
  final String name;
  final String displayName;
  final String imagePath;
  final int? height;
  final int? weight;
  final String dateOfBirth;
  final String gender;

  Coach({
    required this.id,
    required this.playerId,
    required this.sportId,
    required this.countryId,
    required this.nationalityId,
    this.cityId,
    required this.commonName,
    required this.firstName,
    required this.lastName,
    required this.name,
    required this.displayName,
    required this.imagePath,
    this.height,
    this.weight,
    required this.dateOfBirth,
    required this.gender,
  });

  factory Coach.fromJson(Map<String, dynamic> json) {
    return Coach(
      id: json['id'],
      playerId: json['player_id'],
      sportId: json['sport_id'],
      countryId: json['country_id'],
      nationalityId: json['nationality_id'],
      cityId: json['city_id'],
      commonName: json['common_name'],
      firstName: json['firstname'],
      lastName: json['lastname'],
      name: json['name'],
      displayName: json['display_name'],
      imagePath: json['image_path'],
      height: json['height'],
      weight: json['weight'],
      dateOfBirth: json['date_of_birth'],
      gender: json['gender'],
    );
  }

  String get fullName => '$firstName $lastName';

  int get age {
    try {
      final birthDate = DateTime.parse(dateOfBirth);
      final now = DateTime.now();
      int age = now.year - birthDate.year;
      if (now.month < birthDate.month ||
          (now.month == birthDate.month && now.day < birthDate.day)) {
        age--;
      }
      return age;
    } catch (e) {
      return 0;
    }
  }

  bool get hasImage => !imagePath.contains('placeholder');
}

class CoachesResponse {
  final List<Coach> data;
  final Pagination pagination;
  final List<dynamic> subscription;
  final Map<String, dynamic> rateLimit;
  final String timezone;

  CoachesResponse({
    required this.data,
    required this.pagination,
    required this.subscription,
    required this.rateLimit,
    required this.timezone,
  });

  factory CoachesResponse.fromJson(Map<String, dynamic> json) {
    return CoachesResponse(
      data: (json['data'] as List)
          .map((coachJson) => Coach.fromJson(coachJson))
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
      count: json['count'],
      perPage: json['per_page'],
      currentPage: json['current_page'],
      nextPage: json['next_page'],
      hasMore: json['has_more'],
    );
  }
}