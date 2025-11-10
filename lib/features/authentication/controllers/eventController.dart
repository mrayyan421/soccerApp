// features/authentication/controllers/eventController.dart
import 'dart:io';
import 'package:b_t_b/common/widgets/loaders/basicLoaders.dart';
import 'package:b_t_b/features/personalization/controllers/userController.dart';
import 'package:file_picker/file_picker.dart';
import 'package:get/get.dart';

import '../../../data/repositories/userRepository/eventRepository.dart';
import '../models/registrationModels/eventModel.dart';

class EventController extends GetxController {
  final EventRepository repository = Get.put(EventRepository());

  // Reactive variables
  final RxString currentUserId = ''.obs;
  final RxString currentUserEmail = ''.obs;
  final RxString title = ''.obs;
  final Rx<DateTime> dateTime = DateTime.now().obs;
  final RxString location = ''.obs;
  final RxString selectedPlace = ''.obs;
  final RxString eventType = ''.obs;
  final RxString description = ''.obs;
  final RxList<File> attachments = <File>[].obs;
  final RxBool isLoading = false.obs;

  late Future<List<Event>> _eventsFuture;
  final userController=Get.put(UserController());


  // Initialize user info - call this from your screen
  void initializeUserInfo() {
    final user = userController.user.value;
    if (user.uid.isNotEmpty) {
      setUserInfo(user.uid, user.email ?? '');
    }
  }
  // Set user info
  void setUserInfo(String userId, String userEmail) {
    currentUserId.value = userId;
    currentUserEmail.value = userEmail;
  }

  // Update methods
  void updateTitle(String val) => title.value = val;
  void updateDateTime(DateTime val) => dateTime.value = val;
  void updateLocation(String val) => location.value = val;
  void updateEventType(String val) => eventType.value = val;
  void updateDescription(String val) => description.value = val;
  void updatePlace(String placeName) => selectedPlace.value = placeName;

  // File picker
  Future<void> pickFiles() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        allowMultiple: true,
        type: FileType.custom,
        allowedExtensions: [
          'jpg', 'jpeg', 'png', 'gif', // Images
          'mp4', 'mov', 'avi', // Videos
          'pdf', 'doc', 'docx', // Documents
          'mp3', 'wav' // Audio
        ],
      );

      if (result != null) {
        // Check total size
        final totalSize = result.files.fold<int>(0, (sum, file) => sum + (file.size ?? 0));
        if (totalSize > 500 * 1024 * 1024) {
          kLoaders.errorSnackBar(title: 'File Size Error', message: 'Total files size exceeds 500MB limit');
          return;
        }

        attachments.addAll(result.paths.map((path) => File(path!)).toList());
        kLoaders.successSnackBar(title: 'Success', message: '${result.files.length} file(s) selected');
      }
    } catch (e) {
      kLoaders.errorSnackBar(title: 'File Selection Error', message: 'Failed to select files: $e');
    }
  }

  // Create event
  Future<bool> createEvent() async {
    isLoading.value = true;

    try {
      // Validate required fields
      if (title.value.isEmpty) throw Exception('Event title is required');
      if (eventType.value.isEmpty) throw Exception('Event type is required');
      if (selectedPlace.value.isEmpty && location.value.isEmpty) throw Exception('Location is required');
      if (currentUserId.value.isEmpty) throw Exception('User not authenticated');

      // Create event model
      final newEvent = Event(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: title.value,
        description: description.value,
        dateTime: dateTime.value,
        location: selectedPlace.value.isNotEmpty ? selectedPlace.value : location.value,
        attachments: [],
        eventType: eventType.value,
        userId: currentUserId.value,
        userEmail: currentUserEmail.value,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        isActive: true,
      );

      // Create event in Firestore with attachments
      await repository.createEvent(newEvent, attachments);

      // SUCCESS: Show snackbar and clear form
      kLoaders.successSnackBar(title: 'Success!', message: 'Event posted successfully');
      clearForm();

      return true;
    } catch (e) {
      print('❌ Error in createEvent: $e');
      kLoaders.errorSnackBar(title: 'Event Creation Failed', message: e.toString());
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Clear form
  void clearForm() {
    title.value = '';
    dateTime.value = DateTime.now();
    location.value = '';
    selectedPlace.value = '';
    eventType.value = '';
    description.value = '';
    attachments.clear();
  }

  // Get user events
  Future<List<Event>> getUserEvents() async {
    // Ensure user info is set before fetching events
    if (currentUserId.value.isEmpty) {
      initializeUserInfo();
    }

    if (currentUserId.value.isEmpty) {
      print('❌ No user ID available for fetching events');
      return [];
    }

    print('🔍 Fetching events for user: ${currentUserId.value}');
    return await repository.getEventsByUser(currentUserId.value);
  }

  // In EventController - add this method
  Stream<List<Event>> getUserEventsStream() {
    if (currentUserId.value.isEmpty) {
      initializeUserInfo();
    }

    if (currentUserId.value.isEmpty) {
      return Stream.value([]);
    }

    return repository.getEventsByUserStream(currentUserId.value);
  }

  // Get all events
  Future<List<Event>> getAllEvents() async {
    return await repository.getAllEvents();
  }
}