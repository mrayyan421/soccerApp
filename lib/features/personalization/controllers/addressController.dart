/*import 'package:get/get.dart';
import '../../../common/widgets/loaders/basicLoaders.dart';
import '../../../data/repositories/authenticationRepository/authenticationRepository.dart';
import '../../../data/repositories/userRepository/addressRepository.dart';
import '../models/addressModel.dart';

class AddressController extends GetxController {
  static AddressController get instance => Get.find();

  final AddressRepository _addressRepository = AddressRepository();
  final RxList<AddressModel> addresses = <AddressModel>[].obs;
  final Rx<AddressModel?> selectedAddress = Rx<AddressModel?>(null);
  Rx<AddressModel> user = AddressModel.empty().obs;
  final RxBool isLoading = true.obs;

  @override
  void onInit() {
    fetchAddresses();
    super.onInit();
  }

  /// Fetch all addresses for current user
  Future<void> fetchAddresses() async {
    try {
      isLoading(true);
      final userAddresses = await _addressRepository.getUserAddresses();
      addresses.assignAll(userAddresses);

      // Set default address if none is selected
      if (selectedAddress.value == null) {
        selectedAddress.value = userAddresses.firstWhereOrNull(
                (addr) => addr.isDefault
        ) ?? (userAddresses.isNotEmpty ? userAddresses.first : null);
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to load addresses: ${e.toString()}');
    } finally {
      isLoading(false);
    }
  }

  /// Add new address
  Future<void> addNewAddress(AddressModel newAddress) async {
    try {
      isLoading(true); // Show loading state
      final userId = AuthenticationRepository.instance.authUser?.uid;
      if (userId == null) throw 'User not authenticated';

      // Add the address
      await _addressRepository.addAddress(newAddress);

      // Refresh the addresses list
      await fetchAddresses();

      // Show success message
      Get.closeCurrentSnackbar(); // Close any existing snackbars
      kLoaders.successSnackBar(
        title: 'Success',
        message: 'Address added successfully',
      );
      Get.back();
    } catch (e) {
      Get.closeCurrentSnackbar(); // Close any existing snackbars
      kLoaders.errorSnackBar(
        title: 'Error',
        message: 'Failed to add address: ${e.toString()}',
      );
      rethrow;
    } finally {
      isLoading(false);
    }
  }

  /// Set default address
  Future<void> setDefaultAddress(String addressId) async {
    try {
      // Update local state first
      for (var address in addresses) {
        address.isDefault = address.id == addressId;
      }
      selectedAddress.value = addresses.firstWhere((addr) => addr.id == addressId);

      // Update in repository
      await _addressRepository.setDefaultAddress(addressId);

      // Show success message
      kLoaders.successSnackBar(
        title: 'Success',
        message: 'Default address updated successfully',
      );
    } catch (e) {
      // Revert changes if error occurs
      fetchAddresses();
      kLoaders.errorSnackBar(
        title: 'Error',
        message: 'Failed to set default address: ${e.toString()}',
      );
    }
  }

  /// Delete address - Fixed version
  Future<void> deleteAddress(String addressId) async {
    try {
      await _addressRepository.deleteAddress(addressId);
      await fetchAddresses(); // Refresh the list
      kLoaders.successSnackBar(
          title: 'Success',
          message: 'Address deleted successfully'
      );
    } catch (e) {
      kLoaders.errorSnackBar(title: 'Error', message: e.toString());
      rethrow;
    }
  }
}*/

import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../common/widgets/loaders/basicLoaders.dart';
import '../../../data/repositories/authenticationRepository/authenticationRepository.dart';
import '../../../data/repositories/userRepository/addressRepository.dart';
import '../models/addressModel.dart';

class AddressController extends GetxController {
  static AddressController get instance => Get.find();

  final AddressRepository _addressRepository = AddressRepository();
  final RxList<AddressModel> addresses = <AddressModel>[].obs;
  final Rx<AddressModel?> selectedAddress = Rx<AddressModel?>(null);
  final RxBool isLoading = true.obs;

  // Country-specific reactive variables
  final RxString selectedCountry = ''.obs;
  final RxString selectedCountryFlag = ''.obs;
  final RxString selectedCountryCode = ''.obs;
  final RxString selectedState = ''.obs;
  final RxString selectedCity = ''.obs;

  final _db=FirebaseFirestore.instance;

  @override
  void onInit() {
    fetchUserAddress();
    super.onInit();
  }


