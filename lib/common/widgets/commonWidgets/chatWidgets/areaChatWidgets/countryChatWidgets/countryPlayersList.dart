/*import 'package:b_t_b/features/area/controllers/country_players_controller.dart';
import 'package:b_t_b/utils/constants/colorConstants.dart';
import 'package:b_t_b/utils/constants/size.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../coachWidgets/playerCard.dart';

class PlayersList extends StatelessWidget {
  final String country;
  final String state;
  final String city;

  const PlayersList({
    super.key,
    required this.country,
    required this.state,
    required this.city,
  });

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(CountryPlayersController());

    // Initialize with selected location
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.fetchPlayersByCountry(country, state, city);
    });

    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      if (controller.players.isEmpty) {
        return const Center(
          child: Text('No players found in this area'),
        );
      }

      return ListView.builder(
        padding: const EdgeInsets.all(kSizes.mediumPadding),
        itemCount: controller.players.length,
        itemBuilder: (context, index) {
          final player = controller.players[index];
          return PlayerCard(player: player, onTap: () {  },);
        },
      );
    });
  }
}*/