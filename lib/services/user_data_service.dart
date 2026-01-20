import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/cart_item.dart';
import '../models/coffee_customization.dart';
import '../utils/firebase_helper.dart';

import 'package:flutter/foundation.dart';

class UserDataService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Favorites
  Future<void> addToFavorites(String userId, String coffeeId) async {
    if (!FirebaseHelper.isInitialized || userId.isEmpty) {
      throw Exception('Firebase not initialized or invalid user ID');
    }
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('favorites')
          .doc(coffeeId)
          .set({
        'coffeeId': coffeeId,
        'addedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('Error adding to favorites: $e');
      rethrow;
    }
  }

  Future<void> removeFromFavorites(String userId, String coffeeId) async {
    if (!FirebaseHelper.isInitialized || userId.isEmpty) {
      throw Exception('Firebase not initialized or invalid user ID');
    }
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('favorites')
          .doc(coffeeId)
          .delete();
    } catch (e) {
      debugPrint('Error removing from favorites: $e');
      rethrow;
    }
  }

  Stream<List<String>> getFavorites(String userId) {
    if (!FirebaseHelper.isInitialized || userId.isEmpty) {
      return Stream.value([]);
    }
    try {
      return _firestore
          .collection('users')
          .doc(userId)
          .collection('favorites')
          .snapshots()
          .map((snapshot) => snapshot.docs
              .map((doc) => doc.data()['coffeeId'] as String? ?? doc.id)
              .toList());
    } catch (e) {
      debugPrint('Error getting favorites: $e');
      return Stream.value([]);
    }
  }

  // Cart
  Future<void> addToCart(String userId, CartItem item) async {
    if (!FirebaseHelper.isInitialized || userId.isEmpty) {
      throw Exception('Firebase not initialized or invalid user ID');
    }
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('cart')
          .doc(item.id)
          .set(item.toMap());
    } catch (e) {
      debugPrint('Error adding to cart: $e');
      rethrow;
    }
  }

  Future<void> removeFromCart(String userId, String itemId) async {
    if (!FirebaseHelper.isInitialized || userId.isEmpty) {
      throw Exception('Firebase not initialized or invalid user ID');
    }
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('cart')
          .doc(itemId)
          .delete();
    } catch (e) {
      debugPrint('Error removing from cart: $e');
      rethrow;
    }
  }

  Future<void> updateCartItemQuantity(
      String userId, String itemId, int quantity) async {
    if (!FirebaseHelper.isInitialized || userId.isEmpty) {
      throw Exception('Firebase not initialized or invalid user ID');
    }
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('cart')
          .doc(itemId)
          .update({'quantity': quantity});
    } on FirebaseException catch (e) {
      if (e.code == 'not-found') {
        await _firestore
            .collection('users')
            .doc(userId)
            .collection('cart')
            .doc(itemId)
            .set({'quantity': quantity}, SetOptions(merge: true));
        return;
      }
      rethrow;
    } catch (e) {
      debugPrint('Error updating cart item: $e');
      rethrow;
    }
  }

  Stream<List<CartItem>> getCartItems(String userId) {
    if (!FirebaseHelper.isInitialized || userId.isEmpty) {
      return Stream.value([]);
    }
    try {
      return _firestore
          .collection('users')
          .doc(userId)
          .collection('cart')
          .snapshots()
          .map((snapshot) => snapshot.docs
              .map((doc) => CartItem.fromMap(doc.data()))
              .toList());
    } catch (e) {
      debugPrint('Error getting cart items: $e');
      return Stream.value([]);
    }
  }

  // Customizations
  Future<void> saveCustomization(
      String userId, String coffeeId, CoffeeCustomization customization) async {
    if (!FirebaseHelper.isInitialized || userId.isEmpty) {
      throw Exception('Firebase not initialized or invalid user ID');
    }
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('customizations')
          .doc(coffeeId)
          .set(customization.toMap());
    } catch (e) {
      debugPrint('Error saving customization: $e');
      rethrow;
    }
  }

  Future<CoffeeCustomization?> getCustomization(
      String userId, String coffeeId) async {
    if (!FirebaseHelper.isInitialized || userId.isEmpty) return null;
    try {
      final doc = await _firestore
          .collection('users')
          .doc(userId)
          .collection('customizations')
          .doc(coffeeId)
          .get();
      if (doc.exists) {
        return CoffeeCustomization.fromMap(doc.data()!);
      }
      return null;
    } catch (e) {
      debugPrint('Error getting customization: $e');
      return null;
    }
  }
}

