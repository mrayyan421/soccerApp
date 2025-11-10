import '../coachModel.dart';

class Country {
  final int id;
  final String name;
  final String? imagePath;
  final String? countryCode;

  Country({
    required this.id,
    required this.name,
    this.imagePath,
    this.countryCode,
  });

  factory Country.fromJson(Map<String, dynamic> json) {
    return Country(
      id: json['id'] ?? 0,
      name: json['name'] ?? 'Unknown Country',
      imagePath: json['image_path'],
      countryCode: json['country_code'],
    );
  }
}

class CountriesResponse {
  final List<Country> data;
  final Pagination pagination;

  CountriesResponse({
    required this.data,
    required this.pagination,
  });

  factory CountriesResponse.fromJson(Map<String, dynamic> json) {
    return CountriesResponse(
      data: (json['data'] as List)
          .map((countryJson) => Country.fromJson(countryJson))
          .toList(),
      pagination: Pagination.fromJson(json['pagination']),
    );
  }
}