  /// Fetch user address info from Firestore and update observables
  Future<void> fetchUserAddress() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final doc = await _db.collection('Users').doc(uid).get();
    if (doc.exists) {
      final data = doc.data() ?? {};
      selectedCountry.value = data['country'] ?? '';
      selectedState.value = data['state'] ?? '';
      selectedCity.value = data['city'] ?? '';
    }
  }
  /// Save or update address in Firestore
  Future<void> saveUserAddress() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    await _db.collection('Users').doc(uid).update({
      'country': selectedCountry.value,
      'state': selectedState.value,
      'city': selectedCity.value,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Add new address with country support
  Future<void> addNewAddress(AddressModel newAddress) async {
    try {
      isLoading(true);
      await _addressRepository.addAddress(newAddress);
      await fetchUserAddress(); // Refresh the list

      // Update country selection if this is the default address
      if (newAddress.isDefault) {
        selectedCountry.value = newAddress.country;
        selectedState.value = newAddress.state;
        selectedCity.value = newAddress.city;
      }

      kLoaders.successSnackBar(
        title: 'Success',
        message: 'Address added successfully',
      );
    } catch (e) {
      kLoaders.errorSnackBar(
        title: 'Error',
        message: 'Failed to add address: ${e.toString()}',
      );
      rethrow;
    } finally {
      isLoading(false);
    }
  }

  /// Update country information for current user
  Future<void> updateUserCountry(String country, {String state = '', String city = ''}) async {
    try {
      isLoading(true);

      final userId = AuthenticationRepository.instance.authUser?.uid;
      if (userId == null) throw 'User not authenticated';

      // Get current default address or create a new one
      AddressModel addressToUpdate;

      if (selectedAddress.value != null) {
        // Update existing address without copyWith
        addressToUpdate = AddressModel(
          id: selectedAddress.value!.id,
          userId: selectedAddress.value!.userId,
          name: selectedAddress.value!.name,
          phoneNumber: selectedAddress.value!.phoneNumber,
          address: selectedAddress.value!.address,
          postalCode: selectedAddress.value!.postalCode,
          state: state,
          city: city,
          country: country,
          isDefault: selectedAddress.value!.isDefault,
          createdAt: selectedAddress.value!.createdAt,
        );
      } else {
        // Create a new address with country info
        final user = AuthenticationRepository.instance.authUser;
        addressToUpdate = AddressModel(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          userId: userId,
          name: user?.displayName ?? 'User',
          phoneNumber: user?.phoneNumber ?? '',
          address: '',
          postalCode: '',
          state: state,
          city: city,
          country: country,
          isDefault: true,
          createdAt: Timestamp.now(),
        );
      }

      // Save the updated address
      await _addressRepository.addAddress(addressToUpdate);

      // If this is a new address or the default, set it as default
      if (addressToUpdate.isDefault) {
        await _addressRepository.setDefaultAddress(addressToUpdate.id);
      }

      // Update reactive variables
      selectedCountry.value = country;
      selectedState.value = state;
      selectedCity.value = city;

      // Refresh addresses list
      await fetchUserAddress();

      kLoaders.successSnackBar(
        title: 'Success',
        message: 'Location updated successfully',
      );
    } catch (e) {
      kLoaders.errorSnackBar(
        title: 'Error',
        message: 'Failed to update location: ${e.toString()}',
      );
      rethrow;
    } finally {
      isLoading(false);
    }
  }

  /// Update specific address fields
  Future<void> updateAddressFields(String addressId, Map<String, dynamic> updates) async {
    try {
      final userId = AuthenticationRepository.instance.authUser?.uid;
      if (userId == null) throw 'User not authenticated';

      // Update in Firestore
      await _userAddressCollection(userId).doc(addressId).update(updates);

      // Refresh local data
      await fetchUserAddress();

      kLoaders.successSnackBar(
        title: 'Success',
        message: 'Address updated successfully',
      );
    } catch (e) {
      kLoaders.errorSnackBar(
        title: 'Error',
        message: 'Failed to update address: ${e.toString()}',
      );
      rethrow;
    }
  }

  /// Get user address collection reference
  CollectionReference<Map<String, dynamic>> _userAddressCollection(String userId) {
    return FirebaseFirestore.instance
        .collection('Users')
        .doc(userId)
        .collection('addresses');
  }

  /// Get current country
  String get currentCountry => selectedCountry.value;

  /// Get current state
  String get currentState => selectedState.value;

  /// Get current city
  String get currentCity => selectedCity.value;

  /// Set default address
  Future<void> setDefaultAddress(String addressId) async {
    try {
      await _addressRepository.setDefaultAddress(addressId);
      await fetchUserAddress(); // Refresh to update selectedAddress

      // Update country selection from the new default address
      if (selectedAddress.value != null) {
        selectedCountry.value = selectedAddress.value!.country;
        selectedState.value = selectedAddress.value!.state;
        selectedCity.value = selectedAddress.value!.city;
      }

      kLoaders.successSnackBar(
        title: 'Success',
        message: 'Default address updated successfully',
      );
    } catch (e) {
      await fetchUserAddress(); // Refresh on error
      kLoaders.errorSnackBar(
        title: 'Error',
        message: 'Failed to set default address: ${e.toString()}',
      );
    }
  }

  /// Delete address
  Future<void> deleteAddress(String addressId) async {
    try {
      await _addressRepository.deleteAddress(addressId);
      await fetchUserAddress();
      kLoaders.successSnackBar(
          title: 'Success',
          message: 'Address deleted successfully'
      );
    } catch (e) {
      kLoaders.errorSnackBar(title: 'Error', message: e.toString());
      rethrow;
    }
  }

  /// Check if user has country set
  bool get hasCountry => selectedCountry.value.isNotEmpty;

  /// Clear country selection
  void clearCountrySelection() {
    selectedCountry.value = '';
    selectedState.value = '';
    selectedCity.value = '';
  }

  /// Create a new address with country information
  AddressModel createAddressWithCountry({
    required String country,
    String state = '',
    String city = '',
    bool isDefault = false,
  }) {
    final userId = AuthenticationRepository.instance.authUser?.uid ?? '';
    final user = AuthenticationRepository.instance.authUser;

    return AddressModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: userId,
      name: user?.displayName ?? 'User',
      phoneNumber: user?.phoneNumber ?? '',
      address: '',
      postalCode: '',
      state: state,
      city: city,
      country: country,
      isDefault: isDefault,
      createdAt: Timestamp.now(),
    );
  }
}