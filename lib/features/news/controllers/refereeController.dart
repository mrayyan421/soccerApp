import 'package:get/get.dart';
import '../../../utils/constants/sportmonksAPIService.dart';
import '../models/refereeModel.dart';

class RefereeController extends GetxController {
  final SportMonksApiService _service = SportMonksApiService.instance;

  final RxList<Referee> _referees = <Referee>[].obs;
  final RxList<Referee> _filteredReferees = <Referee>[].obs;
  final RxString _searchQuery = ''.obs;
  final RxBool _isLoading = false.obs;
  final RxBool _hasError = false.obs;
  final RxString _errorMessage = ''.obs;
  final RxInt _currentPage = 1.obs;
  final RxBool _hasMore = true.obs;

  List<Referee> get referees => _referees;
  List<Referee> get filteredReferees => _filteredReferees;
  bool get isLoading => _isLoading.value;
  bool get hasError => _hasError.value;
  bool get hasMore => _hasMore.value;
  String get errorMessage => _errorMessage.value;
  String get searchQuery => _searchQuery.value;

  // Referee statistics getters
  int get totalReferees => _referees.length;
  int get filteredRefereesCount => _filteredReferees.length;

  List<String> get uniqueCountries {
    final countries = _referees
        .where((referee) => referee.countryId != null)
        .map((referee) => referee.countryId.toString())
        .toSet();
    return countries.toList();
  }

  int get uniqueCountriesCount => uniqueCountries.length;

  int get refereesWithImages => _referees.where((referee) => referee.hasImage).length;
  int get refereesWithoutImages => _referees.where((referee) => !referee.hasImage).length;


  @override
  void onInit() {
    super.onInit();
    fetchReferees();
  }

  Future<void> fetchReferees() async {
    try {
      _isLoading.value = true;
      _hasError.value = false;
      _errorMessage.value = '';

      // This returns RefereesResponse, not Referee
      final RefereesResponse response = await _service.getReferees(page: _currentPage.value);

      if (_currentPage.value == 1) {
        _referees.value = response.data; // response.data is List<Referee>
      } else {
        _referees.addAll(response.data); // response.data is List<Referee>
      }

      _filteredReferees.value = _referees;
      _hasMore.value = response.pagination.hasMore; // response.pagination is Pagination

      if (response.pagination.hasMore) {
        _currentPage.value++;
      }

    } catch (e) {
      _hasError.value = true;
      _errorMessage.value = 'Failed to load referees: ${e.toString()}';
      print('Error fetching referees: $e');
    } finally {
      _isLoading.value = false;
    }
  }

  Future<void> refreshReferees() async {
    _currentPage.value = 1;
    _referees.value = [];
    _filteredReferees.value = [];
    await fetchReferees();
  }

  Future<void> loadMoreReferees() async {
    if (!_isLoading.value && _hasMore.value) {
      await fetchReferees();
    }
  }

  void searchReferees(String query) {
    _searchQuery.value = query.toLowerCase();

    if (_searchQuery.value.isEmpty) {
      _filteredReferees.value = _referees;
    } else {
      _filteredReferees.value = _referees.where((referee) {
        return referee.commonName.toLowerCase().contains(_searchQuery.value) ||
            referee.displayName.toLowerCase().contains(_searchQuery.value) ||
            referee.fullName.toLowerCase().contains(_searchQuery.value);
      }).toList();
    }
  }

  void clearSearch() {
    _searchQuery.value = '';
    _filteredReferees.value = _referees;
  }

  void clearError() {
    _hasError.value = false;
    _errorMessage.value = '';
  }
}