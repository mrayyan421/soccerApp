import 'dart:convert';
import 'package:flutter/services.dart';

class LocationHelper {
  static List<dynamic>? _data;

  /// Load JSON data once
  static Future<void> init() async {
    if (_data == null) {
      final String response =
      await rootBundle.loadString('packages/country_state_city_picker/lib/assets/country_state_city.json');
      _data = json.decode(response);
    }
  }


  /// Get states for given country code (e.g., 'US')
  static List<String> getStates(String countryCode) {
    if (_data == null) return [];

    final country = _data!.firstWhere(
          (c) => c['iso2'] == countryCode,
      orElse: () => null,
    );

    if (country == null) return [];

    final states = country['states'] as List<dynamic>;
    return states.map((s) => s['name'] as String).toList();
  }

  /// Get cities of a given state
  static List<String> getCities(String countryCode, String stateName) {
    if (_data == null) return [];

    final country = _data!.firstWhere(
          (c) => c['iso2'] == countryCode,
      orElse: () => null,
    );
    if (country == null) return [];

    final states = country['states'] as List<dynamic>;
    final state = states.firstWhere(
          (s) => s['name'] == stateName,
      orElse: () => null,
    );

    if (state == null) return [];
    final cities = state['cities'] as List<dynamic>;
    return cities.map((c) => c['name'] as String).toList();
  }
}

class LocationService {
  static Future<List<String>> getStatesByCountry(String country) async {
    final String response =
    await rootBundle.loadString('packages/country_state_city_picker/lib/data/states.json');
    final data = json.decode(response) as List;

    // Filter by country name
    final states = data
        .where((item) => item['country_name'] == country)
        .map<String>((item) => item['name'] as String)
        .toList();

    return states;
  }
}


/*import 'package:geolocator/geolocator.dart';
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
}*/