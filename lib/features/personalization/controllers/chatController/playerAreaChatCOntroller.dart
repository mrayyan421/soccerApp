// features/players/controllers/player_controller.dart
import 'package:get/get.dart';

import '../../../../common/widgets/loaders/basicLoaders.dart';
import '../../../../data/repositories/chatRepository/playerAreaChatRepository.dart';
import '../../../authentication/models/userModels/userModel.dart';

class PlayerAreaChatController extends GetxController {
  static PlayerAreaChatController get instance => Get.find();

  final _playerRepository = PlayerAreaChatRepository();

  final RxList<UserModel> allPlayers = <UserModel>[].obs;
  final RxBool isLoading = true.obs;
  final RxString selectedCountry = ''.obs;
  final RxString errorMessage = ''.obs;

  // Load users by country
  Future<void> loadUsersByCountry(String country) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      selectedCountry.value = country;

      final users = await _playerRepository.fetchUsersByCountry(country);
      allPlayers.assignAll(users);

    } catch (e) {
      errorMessage.value = 'Failed to load players: $e';
      kLoaders.errorSnackBar(title: 'Error', message: 'Failed to load players');
    } finally {
      isLoading.value = false;
    }
  }

  // Stream users by country
  void streamUsersByCountry(String country) {
    isLoading.value = true;
    selectedCountry.value = country;

    _playerRepository.getUsersByCountry(country).listen((users) {
      allPlayers.assignAll(users);
      isLoading.value = false;
    }, onError: (error) {
      errorMessage.value = 'Error streaming players: $error';
      isLoading.value = false;
    });
  }

  // Clear all data
  void clearData() {
    allPlayers.clear();
    selectedCountry.value = '';
    errorMessage.value = '';
  }

  // Get player display name
  String getPlayerDisplayName(UserModel user) {
    return '${user.firstName} ${user.lastName}'.trim();
  }

  // Get player position (using role)
  String getPlayerPosition(UserModel user) {
    return user.role;
  }

  // Get player description (using goals or other fields)
  String getPlayerDescription(UserModel user) {
    return user.goals?.isNotEmpty == true ? user.goals! : 'Football Player';
  }
}