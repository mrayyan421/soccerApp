import 'package:b_t_b/utils/constants/sportmonksAPIService.dart';
import 'package:get/get.dart';

import '../../../features/news/models/venueModel.dart';

class VenueRepository extends GetxService {
  static VenueRepository get instance => Get.find();

  final SportMonksApiService _sportMonksService = SportMonksApiService();

  Future<VenuesResponse> getVenues({int page = 1}) async {
    try {
      return await _sportMonksService.getVenues(page: page);
    } catch (e) {
      throw 'Failed to fetch venues: $e';
    }
  }

  Future<VenuesResponse> searchVenues(String query) async {
    try {
      return await _sportMonksService.searchVenues(query);
    } catch (e) {
      throw 'Failed to search venues: $e';
    }
  }
}