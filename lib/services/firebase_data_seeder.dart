import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:convert';
import 'package:flutter/services.dart';

/// Service to seed Firebase Firestore with complete mock data
/// Firebase stores ALL data (products, categories, orders, users, etc.)
/// Supabase is used ONLY for image storage
class FirebaseDataSeeder {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Main method to seed all data including products and categories
  /// Call this once from your app to populate Firebase with complete mock data
  static Future<void> seedAllData() async {
    try {
      print('🌱 Starting complete Firebase data seeding...');
      print('📦 Firebase: ALL data (products, categories, orders, users)');
      print('🖼️  Supabase: Image storage only');

      // Load complete JSON file
      final String jsonString =
          await rootBundle.loadString('firebase_complete_mock_data.json');
      final Map<String, dynamic> mockData = json.decode(jsonString);

      // Seed all collections
      await _seedCategories(mockData['categories'] as Map<String, dynamic>);
      await _seedProducts(mockData['products'] as Map<String, dynamic>);
      await _seedBanners(mockData['banners'] as Map<String, dynamic>);
      await _seedUsers(mockData['users'] as Map<String, dynamic>);
      await _seedOrders(mockData['orders'] as Map<String, dynamic>);
      await _seedFavorites(mockData['favorites'] as Map<String, dynamic>);
      await _seedCart(mockData['cart'] as Map<String, dynamic>);
      await _seedReviews(mockData['reviews'] as Map<String, dynamic>);

      print('✅ Firebase data seeded successfully!');
      print('📊 Summary:');
      print('   - Categories: ${mockData['categories'].length}');
      print('   - Products: ${mockData['products'].length}');
      print('   - Banners: ${mockData['banners'].length}');
      print('   - Users: ${mockData['users'].length}');
      print('   - Orders: ${mockData['orders'].length}');
      print('   - Favorites: ${mockData['favorites'].length}');
      print('   - Cart items: ${mockData['cart'].length}');
      print('   - Product reviews: ${mockData['reviews'].length}');
    } catch (e) {
      print('❌ Error seeding Firebase data: $e');
      rethrow;
    }
  }

  /// Seed categories collection
  static Future<void> _seedCategories(Map<String, dynamic> categories) async {
    print('📝 Seeding categories...');
    final batch = _firestore.batch();

    for (var entry in categories.entries) {
      final docRef = _firestore.collection('categories').doc(entry.key);
      batch.set(docRef, entry.value);
    }

    await batch.commit();
    print('✓ Categories seeded: ${categories.length}');
  }

  /// Seed products collection
  static Future<void> _seedProducts(Map<String, dynamic> products) async {
    print('📝 Seeding products...');
    
    // Use batches to handle large number of products
    const batchSize = 500;
    var batch = _firestore.batch();
    var operationCount = 0;

    for (var entry in products.entries) {
      final docRef = _firestore.collection('products').doc(entry.key);
      batch.set(docRef, entry.value);
      operationCount++;

      // Commit batch if it reaches the limit
      if (operationCount >= batchSize) {
        await batch.commit();
        batch = _firestore.batch();
        operationCount = 0;
      }
    }

    // Commit remaining operations
    if (operationCount > 0) {
      await batch.commit();
    }

    print('✓ Products seeded: ${products.length}');
  }

  /// Seed banners collection
  static Future<void> _seedBanners(Map<String, dynamic> banners) async {
    print('📝 Seeding banners...');
    final batch = _firestore.batch();

    for (var entry in banners.entries) {
      final docRef = _firestore.collection('banners').doc(entry.key);
      batch.set(docRef, entry.value);
    }

    await batch.commit();
    print('✓ Banners seeded: ${banners.length}');
  }

  /// Seed users collection
  static Future<void> _seedUsers(Map<String, dynamic> users) async {
    print('📝 Seeding users...');
    final batch = _firestore.batch();

    for (var entry in users.entries) {
      final docRef = _firestore.collection('users').doc(entry.key);
      batch.set(docRef, entry.value);
    }

    await batch.commit();
    print('✓ Users seeded: ${users.length}');
  }

  /// Seed orders collection
  static Future<void> _seedOrders(Map<String, dynamic> orders) async {
    print('📝 Seeding orders...');
    final batch = _firestore.batch();

    for (var entry in orders.entries) {
      final docRef = _firestore.collection('orders').doc(entry.key);
      batch.set(docRef, entry.value);
    }

    await batch.commit();
    print('✓ Orders seeded: ${orders.length}');
  }

  /// Seed favorites collection
  static Future<void> _seedFavorites(Map<String, dynamic> favorites) async {
    print('📝 Seeding favorites...');
    final batch = _firestore.batch();

    for (var entry in favorites.entries) {
      final docRef = _firestore.collection('favorites').doc(entry.key);
      batch.set(docRef, entry.value);
    }

    await batch.commit();
    print('✓ Favorites seeded: ${favorites.length}');
  }

