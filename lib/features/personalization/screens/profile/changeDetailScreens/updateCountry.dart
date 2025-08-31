import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:country_state_city_picker/country_state_city_picker.dart';

import '../../../../../common/widgets/loaders/basicLoaders.dart';
import '../../../controllers/addressController.dart';

class CountrySelectionScreen extends StatelessWidget {
  CountrySelectionScreen({Key? key}) : super(key: key);

  final AddressController addressCtrl = Get.find();
  final RxString selectedCountry = ''.obs;
  final RxString selectedState = ''.obs;
  final RxString selectedCity = ''.obs;

  @override
  Widget build(BuildContext context) {
    // Initialize with current values
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (selectedCountry.isEmpty && addressCtrl.selectedCountry.value.isNotEmpty) {
        selectedCountry.value = addressCtrl.selectedCountry.value;
        selectedState.value = addressCtrl.selectedState.value;
        selectedCity.value = addressCtrl.selectedCity.value;
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Area'),
        leading: GestureDetector(
          child: const ImageIcon(AssetImage('assets/icons/leftArrow.png')),
          onTap: () => Get.back(),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Country, State, City Picker
            SelectState(
              onCountryChanged: (value) {
                selectedCountry.value = value;
              },
              onStateChanged: (value) {
                selectedState.value = value;
              },
              onCityChanged: (value) {
                selectedCity.value = value;
              },
            ),

            const SizedBox(height: 20),

            // Save Button
            Obx(() => ElevatedButton(
              onPressed: selectedCountry.isNotEmpty ? _saveLocation : null,
              child: const Text('Save Location'),
            )),
          ],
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