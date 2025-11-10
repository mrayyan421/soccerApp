import 'package:b_t_b/utils/constants/colorConstants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:country_picker_plus/country_picker_plus.dart';
import '../../../../common/widgets/loaders/basicLoaders.dart';
import '../../../../features/personalization/controllers/addressController.dart';

class CountryPickerTile extends StatelessWidget {
  const CountryPickerTile({super.key});

  @override
  Widget build(BuildContext context) {
    final addressController = Get.put(AddressController());

    // Use SafeArea and SingleChildScrollView to prevent overflow
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Obx(() {
        final selectedCountry = addressController.selectedCountry.value;

        return Container(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              /// Country info
              Expanded(
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading:
                  const Icon(Icons.location_on, color: Colors.blueAccent),
                  title: const Text('Location'),
                  // subtitle can be added here if needed
                ),
              ),

              /// Country picker
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.of(context).size.width * 0.41,
                ),
                child: CountryPickerPlus(
                  isRequired: false,
                  hideFields: true,
                  countryHintText: "Tap to Select Country",
                  countrySearchHintText: "Search Country",
                  countryInitialValue:
                  selectedCountry.isNotEmpty ? selectedCountry : null,

                  // ✅ Bottom sheet styling
                  bottomSheetDecoration: CPPBSHDecoration(
                    closeColor: Colors.blueAccent,
                    itemDecoration: BoxDecoration(
                      color: Colors.blue,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    itemsPadding: const EdgeInsets.all(8),
                    itemsSpace: const EdgeInsets.symmetric(vertical: 4),
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(20),
                        topRight: Radius.circular(20),
                      ),
                    ),
                  ),

                  // ✅ Search field styling
                  searchDecoration: CPPSFDecoration(
                    height: 45,
                    padding: const EdgeInsets.symmetric(
                        vertical: 2, horizontal: 10),
                    filled: true,
                    hintStyle: Theme.of(context).textTheme.bodySmall!.copyWith(color: Colors.white,fontStyle: FontStyle.italic),
                    searchIconColor: Colors.blueAccent,
                    textStyle: Theme.of(context).textTheme.bodySmall,
                    innerColor: kColorConstants.klDateBgColor,
                    border: OutlineInputBorder(
                      borderSide: BorderSide.none,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),

                  // ✅ Field styling
                  decoration: CPPFDecoration(
                    textStyle: Theme.of(context)
                        .textTheme
                        .bodyMedium!
                        .copyWith(color: Colors.black),
                    labelStyle: Theme.of(context).textTheme.labelSmall,
                    hintStyle: Theme.of(context).textTheme.displaySmall,
                    margin: const EdgeInsets.symmetric(vertical: 10),
                    innerColor: Colors.grey.shade100,
                    filled: true,
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide:
                      const BorderSide(color: Colors.blueAccent),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(
                        color: Colors.blueAccent.withOpacity(0.2),
                      ),
                    ),
                  ),

                  // ✅ Callbacks
                  onCountrySelected: (value) {
                    addressController.updateUserCountry(value);
                    kLoaders.successSnackBar(
                      title: 'Country Selected',
                      message: '$value selected successfully',
                    );
                  },
                  onCountrySaved: (value) {
                    if (value != null) {
                      addressController.selectedCountry.value = value;
                    }
                  },
                  onStateSelected: (value) {
                    addressController.selectedState.value = value;
                  },
                  onStateSaved: (value) {
                    if (value != null) {
                      addressController.selectedState.value = value;
                    }
                  },
                  onCitySelected: (value) {
                    addressController.selectedCity.value = value;
                  },
                  onCitySaved: (value) {
                    if (value != null) {
                      addressController.selectedCity.value = value;
                    }
                  },
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}
