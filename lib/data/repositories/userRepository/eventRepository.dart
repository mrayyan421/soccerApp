// data/repositories/userRepository/eventRepository.dart
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:get/get.dart';

import '../../../features/authentication/models/registrationModels/eventModel.dart';

class EventRepository extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // Upload files to Firebase Storage and return download URLs
  Future<List<String>> uploadAttachments(List<File> files, String eventId) async {
    final List<String> downloadUrls = [];

    for (int i = 0; i < files.length; i++) {
      try {
        final file = files[i];
        final fileExtension = file.path.split('.').last;
        final fileName = 'event_${eventId}_${DateTime.now().millisecondsSinceEpoch}_$i.$fileExtension';

        // Check file size (500MB limit)
        final fileSize = await file.length();
        if (fileSize > 500 * 1024 * 1024) {
          throw Exception('File ${file.path} exceeds 500MB limit');
        }

        // Upload to Firebase Storage
        final Reference storageRef = _storage.ref().child('Events/$eventId/$fileName');
        final UploadTask uploadTask = storageRef.putFile(file);
        final TaskSnapshot snapshot = await uploadTask;
        final String downloadUrl = await snapshot.ref.getDownloadURL();

        downloadUrls.add(downloadUrl);
        print('✅ File uploaded: $downloadUrl');
      } catch (e) {
        print('❌ Error uploading file ${files[i].path}: $e');
        rethrow;
      }
    }

    return downloadUrls;
  }

  // Create event in Firestore
  Future<void> createEvent(Event event, List<File> attachments) async {
    try {
      List<String> attachmentUrls = [];

      // Upload attachments if any
      if (attachments.isNotEmpty) {
        attachmentUrls = await uploadAttachments(attachments, event.id);
      }

      // Create event with attachment URLs
      final eventWithUrls = Event(
        id: event.id,
        title: event.title,
        description: event.description,
        dateTime: event.dateTime,
        location: event.location,
        attachments: attachmentUrls,
        eventType: event.eventType,
        userId: event.userId,
        userEmail: event.userEmail,
        createdAt: event.createdAt,
        updatedAt: event.updatedAt,
        isActive: event.isActive,
      );

      // Save to Firestore (Events collection will be created automatically)
      await _firestore
          .collection('Events')
          .doc(event.id)
          .set(eventWithUrls.toMap());

      print('✅ Event created successfully in Firestore: ${event.id}');
    } catch (e) {
      print('❌ Error creating event: $e');
      rethrow;
    }
  }

  // Get all events
  Future<List<Event>> getAllEvents() async {
    try {
      print('🔍 Fetching all events');

      final querySnapshot = await _firestore
          .collection('Events')
          .where('isActive', isEqualTo: true)
          .orderBy('createdAt', descending: true)
          .get();

      print('📄 Found ${querySnapshot.docs.length} total events');

      List<Event> events = [];
      for (var doc in querySnapshot.docs) {
        try {
          print('📋 Raw document data for ${doc.id}: ${doc.data()}');
          final event = Event.fromMap(doc.data());
          events.add(event);
        } catch (e) {
          print('❌ Error parsing document ${doc.id}: $e');
          print('📊 Document data: ${doc.data()}');

          // Debug each field type
          final data = doc.data();
          data.forEach((key, value) {
            print('🔍 Field "$key": type ${value.runtimeType}, value: $value');
          });

          rethrow; // Remove this line if you want to skip problematic events
        }
      }

      return events;
    } catch (e) {
      print('❌ Error getting all events: $e');
      throw e;
    }
  }


  // Get events by user
  // In EventRepository - getEventsByUser method
  Future<List<Event>> getEventsByUser(String userId) async {
    try {
      print('🔍 getEventsByUser called with userId: "$userId"');
      print('🔍 Expected userId in Firestore: "FsDSZvcwJXeMpFvAWpExTXwmjq82"');
      print('🔍 Are they equal? ${userId == "FsDSZvcwJXeMpFvAWpExTXwmjq82"}');

      final querySnapshot = await _firestore
          .collection('Events')
          .where('userId', isEqualTo: userId)
          .where('isActive', isEqualTo: true)
          .orderBy('createdAt', descending: true)
          .get();

      print('📄 Query found ${querySnapshot.docs.length} documents');

      if (querySnapshot.docs.isEmpty) {
        print('❌ No documents found with userId: "$userId"');
        print('🔄 Let me check what documents exist...');

        // Get all documents to see what's in the collection
        final allDocs = await _firestore.collection('Events').get();
        print('📊 Total documents in Events collection: ${allDocs.docs.length}');

        for (var doc in allDocs.docs) {
          final data = doc.data();
          print('📋 Document ID: ${doc.id}');
          print('📋 userId in document: "${data['userId']}"');
          print('📋 Title: "${data['title']}"');
          print('---');
        }
      }

      final events = querySnapshot.docs.map((doc) {
        print('✅ Successfully parsing event: ${doc.data()['title']}');
        return Event.fromMap(doc.data());
      }).toList();

      return events;
    } catch (e) {
      print('❌ Error in getEventsByUser: $e');
      print('📞 Stack trace: ${e.toString()}');
      rethrow;
    }
  }
// In EventRepository - add this method
  Stream<List<Event>> getEventsByUserStream(String userId) {
    try {
      return _firestore
          .collection('Events')
          .where('userId', isEqualTo: userId)
          .snapshots()
          .map((querySnapshot) {
        final events = querySnapshot.docs
            .map((doc) => Event.fromMap(doc.data()))
            .where((event) => event.isActive) // Filter active events in code
            .toList();

        // Sort manually
        events.sort((a, b) => b.createdAt.compareTo(a.createdAt));

        return events;
      });
    } catch (e) {
      print('❌ Error in getEventsByUserStream: $e');
      return Stream.error(e);
    }
  }
  // Update event
  Future<void> updateEvent(Event event) async {
    try {
      await _firestore
          .collection('Events')
          .doc(event.id)
          .update(event.toMap());
    } catch (e) {
      print('❌ Error updating event: $e');
      throw e;
    }
  }

  // Delete event (soft delete)
  Future<void> deleteEvent(String eventId) async {
    try {
      await _firestore
          .collection('Events')
          .doc(eventId)
          .update({
        'isActive': false,
        'updatedAt': DateTime.now().millisecondsSinceEpoch,
      });
    } catch (e) {
      print('❌ Error deleting event: $e');
      throw e;
    }
  }
}