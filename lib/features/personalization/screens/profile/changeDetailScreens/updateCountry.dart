import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:country_picker_plus/country_picker_plus.dart';

import '../../../../../common/widgets/loaders/basicLoaders.dart';
import '../../../controllers/addressController.dart';

class CountrySelectionScreen extends StatelessWidget {
  CountrySelectionScreen({Key? key}) : super(key: key);

  final AddressController addressCtrl = Get.find();
  final _formKey = GlobalKey<FormState>();

  final RxString selectedCountry = ''.obs;
  final RxString selectedState = ''.obs;
  final RxString selectedCity = ''.obs;

  @override
  Widget build(BuildContext context) {
    // Pre-fill with existing values
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (selectedCountry.isEmpty && addressCtrl.selectedCountry.value.isNotEmpty) {
        selectedCountry.value = addressCtrl.selectedCountry.value;
        selectedState.value = addressCtrl.selectedState.value;
        selectedCity.value = addressCtrl.selectedCity.value;
      }
    });

    // 🎨 Styling
    var fieldDecoration = CPPFDecoration(
      labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
      hintStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w400),
      margin: const EdgeInsets.symmetric(vertical: 10),
      filled: true,
      innerColor: Colors.blue.withOpacity(0.05),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Colors.blue),
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: Colors.grey),
      ),
    );

    final bottomSheetDecoration = CPPBSHDecoration(
      closeColor: Colors.blue,
      itemDecoration: BoxDecoration(
        color: Colors.grey.withOpacity(0.05),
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
      hintStyle: const TextStyle(color: Colors.white),
      searchIconColor: Colors.white,
      textStyle: const TextStyle(color: Colors.white, fontSize: 12),
      innerColor: Colors.blue,
      border: OutlineInputBorder(
        borderSide: BorderSide.none,
        borderRadius: BorderRadius.circular(10),
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Area'),
        leading: GestureDetector(
          child: const ImageIcon(AssetImage('assets/icons/leftArrow.png')),
          onTap: () => Get.back(),
        ),
      ),
      body: Form(
        key: _formKey,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              /// Country, State, City Picker
              CountryPickerPlus(
                isRequired: true,
                countryLabel: "Country",
                stateLabel: "State",
                cityLabel: "City",
                countryHintText: "Tap to Select Country",
                stateHintText: "Tap to Select State",
                cityHintText: "Tap to Select City",
                countrySearchHintText: "Search Country",
                bottomSheetDecoration: bottomSheetDecoration,
                decoration: fieldDecoration,
                searchDecoration: searchDecoration,
                onCountrySelected: (value) {
                  selectedCountry.value = value;
                },
                onStateSelected: (value) {
                  selectedState.value = value;
                },
                onCitySelected: (value) {
                  selectedCity.value = value;
                },
                onCountrySaved: (value) {
                  if (value != null) selectedCountry.value = value;
                },
                onStateSaved: (value) {
                  if (value != null) selectedState.value = value;
                },
                onCitySaved: (value) {
                  if (value != null) selectedCity.value = value;
                },
              ),

              const SizedBox(height: 20),

              /// Save Button
              Obx(
                    () => ElevatedButton(
                  onPressed: selectedCountry.isNotEmpty ? _saveLocation : null,
                  child: const Text('Save Location'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _saveLocation() async {
    try {
      await addressCtrl.updateUserCountry(
        selectedCountry.value,
        state: selectedState.value,
        city: selectedCity.value,
      );
      Get.back();
    } catch (e) {
      kLoaders.errorSnackBar(
        title: 'Error',
        message: 'Failed to save location: $e',
      );
    }
  }
}