  /// Seed cart collection
  static Future<void> _seedCart(Map<String, dynamic> cart) async {
    print('📝 Seeding cart...');
    final batch = _firestore.batch();

    for (var entry in cart.entries) {
      final docRef = _firestore.collection('cart').doc(entry.key);
      batch.set(docRef, entry.value);
    }

    await batch.commit();
    print('✓ Cart items seeded: ${cart.length}');
  }

  /// Seed reviews collection (with subcollections)
  static Future<void> _seedReviews(Map<String, dynamic> reviews) async {
    print('📝 Seeding reviews...');
    int totalReviews = 0;

    for (var productEntry in reviews.entries) {
      final productId = productEntry.key;
      final productReviews = productEntry.value as Map<String, dynamic>;

      for (var reviewEntry in productReviews.entries) {
        await _firestore
            .collection('reviews')
            .doc(productId)
            .collection('reviews')
            .doc(reviewEntry.key)
            .set(reviewEntry.value);
        totalReviews++;
      }
    }

    print('✓ Reviews seeded: $totalReviews across ${reviews.length} products');
  }

  /// Check if data already exists
  static Future<bool> isDataAlreadySeeded() async {
    final productsSnapshot =
        await _firestore.collection('products').limit(1).get();
    return productsSnapshot.docs.isNotEmpty;
  }

  /// Clear all seeded data (use with caution!)
  static Future<void> clearAllData() async {
    print('🗑️ Clearing all seeded data...');

    // Delete all collections
    await _deleteCollection('categories');
    await _deleteCollection('products');
    await _deleteCollection('banners');
    await _deleteCollection('users');
    await _deleteCollection('orders');
    await _deleteCollection('favorites');
    await _deleteCollection('cart');

    // Delete reviews (including subcollections)
    final reviewsSnapshot = await _firestore.collection('reviews').get();
    for (var doc in reviewsSnapshot.docs) {
      final subcollectionSnapshot =
          await doc.reference.collection('reviews').get();
      for (var subdoc in subcollectionSnapshot.docs) {
        await subdoc.reference.delete();
      }
      await doc.reference.delete();
    }

    print('✅ All data cleared!');
  }

  /// Helper method to delete a collection
  static Future<void> _deleteCollection(String collectionPath) async {
    final snapshot = await _firestore.collection(collectionPath).get();
    
    // Use batches for deletion
    const batchSize = 500;
    var batch = _firestore.batch();
    var operationCount = 0;

    for (var doc in snapshot.docs) {
      batch.delete(doc.reference);
      operationCount++;

      if (operationCount >= batchSize) {
        await batch.commit();
        batch = _firestore.batch();
        operationCount = 0;
      }
    }

    if (operationCount > 0) {
      await batch.commit();
    }

    print('✓ Deleted collection: $collectionPath');
  }

  /// Seed only products and categories (useful for testing)
  static Future<void> seedProductsAndCategories() async {
    final String jsonString =
        await rootBundle.loadString('firebase_complete_mock_data.json');
    final Map<String, dynamic> mockData = json.decode(jsonString);
    await _seedCategories(mockData['categories'] as Map<String, dynamic>);
    await _seedProducts(mockData['products'] as Map<String, dynamic>);
    await _seedBanners(mockData['banners'] as Map<String, dynamic>);
    print('✅ Products, categories, and banners seeded!');
  }

  /// Seed only users and orders (useful for testing)
  static Future<void> seedUsersAndOrders() async {
    final String jsonString =
        await rootBundle.loadString('firebase_complete_mock_data.json');
    final Map<String, dynamic> mockData = json.decode(jsonString);
    await _seedUsers(mockData['users'] as Map<String, dynamic>);
    await _seedOrders(mockData['orders'] as Map<String, dynamic>);
    print('✅ Users and orders seeded!');
  }

  /// Get comprehensive seeding statistics
  static Future<Map<String, int>> getSeedingStats() async {
    final categoriesCount =
        (await _firestore.collection('categories').get()).docs.length;
    final productsCount =
        (await _firestore.collection('products').get()).docs.length;
    final bannersCount =
        (await _firestore.collection('banners').get()).docs.length;
    final usersCount =
        (await _firestore.collection('users').get()).docs.length;
    final ordersCount =
        (await _firestore.collection('orders').get()).docs.length;
    final favoritesCount =
        (await _firestore.collection('favorites').get()).docs.length;
    final cartCount = (await _firestore.collection('cart').get()).docs.length;

    int reviewsCount = 0;
    final reviewsSnapshot = await _firestore.collection('reviews').get();
    for (var doc in reviewsSnapshot.docs) {
      final subcollectionSnapshot =
          await doc.reference.collection('reviews').get();
      reviewsCount += subcollectionSnapshot.docs.length;
    }

    return {
      'categories': categoriesCount,
      'products': productsCount,
      'banners': bannersCount,
      'users': usersCount,
      'orders': ordersCount,
      'favorites': favoritesCount,
      'cart': cartCount,
      'reviews': reviewsCount,
    };
  }
}
