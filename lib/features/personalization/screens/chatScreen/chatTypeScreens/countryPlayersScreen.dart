import 'package:b_t_b/utils/constants/colorConstants.dart';
import 'package:b_t_b/utils/constants/size.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../common/widgets/commonWidgets/chatWidgets/areaChatWidgets/countryChatWidgets/countryHeader.dart';
import '../../../../../common/widgets/commonWidgets/chatWidgets/areaChatWidgets/countryChatWidgets/countryPlayersList.dart';

class CountryPlayersScreen extends StatelessWidget {
  final String selectedCountry;
  final String selectedState;
  final String selectedCity;

  const CountryPlayersScreen({
    super.key,
    required this.selectedCountry,
    required this.selectedState,
    required this.selectedCity,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(selectedCountry),
        backgroundColor: kColorConstants.klElevatedGrdClr1,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Header Section
          const CountryHeader(),

          // Players List
          // Expanded(
          //   child: PlayersList(
          //     country: selectedCountry,
          //     state: selectedState,
          //     city: selectedCity,
          //   ),
          // ),

          // Bottom Navigation
          // const BottomNavBar(),
        ],
      ),
    );
  }
}