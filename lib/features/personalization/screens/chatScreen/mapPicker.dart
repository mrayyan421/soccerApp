import 'package:b_t_b/common/widgets/customizedShapes/appBar.dart';
import 'package:b_t_b/features/personalization/controllers/chatController/newsFeedControllers/postController.dart';
import 'package:b_t_b/features/personalization/controllers/userController.dart';
import 'package:b_t_b/utils/constants/colorConstants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_osm_plugin/flutter_osm_plugin.dart';
import 'package:get/get.dart';
import 'package:geocoding/geocoding.dart';

class MapPickerPageChat extends StatelessWidget {
  final _postController = Get.put(PostController());
  GeoPoint? _selectedPoint;

  final MapController mapController = MapController.customLayer(
    initPosition: GeoPoint(latitude: 20.0, longitude: 0),
    areaLimit: BoundingBox.world(),
    customTile: CustomTile(
      sourceName: "cartodb",
      tileExtension: ".png",
      minZoomLevel: 3,
      maxZoomLevel: 19,
      urlsServers: [
        TileURLs(
          url: "https://server.arcgisonline.com/ArcGIS/rest/services/World_Street_Map/MapServer/tile/{z}/{y}/{x}",
        )
      ],
      tileSize: 256,
    ),
  );

  MapPickerPageChat({super.key});

  Future<void> _handleSelectedPoint(GeoPoint point) async {
    try {
      _selectedPoint = point; // Store the selected point

      await mapController.removeMarkers([]);
      await mapController.addMarker(
        point,
        markerIcon: const MarkerIcon(
          icon: Icon(Icons.location_on, color: Colors.red, size: 48),
        ),
      );

      await setLocaleIdentifier("en");
      final placemarks = await placemarkFromCoordinates(point.latitude, point.longitude);

      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        final country = place.country;

        if (country != null && country.isNotEmpty) {
          final userId = UserController.instance.user.value.uid;
          await _postController.updateSelectedCountry(country, userId);
          Get.snackbar("Location Selected", "Country: $country");
        } else {
          Get.snackbar("Error", "Could not determine country from location.");
        }
      } else {
        Get.snackbar("Error", "Could not fetch location details.");
      }
    } catch (e) {
      Get.snackbar("Error", "Failed to fetch address: $e");
    }
  }

  Future<void> _confirmSelection() async {
    if (_selectedPoint != null) {
      // Use the already selected point (from tap)
      await _handleSelectedPoint(_selectedPoint!);
    } else {
      // If no point was selected via tap, use center of map
      GeoPoint p = await mapController.centerMap;
      await _handleSelectedPoint(p);
    }
    Get.back(); // Navigate back after selection
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppbar(
        gradientClr1: kColorConstants.klElevatedGrdClr1,
        gradientClr2: kColorConstants.klElevatedGrdClr2,
        isHome: false,
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              onLongPress: () async {
                // Get the current map center when long pressed
                GeoPoint center = await mapController.centerMap;
                await _handleSelectedPoint(center);
              },
              child: OSMFlutter(
                controller: mapController,
                osmOption: OSMOption(
                  userTrackingOption: const UserTrackingOption(
                    enableTracking: true,
                    unFollowUser: false,
                  ),
                  zoomOption: const ZoomOption(
                    initZoom: 8,
                    minZoomLevel: 3,
                    maxZoomLevel: 19,
                    stepZoom: 1.0,
                  ),
                  userLocationMarker: UserLocationMaker(
                    personMarker: const MarkerIcon(
                      icon: Icon(
                        Icons.location_history_rounded,
                        color: Colors.red,
                        size: 48,
                      ),
                    ),
                    directionArrowMarker: const MarkerIcon(
                      icon: Icon(
                        Icons.double_arrow,
                        size: 48,
                      ),
                    ),
                  ),
                ),
                onGeoPointClicked: (GeoPoint point) async {
                  await _handleSelectedPoint(point);
                },
              ),
            ),
          ),
          Positioned(
            bottom: 20,
            left: 20,
            right: 20,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueAccent,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed:(){ _confirmSelection;
                Get.back();},
              child: const Text(
                "Select this place",
                style: TextStyle(color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}