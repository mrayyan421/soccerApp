import 'package:get/get.dart';

import '../../../data/repositories/venueRepository/venueRepository.dart';
import '../models/venueModel.dart';

class VenueController extends GetxController {
  static VenueController get instance => Get.find();

  final  _venueRepository = Get.put(VenueRepository());

  // Reactive variables
  final RxList<VenueModel> venues = <VenueModel>[].obs;
  final RxList<VenueModel> filteredVenues = <VenueModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isSearching = false.obs;
  final RxString errorMessage = ''.obs;
  final RxInt currentPage = 1.obs;
  final RxBool hasMore = true.obs;
  final RxString searchQuery = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadVenues();
  }

  Future<void> loadVenues() async {
    try {
      if (currentPage.value == 1) {
        isLoading.value = true;
      }

      errorMessage.value = '';

      final response = await _venueRepository.getVenues(page: currentPage.value);

      if (currentPage.value == 1) {
        venues.assignAll(response.venues);
      } else {
        venues.addAll(response.venues);
      }

      filteredVenues.assignAll(venues);
      hasMore.value = response.pagination.hasMore;

    } catch (e) {
      errorMessage.value = e.toString();
      Get.snackbar('Error', 'Failed to load venues: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadMoreVenues() async {
    if (hasMore.value && !isLoading.value) {
      currentPage.value++;
      await loadVenues();
    }
  }

  Future<void> refreshVenues() async {
    currentPage.value = 1;
    venues.clear();
    filteredVenues.clear();
    await loadVenues();
  }

  void searchVenues(String query) {
    searchQuery.value = query;

    if (query.isEmpty) {
      filteredVenues.assignAll(venues);
      isSearching.value = false;
    } else {
      isSearching.value = true;
      final filtered = venues.where((venue) =>
      venue.name.toLowerCase().contains(query.toLowerCase()) ||
          venue.cityName.toLowerCase().contains(query.toLowerCase()) ||
          venue.address.toLowerCase().contains(query.toLowerCase())
      ).toList();
      filteredVenues.assignAll(filtered);
    }
  }

  void clearSearch() {
    searchQuery.value = '';
    filteredVenues.assignAll(venues);
    isSearching.value = false;
  }

  List<VenueModel> get venuesByCapacity {
    final sorted = List<VenueModel>.from(filteredVenues);
    sorted.sort((a, b) => b.capacity.compareTo(a.capacity));
    return sorted;
  }

  List<String> get uniqueCities {
    final cities = filteredVenues.map((venue) => venue.cityName).toSet().toList();
    cities.sort();
    return cities;
  }

  List<VenueModel> getVenuesByCity(String city) {
    return filteredVenues.where((venue) => venue.cityName == city).toList();
  }
  //country mthd


}