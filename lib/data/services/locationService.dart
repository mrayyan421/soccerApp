// services/location_service.dart
import 'package:geocoding/geocoding.dart';
import 'package:get/get.dart';

class LocationService extends GetxService {

  Future<String?> getCountryFromCoordinates(double latitude, double longitude) async {
    try {
      final List<Placemark> placemarks = await placemarkFromCoordinates(latitude, longitude);

      if (placemarks.isNotEmpty) {
        final Placemark placemark = placemarks.first;
        return placemark.country;
      }
      return null;
    } catch (e) {
      print('Error getting country from coordinates: $e');
      return null;
    }
  }

  Future<String?> getRegionFromCoordinates(double latitude, double longitude) async {
    try {
      final List<Placemark> placemarks = await placemarkFromCoordinates(latitude, longitude);

      if (placemarks.isNotEmpty) {
        final Placemark placemark = placemarks.first;
        return placemark.administrativeArea ?? placemark.locality;
      }
      return null;
    } catch (e) {
      print('Error getting region from coordinates: $e');
      return null;
    }
  }

  Future<Map<String, String?>> getLocationDetails(double latitude, double longitude) async {
    try {
      final List<Placemark> placemarks = await placemarkFromCoordinates(latitude, longitude);

      if (placemarks.isNotEmpty) {
        final Placemark placemark = placemarks.first;
        return {
          'country': placemark.country,
          'region': placemark.administrativeArea,
          'city': placemark.locality,
          'address': placemark.street,
        };
      }
      return {};
    } catch (e) {
      print('Error getting location details: $e');
      return {};
    }
  }
}