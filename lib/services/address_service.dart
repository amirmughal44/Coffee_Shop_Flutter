import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/address.dart';
import '../utils/firebase_helper.dart';

class AddressService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Save address
  Future<void> saveAddress(String userId, Address address) async {
    if (!FirebaseHelper.isInitialized || userId.isEmpty) {
      throw Exception('Firebase not initialized or invalid user ID');
    }

    try {
      // If this is set as default, unset other defaults
      if (address.isDefault) {
        final addresses = await _firestore
            .collection('users')
            .doc(userId)
            .collection('addresses')
            .where('isDefault', isEqualTo: true)
            .get();

        for (var doc in addresses.docs) {
          await doc.reference.update({'isDefault': false});
        }
      }

      await _firestore
          .collection('users')
          .doc(userId)
          .collection('addresses')
          .doc(address.id)
          .set(address.toMap());
    } catch (e) {
      throw Exception('Failed to save address: $e');
    }
  }

  // Get all addresses
  Stream<List<Address>> getAddresses(String userId) {
    if (!FirebaseHelper.isInitialized || userId.isEmpty) {
      return Stream.value([]);
    }

    try {
      return _firestore
          .collection('users')
          .doc(userId)
          .collection('addresses')
          .orderBy('isDefault', descending: true)
          .snapshots()
          .map((snapshot) => snapshot.docs
              .map((doc) => Address.fromMap(doc.data()))
              .toList());
    } catch (e) {
      return Stream.value([]);
    }
  }

  // Delete address
  Future<void> deleteAddress(String userId, String addressId) async {
    if (!FirebaseHelper.isInitialized || userId.isEmpty) return;

    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('addresses')
          .doc(addressId)
          .delete();
    } catch (e) {
      throw Exception('Failed to delete address: $e');
    }
  }
}

