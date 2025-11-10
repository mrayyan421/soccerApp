class VenueModel {
  final int id;
  final int? countryId;
  final int? cityId;
  final String name;
  final String address;
  final String? zipcode;
  final String latitude;
  final String longitude;
  final int capacity;
  final String? imagePath;
  final String cityName;
  final String surface;
  final bool nationalTeam;

  VenueModel({
    required this.id,
    this.countryId,
    this.cityId,
    required this.name,
    required this.address,
    this.zipcode,
    required this.latitude,
    required this.longitude,
    required this.capacity,
    this.imagePath,
    required this.cityName,
    required this.surface,
    required this.nationalTeam,
  });

  factory VenueModel.fromJson(Map<String, dynamic> json) {
    return VenueModel(
      id: json['id'],
      countryId: json['country_id'],
      cityId: json['city_id'],
      name: json['name'] ?? 'Unknown Venue',
      address: json['address'] ?? 'No address available',
      zipcode: json['zipcode'],
      latitude: json['latitude'] ?? '0.0',
      longitude: json['longitude'] ?? '0.0',
      capacity: json['capacity'] ?? 0,
      imagePath: json['image_path'],
      cityName: json['city_name'] ?? 'Unknown City',
      surface: json['surface'] ?? 'Unknown surface',
      nationalTeam: json['national_team'] ?? false,
    );
  }
}

class VenuesResponse {
  final List<VenueModel> venues;
  final Pagination pagination;

  VenuesResponse({
    required this.venues,
    required this.pagination,
  });

  factory VenuesResponse.fromJson(Map<String, dynamic> json) {
    final venues = (json['data'] as List)
        .map((venueJson) => VenueModel.fromJson(venueJson))
        .toList();

    final pagination = Pagination.fromJson(json['pagination']);

    return VenuesResponse(
      venues: venues,
      pagination: pagination,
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