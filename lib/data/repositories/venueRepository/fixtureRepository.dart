import 'package:get/get.dart';
import '../../../features/news/models/fixtureModel.dart';
import '../../../utils/constants/sportmonksAPIService.dart';

class FixtureRepository extends GetxService {
  static FixtureRepository get instance => Get.find();

  final SportMonksApiService _sportMonksService = SportMonksApiService();

  Future<FixturesResponse> getFixtures({int page = 1, String? date}) async {
    try {
      return await _sportMonksService.getFixtures(page: page, date: date);
    } catch (e) {
      throw 'Failed to fetch fixtures: $e';
    }
  }

  Future<FixturesResponse> getLiveFixtures() async {
    try {
      return await _sportMonksService.getLiveFixtures();
    } catch (e) {
      throw 'Failed to fetch live fixtures: $e';
    }
  }

  Future<FixturesResponse> searchFixtures(String query) async {
    try {
      return await _sportMonksService.searchFixtures(query);
    } catch (e) {
      throw 'Failed to search fixtures: $e';
    }
  }

  // Get today's fixtures
  Future<FixturesResponse> getTodaysFixtures() async {
    final today = DateTime.now().toIso8601String().split('T')[0];
    return await getFixtures(date: today);
  }

  // Get upcoming fixtures
  Future<FixturesResponse> getUpcomingFixtures() async {
    final today = DateTime.now();
    final upcomingDate = today.add(const Duration(days: 7)).toIso8601String().split('T')[0];
    return await getFixtures(date: upcomingDate);
  }
}