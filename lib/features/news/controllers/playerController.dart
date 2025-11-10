import 'package:get/get.dart';
import '../../../utils/constants/sportmonksAPIService.dart';
import '../models/playerModel.dart';

class PlayerController extends GetxController {
  final _service = SportMonksApiService.instance;

  final RxList<Player> _players = <Player>[].obs;
  final RxList<Player> _filteredPlayers = <Player>[].obs;
  final RxString _searchQuery = ''.obs;
  final RxBool _isLoading = false.obs;
  final RxBool _hasError = false.obs;
  final RxString _errorMessage = ''.obs;
  final RxInt _currentPage = 1.obs;
  final RxBool _hasMore = true.obs;
  final RxInt _totalPlayers = 0.obs;

  List<Player> get players => _players;
  List<Player> get filteredPlayers => _filteredPlayers;
  bool get isLoading => _isLoading.value;
  bool get hasError => _hasError.value;
  bool get hasMore => _hasMore.value;
  String get errorMessage => _errorMessage.value;
  String get searchQuery => _searchQuery.value;
  int get totalPlayers => _totalPlayers.value;
  int get filteredPlayersCount => _filteredPlayers.length;

  // Player statistics getters
  int get playersWithImages => _players.where((player) => player.hasImage).length;
  int get playersWithoutImages => _players.where((player) => !player.hasImage).length;

  @override
  void onInit() {
    super.onInit();
    fetchPlayers();
  }

  Future<void> fetchPlayers() async {
    try {
      _isLoading.value = true;
      _hasError.value = false;
      _errorMessage.value = '';

      final PlayersResponse response = await _service.getPlayers(page: _currentPage.value);

      if (_currentPage.value == 1) {
        _players.value = response.data;
        _totalPlayers.value = response.pagination.count;
      } else {
        _players.addAll(response.data);
      }

      _filteredPlayers.value = _players;
      _hasMore.value = response.pagination.hasMore;

      if (response.pagination.hasMore) {
        _currentPage.value++;
      }

    } catch (e) {
      _hasError.value = true;
      _errorMessage.value = 'Failed to load players: ${e.toString()}';
      print('Error fetching players: $e');
    } finally {
      _isLoading.value = false;
    }
  }

  Future<void> refreshPlayers() async {
    _currentPage.value = 1;
    _players.value = [];
    _filteredPlayers.value = [];
    _totalPlayers.value = 0;
    await fetchPlayers();
  }

  Future<void> loadMorePlayers() async {
    if (!_isLoading.value && _hasMore.value) {
      await fetchPlayers();
    }
  }

  void searchPlayers(String query) {
    _searchQuery.value = query.toLowerCase();

    if (_searchQuery.value.isEmpty) {
      _filteredPlayers.value = _players;
    } else {
      _filteredPlayers.value = _players.where((player) {
        return player.commonName.toLowerCase().contains(_searchQuery.value) ||
            player.displayName.toLowerCase().contains(_searchQuery.value) ||
            player.fullName.toLowerCase().contains(_searchQuery.value);
      }).toList();
    }
  }

  void clearSearch() {
    _searchQuery.value = '';
    _filteredPlayers.value = _players;
  }

  void clearError() {
    _hasError.value = false;
    _errorMessage.value = '';
  }
}