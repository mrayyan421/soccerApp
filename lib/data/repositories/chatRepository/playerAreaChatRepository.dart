// features/players/repositories/player_repository.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

import '../../../features/authentication/models/userModels/userModel.dart';

class PlayerAreaChatRepository {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Stream users by country from their addresses
  Stream<List<UserModel>> getUsersByCountry(String country) {
    return _db
        .collectionGroup('addresses')
        .where('country', isEqualTo: country)
        .where('isDefault', isEqualTo: true)
        .snapshots()
        .asyncMap((snapshot) async {
      final users = <UserModel>[];

      for (final doc in snapshot.docs) {
        try {
          // Get the user document from the address reference
          final userDoc = await _db.collection('Users').doc(doc.data()['userId']).get();
          if (userDoc.exists) {
            final user = UserModel.fromJson(userDoc.data()!);
            users.add(user);
          }
        } catch (e) {
          print('Error fetching user: $e');
        }
      }

      return users;
    });
  }

  // One-time fetch users by country
  Future<List<UserModel>> fetchUsersByCountry(String country) async {
    try {
      final addressesSnapshot = await _db
          .collectionGroup('addresses')
          .where('country', isEqualTo: country)
          .where('isDefault', isEqualTo: true)
          .get();

      final users = <UserModel>[];

      for (final doc in addressesSnapshot.docs) {
        final userDoc = await _db.collection('Users').doc(doc.data()['userId']).get();
        if (userDoc.exists) {
          final user = UserModel.fromJson(userDoc.data()!);
          users.add(user);
        }
      }

      return users;
    } catch (e) {
      throw Exception('Failed to fetch users by country: $e');
    }
  }

  // Alternative: Get users who have addresses with the specified country
  Stream<List<UserModel>> streamUsersByCountry(String country) {
    return _db
        .collection('Users')
        .snapshots()
        .asyncMap((snapshot) async {
      final users = <UserModel>[];

      for (final userDoc in snapshot.docs) {
        try {
          // Check if user has an address with the specified country
          final addressSnapshot = await _db
              .collection('Users')
              .doc(userDoc.id)
              .collection('addresses')
              .where('country', isEqualTo: country)
              .where('isDefault', isEqualTo: true)
              .limit(1)
              .get();

          if (addressSnapshot.docs.isNotEmpty) {
            final user = UserModel.fromJson(userDoc.data()!);
            users.add(user);
          }
        } catch (e) {
          print('Error checking user address: $e');
        }
      }

      return users;
    });
  }
}