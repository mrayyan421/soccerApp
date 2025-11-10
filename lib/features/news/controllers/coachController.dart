/*import 'package:flutter/foundation.dart';

import '../../../utils/constants/sportmonksAPIService.dart';
import '../models/coachModel.dart';

class CoachController with ChangeNotifier {
  final _service = SportMonksApiService.instance;

  List<Coach> _coaches = [];
  List<Coach> _filteredCoaches = [];
  String _searchQuery = '';
  bool _isLoading = false;
  bool _hasError = false;
  String _errorMessage = '';

  List<Coach> get coaches => _filteredCoaches;
  bool get isLoading => _isLoading;
  bool get hasError => _hasError;
  String get errorMessage => _errorMessage;

  Future<void> fetchCoaches() async {
    _isLoading = true;
    _hasError = false;
    _errorMessage = '';
    notifyListeners();

    try {
      final List<Coach> coaches = await _service.getCoaches();
      _coaches = coaches;
      _filteredCoaches = coaches;
    } catch (e) {
      _hasError = true;
      _errorMessage = e.toString();
      print('Error fetching coaches: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void searchCoaches(String query) {
    _searchQuery = query.toLowerCase();
    if (_searchQuery.isEmpty) {
      _filteredCoaches = _coaches;
    } else {
      _filteredCoaches = _coaches.where((coach) {
        return coach.commonName.toLowerCase().contains(_searchQuery) ||
            coach.displayName.toLowerCase().contains(_searchQuery) ||
            coach.fullName.toLowerCase().contains(_searchQuery);
      }).toList();
    }
    notifyListeners();
  }

  void clearSearch() {
    _searchQuery = '';
    _filteredCoaches = _coaches;
    notifyListeners();
  }

  void clearError() {
    _hasError = false;
    _errorMessage = '';
    notifyListeners();
  }
}*/

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../../../utils/constants/sportmonksAPIService.dart';
import '../models/coachModel.dart';

class CoachController extends GetxController {
  final _apiService = SportMonksApiService.instance;

  final RxList<Coach> _coaches = <Coach>[].obs;
  final RxList<Coach> _filteredCoaches = <Coach>[].obs;
  final RxString _searchQuery = ''.obs;
  final RxBool _isLoading = false.obs;
  final RxBool _hasMore = true.obs;
  final RxString _errorMessage = ''.obs;
  final RxInt _currentPage = 1.obs;

  List<Coach> get coaches => _coaches;
  List<Coach> get filteredCoaches => _filteredCoaches;
  bool get isLoading => _isLoading.value;
  bool get hasMore => _hasMore.value;
  String get searchQuery => _searchQuery.value;
  String get errorMessage => _errorMessage.value;

  // Coach statistics getters
  int get totalCoaches => _coaches.length;
  int get filteredCoachesCount => _filteredCoaches.length;

  // Get unique countries from coaches
  List<String> get uniqueCountries {
    final countries = _coaches.map((coach) => coach.countryId.toString()).toSet();
    return countries.toList();
  }

  int get uniqueCountriesCount => uniqueCountries.length;

  // Calculate average age of coaches
  double get averageAge {
    if (_coaches.isEmpty) return 0.0;
    final validAges = _coaches.where((coach) => coach.age > 0).toList();
    if (validAges.isEmpty) return 0.0;
    final totalAge = validAges.fold(0, (sum, coach) => sum + coach.age);
    return totalAge / validAges.length;
  }

  @override
  void onInit() {
    super.onInit();
    fetchCoaches();
  }

  Future<void> fetchCoaches() async {
    try {
      _isLoading.value = true;
      _errorMessage.value = '';

      final response = await _apiService.getCoaches(page: _currentPage.value);

      if (_currentPage.value == 1) {
        _coaches.value = response.data;
      } else {
        _coaches.addAll(response.data);
      }

      _filteredCoaches.value = _coaches;
      _hasMore.value = response.pagination.hasMore;

      if (response.pagination.hasMore) {
        _currentPage.value++;
      }

    } catch (e) {
      _errorMessage.value = 'Failed to load coaches: ${e.toString()}';
      print('Error fetching coaches: $e');
    } finally {
      _isLoading.value = false;
    }
  }

  Future<void> refreshCoaches() async {
    _currentPage.value = 1;
    _coaches.value = [];
    _filteredCoaches.value = [];
    await fetchCoaches();
  }

  Future<void> loadMoreCoaches() async {
    if (!_isLoading.value && _hasMore.value) {
      await fetchCoaches();
    }
  }

  void searchCoaches(String query) {
    _searchQuery.value = query.toLowerCase();

    if (_searchQuery.value.isEmpty) {
      _filteredCoaches.value = _coaches;
    } else {
      _filteredCoaches.value = _coaches.where((coach) {
        return coach.commonName.toLowerCase().contains(_searchQuery.value) ||
            coach.displayName.toLowerCase().contains(_searchQuery.value) ||
            coach.fullName.toLowerCase().contains(_searchQuery.value);
      }).toList();
    }
  }

  void clearSearch() {
    _searchQuery.value = '';
    _filteredCoaches.value = _coaches;
  }

  void clearError() {
    _errorMessage.value = '';
  }
}

/*import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../utils/constants/sportmonksAPIService.dart';
import '../models/coachModel.dart';

class CoachController extends GetxController {
  static CoachController get instance => Get.find();

  final SportMonksApiService _apiService = SportMonksApiService.instance;

  // Reactive variables
  var coaches = <Coach>[].obs;
  var filteredCoaches = <Coach>[].obs;
  var isLoading = false.obs;
  var searchQuery = ''.obs;
  var currentPage = 1.obs;
  var hasMore = true.obs;
  var errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchCoaches();
  }

  Future<void> fetchCoaches({bool loadMore = false}) async {
    try {
      if (!loadMore) {
        isLoading.value = true;
        currentPage.value = 1;
        hasMore.value = true;
      }

      errorMessage.value = '';

      final response = await _apiService.getCoaches(page: currentPage.value);

      if (loadMore) {
        coaches.addAll(response.data);
      } else {
        coaches.value = response.data;
      }

      filteredCoaches.value = coaches;

      hasMore.value = response.pagination.hasMore;
      if (hasMore.value) {
        currentPage.value++;
      }

    } catch (e) {
      errorMessage.value = e.toString();
      Get.snackbar(
        'Error',
        'Failed to load coaches: ${e.toString()}',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  void searchCoaches(String query) {
    searchQuery.value = query;

    if (query.isEmpty) {
      filteredCoaches.value = coaches;
    } else {
      final lowerQuery = query.toLowerCase();
      filteredCoaches.value = coaches.where((coach) {
        return coach.fullName.toLowerCase().contains(lowerQuery) ||
            coach.commonName.toLowerCase().contains(lowerQuery) ||
            coach.displayName.toLowerCase().contains(lowerQuery);
      }).toList();
    }
  }

  void clearSearch() {
    searchQuery.value = '';
    filteredCoaches.value = coaches;
  }

  Future<void> refreshCoaches() async {
    await fetchCoaches(loadMore: false);
  }

  void loadMoreCoaches() {
    if (!isLoading.value && hasMore.value && searchQuery.value.isEmpty) {
      fetchCoaches(loadMore: true);
    }
  }

  // Filter coaches by country
  Future<void> filterByCountry(int countryId) async {
    try {
      isLoading.value = true;
      final response = await _apiService.getCoachesByCountry(countryId);
      coaches.value = response.data;
      filteredCoaches.value = coaches;
      hasMore.value = response.pagination.hasMore;
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

}*/