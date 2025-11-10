import 'package:b_t_b/common/styles/styledElevatedButton.dart';
import 'package:b_t_b/common/widgets/loaders/basicLoaders.dart';
import 'package:b_t_b/features/personalization/controllers/addressController.dart';
import 'package:b_t_b/features/personalization/controllers/userController.dart';
import 'package:b_t_b/utils/constants/colorConstants.dart';
import 'package:b_t_b/utils/constants/size.dart';
import 'package:b_t_b/utils/device/deviceComponents.dart';
import 'package:country_picker_plus/country_picker_plus.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../features/news/screens/mainDisplay/footballerListAreaChat.dart';
import 'areaHeader.dart';

class ArealandingScreen extends StatelessWidget {
  ArealandingScreen({super.key});
  final addressCtrl = Get.put(AddressController());

  @override
  Widget build(BuildContext context) {
    var fieldDecoration = CPPFDecoration(
      textStyle: Theme.of(context).textTheme.bodyLarge,
      labelStyle: Theme.of(context).textTheme.labelSmall,
      hintStyle: Theme.of(context).textTheme.displaySmall,
      margin: const EdgeInsets.symmetric(vertical: 10),
      innerColor: kColorConstants.klAntiqueWhiteColor,
      filled: true,
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide(color: kColorConstants.klElevatedGrdClr1),
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: kColorConstants.klElevatedGrdClr2.withOpacity(0.2)),
      ),
    );

    final bottomSheetDecoration = CPPBSHDecoration(
      closeColor: kColorConstants.klElevatedGrdClr1,
      itemDecoration: BoxDecoration(
        color: Color.fromARGB(224, 32, 21, 129),
        borderRadius: BorderRadius.circular(8),
      ),
      itemsPadding: const EdgeInsets.all(8),
      itemsSpace: const EdgeInsets.symmetric(vertical: 4),
      itemTextStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
      shape: RoundedRectangleBorder(
        side: BorderSide(color: Colors.grey.withOpacity(0.1)),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
    );

    final searchDecoration = CPPSFDecoration(
      height: 45,
      padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 10),
      filled: true,
      margin: const EdgeInsets.symmetric(vertical: 8),
      hintStyle: Theme.of(context).textTheme.bodySmall,
      searchIconColor: Colors.white,
      textStyle: Theme.of(context).textTheme.bodySmall,
      innerColor: kColorConstants.klAntiqueWhiteColor,
      border: OutlineInputBorder(
        borderSide: BorderSide.none,
        borderRadius: BorderRadius.circular(10),
      ),
    );

    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          children: [
            CurvyHeader(),

            Padding(
              padding: const EdgeInsets.all(kSizes.largePadding),
              child: CountryPickerPlus(
                isRequired: true,
                countryLabel: 'Country',
                stateLabel: 'State',
                cityLabel: 'City',
                countryHintText: "Select your Country",
                countrySearchHintText: "Search Country",
                bottomSheetDecoration: bottomSheetDecoration,
                decoration: fieldDecoration,
                searchDecoration: searchDecoration,

                // Missing methods added below:
                onCountrySelected: (value) {
                  addressCtrl.selectedCountry.value = value;
                  print('Selected Country: $value');
                },
                onCountrySaved: (value) {
                  if (value != null) {
                    addressCtrl.selectedCountry.value = value;
                    print('Saved Country: $value');
                  }
                },
                onStateSelected: (value) {
                  addressCtrl.selectedState.value = value;
                  print('Selected State: $value');
                },
                onStateSaved: (value) {
                  if (value != null) {
                    addressCtrl.selectedState.value = value;
                    print('Saved State: $value');
                  }
                },
                onCitySelected: (value) {
                  addressCtrl.selectedCity.value = value;
                  print('Selected City: $value');
                },
                onCitySaved: (value) {
                  if (value != null) {
                    addressCtrl.selectedCity.value = value;
                    print('Saved City: $value');
                  }
                },
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
              child: StyledElevatedButton(
                gradientClr1: kColorConstants.klElevatedGrdClr1,
                gradientClr2: kColorConstants.klElevatedGrdClr2,
                btnText: 'Get Started',
// In the Get Started button onPressed in AreaLandingScreen
                onPressed: () {
                  final user = UserController.instance.user.value.firstName;

                  // Validate if country is selected
                  if (addressCtrl.selectedCountry.value.isEmpty) {
                    kLoaders.errorSnackBar(
                        title: 'Missing fields',
                        message: 'Please select a country...'
                    );
                    return;
                  }

                  // Navigate to Players List Screen
                  Get.to(
                        () => PlayersListScreen(user: UserController.instance.user.value,),
                    arguments: addressCtrl.selectedCountry.value,
                    transition: Transition.rightToLeft,
                  );

                  kLoaders.successSnackBar(
                      title: 'Success',
                      message: 'Showing players from ${addressCtrl.selectedCountry.value}'
                  );
                },
            ),),
          ],
        ),
      ),
    );
  }
}