import 'package:b_t_b/features/news/controllers/playerController.dart';
import 'package:b_t_b/features/news/controllers/userListController.dart';
import 'package:b_t_b/features/news/controllers/venueController.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';

import '../../../features/news/controllers/coachController.dart';
import '../../../features/news/controllers/refereeController.dart';


final venueController=Get.put(VenueController());
final coachController=Get.put(CoachController());
final refereeController=Get.put(RefereeController());
final playerController=Get.put(PlayerController());
final userListController=Get.put(UserListController());


class StatisticsWidget extends StatelessWidget {


  final IconData icon1;
  final IconData icon2;
  final IconData icon3;
  final IconData? icon4;
  final String title1;
  final String title2;
  final String title3;
  final String title4;
  final VoidCallback onTap1;
  final VoidCallback onTap2;
  final VoidCallback onTap3;
  final VoidCallback? onTap4;
  const StatisticsWidget({super.key, required this.icon1, required this.icon2, required this.icon3, required this.title1, required this.title2, required this.title3, required this.onTap1, required this.onTap2, required this.onTap3, this.icon4, this.onTap4, this.title4=''});

  @override
  Widget build(BuildContext context) {
    return Obx(() => Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          buildStatItem(
            title1,
            coachController.filteredCoachesCount.toString(),
            icon1,
            Colors.blue,
            onTap1
          ),
          buildStatItem(
            title2,
            refereeController.referees.length.toString(),
            icon2,
            Colors.green,
            onTap2
          ),
          buildStatItem(
            title3,
            playerController.totalPlayers.toString(),/*'${_calculateTotalCapacity()}',*/
            icon3,
            Colors.orange,
            onTap3
          ),
          buildStatItem(
              title4,
              userListController.filteredFootballers.length.toString(),/*'${_calculateTotalCapacity()}',*/
              icon4??Icons.no_accounts,
              Colors.teal,
            onTap4!
          ),
        ],
      ),
    ));
  }

  Widget buildStatItem(String title, String value, IconData icon, Color color,VoidCallback onTap) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: GestureDetector(onTap:onTap,child: Icon(icon, color: color, size: 20)),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        Text(
          title,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }

  String _calculateTotalCapacity() {
    // Add your capacity calculation logic here
    final totalCapacity = venueController.filteredVenues.fold<int>(
        0,
            (sum, venue) => sum + (venue.capacity ?? 0)
    );
    return (totalCapacity / 1000).toStringAsFixed(1);
  }
}

String _calculateTotalCapacity() {
  final total = venueController.filteredVenues.fold<int>(
      0, (sum, venue) => sum + venue.capacity);
  return (total / 1000).toStringAsFixed(1);
}


Widget buildStatItem(String title, String value, IconData icon, Color color,VoidCallback onTap) {
  return Column(
    children: [
      Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: GestureDetector(onTap:onTap,child: Icon(icon, color: color, size: 20)),
      ),
      const SizedBox(height: 4),
      Text(
        value,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
      Text(
        title,
        style: TextStyle(
          fontSize: 12,
          color: Colors.grey[600],
        ),
      ),
    ],
  );
}
