import 'package:get/get.dart';

import '../../../data/repositories/venueRepository/fixtureRepository.dart';
import '../models/fixtureModel.dart';

class FixtureController extends GetxController {
  static FixtureController get instance => Get.find();

  final _fixtureRepository = Get.put(FixtureRepository());

  // Reactive variables
  final RxList<FixtureModel> fixtures = <FixtureModel>[].obs;
  final RxList<FixtureModel> filteredFixtures = <FixtureModel>[].obs;
  final RxList<FixtureModel> liveFixtures = <FixtureModel>[].obs;
  final RxList<FixtureModel> upcomingFixtures = <FixtureModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isSearching = false.obs;
  final RxString errorMessage = ''.obs;
  final RxInt currentPage = 1.obs;
  final RxBool hasMore = true.obs;
  final RxString searchQuery = ''.obs;
  final RxString selectedFilter = 'all'.obs; // all, live, upcoming, finished

  @override
  void onInit() {
    super.onInit();
    loadFixtures();
  }

  Future<void> loadFixtures() async {
    try {
      if (currentPage.value == 1) {
        isLoading.value = true;
      }

      errorMessage.value = '';

      final response = await _fixtureRepository.getFixtures(page: currentPage.value);

      if (currentPage.value == 1) {
        fixtures.assignAll(response.fixtures);
      } else {
        fixtures.addAll(response.fixtures);
      }

      _applyFilter();
      hasMore.value = response.pagination.hasMore;

    } catch (e) {
      errorMessage.value = e.toString();
      Get.snackbar('Error', 'Failed to load fixtures: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadLiveFixtures() async {
    try {
      final response = await _fixtureRepository.getLiveFixtures();
      liveFixtures.assignAll(response.fixtures);
    } catch (e) {
      // Silently fail for live fixtures
      print('Failed to load live fixtures: $e');
    }
  }

  Future<void> loadUpcomingFixtures() async {
    try {
      final response = await _fixtureRepository.getUpcomingFixtures();
      upcomingFixtures.assignAll(response.fixtures);
    } catch (e) {
      // Silently fail for upcoming fixtures
      print('Failed to load upcoming fixtures: $e');
    }
  }

  Future<void> loadMoreFixtures() async {
    if (hasMore.value && !isLoading.value) {
      currentPage.value++;
      await loadFixtures();
    }
  }

  Future<void> refreshFixtures() async {
    currentPage.value = 1;
    fixtures.clear();
    filteredFixtures.clear();
    await loadFixtures();
    await loadLiveFixtures();
    await loadUpcomingFixtures();
  }

  void searchFixtures(String query) {
    searchQuery.value = query;

    if (query.isEmpty) {
      _applyFilter();
      isSearching.value = false;
    } else {
      isSearching.value = true;
      final filtered = fixtures.where((fixture) =>
      fixture.name.toLowerCase().contains(query.toLowerCase()) ||
          fixture.resultInfo.toLowerCase().contains(query.toLowerCase())
      ).toList();
      filteredFixtures.assignAll(filtered);
    }
  }

  void setFilter(String filter) {
    selectedFilter.value = filter;
    _applyFilter();
  }

  void _applyFilter() {
    switch (selectedFilter.value) {
      case 'live':
        filteredFixtures.assignAll(fixtures.where((f) => f.isLive).toList());
        break;
      case 'upcoming':
        filteredFixtures.assignAll(fixtures.where((f) => !f.isFinished && !f.isLive).toList());
        break;
      case 'finished':
        filteredFixtures.assignAll(fixtures.where((f) => f.isFinished).toList());
        break;
      default:
        filteredFixtures.assignAll(fixtures);
    }
  }

  void clearSearch() {
    searchQuery.value = '';
    _applyFilter();
    isSearching.value = false;
  }

  // Group fixtures by date
  Map<String, List<FixtureModel>> get fixturesByDate {
    final Map<String, List<FixtureModel>> grouped = {};

    for (final fixture in filteredFixtures) {
      final date = fixture.formattedDate;
      if (!grouped.containsKey(date)) {
        grouped[date] = [];
      }
      grouped[date]!.add(fixture);
    }

    return grouped;
  }

  // Get featured matches (recent finished or upcoming)
  List<FixtureModel> get featuredMatches {
    final featured = <FixtureModel>[];

    // Add recent finished matches
    final recentFinished = fixtures
        .where((f) => f.isFinished)
        .toList()
      ..sort((a, b) => b.startingAtTimestamp.compareTo(a.startingAtTimestamp));

    if (recentFinished.isNotEmpty) {
      featured.addAll(recentFinished.take(2));
    }

    // Add upcoming matches
    final upcoming = fixtures
        .where((f) => !f.isFinished && !f.isLive)
        .toList()
      ..sort((a, b) => a.startingAtTimestamp.compareTo(b.startingAtTimestamp));

    if (upcoming.isNotEmpty) {
      featured.addAll(upcoming.take(2));
    }

    return featured;
  }

  // Get match highlights (recent finished matches with interesting results)
  List<FixtureModel> get matchHighlights {
    return fixtures
        .where((f) => f.isFinished && f.resultInfo.contains('won'))
        .toList()
      ..sort((a, b) => b.startingAtTimestamp.compareTo(a.startingAtTimestamp))
      ..take(5);
  }
}