import 'package:geolocator/geolocator.dart';
import 'package:flutter/material.dart';

/// Helper class for Geolocation API
class LocationHelper {
  /// Get the current position of the device
  static Future<Position> determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Check if location services are enabled
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      // Location services are not enabled, throw an exception
      throw Exception('Location services are disabled.');
    }

    // Check permissions
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        // Permissions are denied, throw an exception
        throw Exception('Location permissions are denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      // Permissions are denied forever, throw an exception
      throw Exception('Location permissions are permanently denied, cannot request.');
    }

    // Get the current position
    return await Geolocator.getCurrentPosition();
  }

  /// Get the current position and handle it in a StatefulWidget
  static Future<void> getCurrentPositionAndUpdateState(void Function(Position) onPositionUpdate) async {
    try {
      Position position = await determinePosition();
      onPositionUpdate(position);
      print('Current position: $position');
    } catch (e) {
      print('Error getting location: $e');
      // You might want to show an error message to the user here
    }
  }
}