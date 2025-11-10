import 'package:get/get.dart';
import 'package:b_t_b/features/authentication/models/userModels/userModel.dart';
import '../../../data/repositories/userRepository/userRepository.dart';

class UserListController extends GetxController {
  final _userRepository = Get.put(UserRepository());

  final RxList<UserModel> allUsers = <UserModel>[].obs;
  final RxList<UserModel> filteredUsers = <UserModel>[].obs;

  // New vars for footballers
  // final RxBool _hasMore = true.obs;
  final RxList<UserModel> _filteredFootballers = <UserModel>[].obs;
  List<UserModel> get filteredFootballers => _filteredFootballers;
  int get filteredPlayersCount => _filteredFootballers.length;
  // bool get hasMore => _hasMore.value;

  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxString searchQuery = ''.obs;
  final RxBool hasMore = true.obs;

  @override
  void onInit() {
    super.onInit();
    fetchAllUsers();
  }

  Future<void> fetchAllUsers() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      print('🔄 UserListController: Fetching all users...');
      final users = await _userRepository.fetchAllUsers();

      allUsers.assignAll(users);
      filteredUsers.assignAll(users);

      // Also update filtered footballers if needed
      _filteredFootballers.assignAll(users);

      print('✅ UserListController: Successfully loaded ${users.length} users');
    } catch (e) {
      errorMessage.value = 'Failed to load users: $e';
      print('❌ UserListController Error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> searchUsers(String query) async {
    try {
      searchQuery.value = query;

      if (query.isEmpty) {
        filteredUsers.assignAll(allUsers);
        _filteredFootballers.assignAll(allUsers);
        return;
      }

      isLoading.value = true;
      final results = await _userRepository.searchUsers(query);
      filteredUsers.assignAll(results);
      _filteredFootballers.assignAll(results);
    } catch (e) {
      errorMessage.value = 'Search failed: $e';
      filteredUsers.assignAll(allUsers);
      _filteredFootballers.assignAll(allUsers);
    } finally {
      isLoading.value = false;
    }
  }

  void clearSearch() {
    searchQuery.value = '';
    filteredUsers.assignAll(allUsers);
    _filteredFootballers.assignAll(allUsers);
  }

  void clearError() {
    errorMessage.value = '';
  }

  Future<void> refreshUsers() async {
    await fetchAllUsers();
  }

  // Filter footballers specifically (if you need additional filtering)
  void filterFootballers() {
    // Add any specific filtering logic for footballers here
    // For now, just use all filtered users
    _filteredFootballers.assignAll(filteredUsers);
  }

  // For pagination if needed later
  Future<void> loadMoreUsers() async {
    if (!hasMore.value || isLoading.value) return;

    try {
      isLoading.value = true;
      // Implement pagination logic here if you modify repository to support it
      // For now, since we fetch all users at once, pagination is not needed
      hasMore.value = false;
    } catch (e) {
      errorMessage.value = 'Failed to load more users: $e';
    } finally {
      isLoading.value = false;
    }
  }
}