import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../models/registrationModels/interestModel.dart';

class InterestController extends GetxController {
  var interests = <Interest>[
    Interest(name: "Soccer"),
    Interest(name: "Photography"),
    Interest(name: "Traveling"),
    Interest(name: "Music"),
  ].obs;

  var goals = ''.obs;
  var aspirations = ''.obs;
  var location = ''.obs;
  var userImage = Rx<File?>(null);   // for profile image
  var userPoster = Rx<File?>(null);  // for poster upload
  var userPosterType = ''.obs;
  var userPosterName = ''.obs;

  void toggleInterest(Interest interest) {
    interest.isSelected = !interest.isSelected;
    interests.refresh();
  }

  void addInterest(String name) {
    if (name.trim().isEmpty) return;
    interests.add(Interest(name: name));
  }

  List<String> getSelectedInterests() {
    return interests.where((i) => i.isSelected).map((i) => i.name).toList();
  }

  void updateGoals(String text) => goals.value = text;
  void updateAspirations(String text) => aspirations.value = text;

  /// 🌍 Get user location using Geolocator
  Future<void> fetchCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Test if location services are enabled.
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      Get.snackbar("Error", "Location services are disabled.");
      return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        Get.snackbar("Error", "Location permission denied.");
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      Get.snackbar("Error", "Location permissions are permanently denied.");
      return;
    }

    Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);

    location.value = "${position.latitude}, ${position.longitude}";
  }

  /// Pick image from gallery
  Future<void> pickUserImage() async {
    final pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      userImage.value = File(pickedFile.path);
    }
  }

  /// Pick poster file (image or video), max size 500MB
  Future<void> pickUserPoster() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: [
          'jpg',
          'jpeg',
          'png',
          'mp4',
          'mov',
          'tiff',
          'gif',
          'bmp',
          'pdf'
        ],
      );

      if (result != null && result.files.single.path != null) {
        final file = File(result.files.single.path!);

        // Check file size (max 500 MB)
        final fileSizeInBytes = await file.length();
        const maxSizeInBytes = 500 * 1024 * 1024; // 500 MB

        if (fileSizeInBytes <= maxSizeInBytes) {
          userPoster.value = file;
          userPosterName.value = result.files.single.name; // store file name

          // Detect file type for rendering in UI
          final ext = result.files.single.extension?.toLowerCase();
          if (["jpg", "jpeg", "png", "tiff", "gif", "bmp"].contains(ext)) {
            userPosterType.value = "image";
          } else if (["mp4", "mov"].contains(ext)) {
            userPosterType.value = "video";
          } else if (ext == "pdf") {
            userPosterType.value = "pdf";
          } else {
            userPosterType.value = "other";
          }
        } else {
          Get.snackbar("Error", "File size must be less than 500 MB.");
        }
      }

    } catch (e) {
      Get.snackbar("Error", "Failed to pick file: $e");
    }
  }
}
