import 'package:get/get.dart';

import '../../features/news/models/coachModel.dart';
import '../../features/news/models/locationModels/countryModel.dart';
import '../../features/news/models/venueModel.dart';
import '../../utils/constants/sportmonksAPIService.dart';

class CountryService extends GetxService {
  final SportMonksApiService _apiService = SportMonksApiService.instance;
  final RxMap<int, Country> _countries = <int, Country>{}.obs;
  final RxBool _isLoading = false.obs;

  Map<int, Country> get countries => _countries;
  bool get isLoading => _isLoading.value;

  @override
  void onInit() {
    super.onInit();
    fetchAllCountries();
  }

  Future<void> fetchAllCountries() async {
    _isLoading.value = true;
    int page = 1;
    bool hasMore = true;

    try {
      while (hasMore) {
        final response = await _apiService.getCountries(page: page);

        for (final country in response.data) {
          _countries[country.id] = country;
        }

        hasMore = response.pagination.hasMore;
        page++;
      }
    } catch (e) {
      print('Error fetching countries: $e');
    } finally {
      _isLoading.value = false;
    }
  }

  String getCountryName(int? countryId) {
    if (countryId == null) return 'Unknown';
    return _countries[countryId]?.name ?? 'Unknown';
  }

  Country? getCountry(int? countryId) {
    if (countryId == null) return null;
    return _countries[countryId];
  }

  List<Country> getCountriesFromIds(List<int?> countryIds) {
    final uniqueIds = countryIds.whereType<int>().toSet();
    return uniqueIds.map((id) => _countries[id]).whereType<Country>().toList();
  }

  // Get countries that exist in both coaches and venues
  List<Country> getCommonCountries(List<Coach> coaches, List<VenueModel> venues) {
    final coachCountryIds = coaches.map((c) => c.countryId).whereType<int>().toSet();
    final venueCountryIds = venues.map((v) => v.countryId).whereType<int>().toSet();

    final commonIds = coachCountryIds.intersection(venueCountryIds);
    return commonIds.map((id) => _countries[id]).whereType<Country>().toList();
  }

  // Get coaches by country
  List<Coach> getCoachesByCountry(List<Coach> coaches, int countryId) {
    return coaches.where((coach) => coach.countryId == countryId).toList();
  }

  // Get venues by country
  List<VenueModel> getVenuesByCountry(List<VenueModel> venues, int countryId) {
    return venues.where((venue) => venue.countryId == countryId).toList();
  }
}