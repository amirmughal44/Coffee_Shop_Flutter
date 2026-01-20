import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../utils/firebase_helper.dart';
import 'mock_admin_service.dart';

class SupabaseAdminService {
  // Using mock data for immediate functionality
  // Switch to real Supabase when database is set up

  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static bool get _useFirebase => FirebaseHelper.isInitialized;
  
  // ==================== PRODUCTS CRUD ====================
  
  static Future<List<Map<String, dynamic>>> getAllProducts() async {
    if (!_useFirebase) {
      return await MockDataService.getAllProducts();
    }

    final snapshot = await _firestore.collection('coffees').get();
    return snapshot.docs.map((doc) {
      final data = doc.data();
      return {
        'id': doc.id,
        'name': data['name'] ?? '',
        'description': data['description'] ?? '',
        'price': (data['price'] ?? 0.0).toDouble(),
        'category_id': data['coffeeType'] ?? '',
        'image_url': data['imageUrl'] ?? '',
        'milk_type': data['milkType'],
        'rating': (data['rating'] ?? 0.0).toDouble(),
        'is_trending': data['isTrending'] ?? false,
        'is_popular': data['isPopular'] ?? false,
        'is_active': data['isActive'] ?? true,
      };
    }).toList();
  }
  
  static Future<Map<String, dynamic>?> getProductById(String id) async {
    final products = await getAllProducts();
    try {
      return products.firstWhere((p) => p['id'] == id);
    } catch (e) {
      return null;
    }
  }
  
  static Future<Map<String, dynamic>> addProduct({
    required String name,
    required String description,
    required double price,
    required String categoryId,
    String? imageUrl,
    String? milkType,
    double rating = 0.0,
    bool isTrending = false,
    bool isPopular = false,
  }) async {
    if (!_useFirebase) {
      return await MockDataService.addProduct({
        'name': name,
        'description': description,
        'price': price,
        'category_id': categoryId,
        'image_url': imageUrl ??
            'https://images.unsplash.com/photo-1509042239860-f550ce710b93?w=400',
        'milk_type': milkType,
        'rating': rating,
        'is_trending': isTrending,
        'is_popular': isPopular,
        'is_active': true,
      });
    }

    final docRef = await _firestore.collection('coffees').add({
      'name': name,
      'description': description,
      'price': price,
      'coffeeType': categoryId,
      'imageUrl': imageUrl ?? '',
      'milkType': milkType,
      'rating': rating,
      'isTrending': isTrending,
      'isPopular': isPopular,
      'isActive': true,
      'createdAt': FieldValue.serverTimestamp(),
    });

    return {
      'id': docRef.id,
      'name': name,
      'description': description,
      'price': price,
      'category_id': categoryId,
      'image_url': imageUrl ?? '',
      'milk_type': milkType,
      'rating': rating,
      'is_trending': isTrending,
      'is_popular': isPopular,
      'is_active': true,
    };
  }
  
  static Future<void> updateProduct({
    required String id,
    String? name,
    String? description,
    double? price,
    String? categoryId,
    String? imageUrl,
    String? milkType,
    double? rating,
    bool? isTrending,
    bool? isPopular,
    bool? isActive,
  }) async {
    final Map<String, dynamic> updates = {};
    if (name != null) updates[_useFirebase ? 'name' : 'name'] = name;
    if (description != null) updates[_useFirebase ? 'description' : 'description'] = description;
    if (price != null) updates[_useFirebase ? 'price' : 'price'] = price;
    if (categoryId != null) {
      updates[_useFirebase ? 'coffeeType' : 'category_id'] = categoryId;
    }
    if (imageUrl != null) updates[_useFirebase ? 'imageUrl' : 'image_url'] = imageUrl;
    if (milkType != null) updates[_useFirebase ? 'milkType' : 'milk_type'] = milkType;
    if (rating != null) updates[_useFirebase ? 'rating' : 'rating'] = rating;
    if (isTrending != null) updates[_useFirebase ? 'isTrending' : 'is_trending'] = isTrending;
    if (isPopular != null) updates[_useFirebase ? 'isPopular' : 'is_popular'] = isPopular;
    if (isActive != null) updates[_useFirebase ? 'isActive' : 'is_active'] = isActive;

    if (_useFirebase) {
      await _firestore.collection('coffees').doc(id).update(updates);
    } else {
      await MockDataService.updateProduct(id, updates);
    }
  }
  
  static Future<void> deleteProduct(String id) async {
    if (_useFirebase) {
      await _firestore.collection('coffees').doc(id).delete();
    } else {
      await MockDataService.deleteProduct(id);
    }
  }
  
  // ==================== CATEGORIES CRUD ====================
  
  static Future<List<Map<String, dynamic>>> getAllCategories() async {
    if (!_useFirebase) {
      return await MockDataService.getAllCategories();
    }

    final snapshot = await _firestore.collection('categories').get();
    return snapshot.docs.map((doc) {
      final data = doc.data();
      return {
        'id': doc.id,
        'name': data['name'] ?? '',
        'image_url': data['imageUrl'] ?? '',
        'order_index': data['orderIndex'] ?? 0,
      };
    }).toList();
  }
  
  static Future<Map<String, dynamic>> addCategory({
    required String name,
    String? imageUrl,
    int orderIndex = 0,
  }) async {
    if (!_useFirebase) {
      return await MockDataService.addCategory({
        'name': name,
        'image_url': imageUrl ??
            'https://images.unsplash.com/photo-1509042239860-f550ce710b93?w=400',
        'order_index': orderIndex,
      });
    }

    final docRef = await _firestore.collection('categories').add({
      'name': name,
      'imageUrl': imageUrl ?? '',
      'orderIndex': orderIndex,
      'createdAt': FieldValue.serverTimestamp(),
    });

    return {
      'id': docRef.id,
      'name': name,
      'image_url': imageUrl ?? '',
      'order_index': orderIndex,
    };
  }
  
  static Future<void> updateCategory({
    required String id,
    String? name,
    String? imageUrl,
    int? orderIndex,
  }) async {
    final Map<String, dynamic> updates = {};
    if (name != null) updates[_useFirebase ? 'name' : 'name'] = name;
    if (imageUrl != null) {
      updates[_useFirebase ? 'imageUrl' : 'image_url'] = imageUrl;
    }
    if (orderIndex != null) {
      updates[_useFirebase ? 'orderIndex' : 'order_index'] = orderIndex;
    }

    if (_useFirebase) {
      await _firestore.collection('categories').doc(id).update(updates);
    } else {
      await MockDataService.updateCategory(id, updates);
    }
  }
  
  static Future<void> deleteCategory(String id) async {
    if (_useFirebase) {
      await _firestore.collection('categories').doc(id).delete();
    } else {
      await MockDataService.deleteCategory(id);
    }
  }
  
  // ==================== ORDERS CRUD ====================
  
  static Future<List<Map<String, dynamic>>> getAllOrders() async {
    if (!_useFirebase) {
      return await MockDataService.getAllOrders();
    }

    final usersSnapshot = await _firestore.collection('users').get();
    final usersById = {
      for (final doc in usersSnapshot.docs)
        doc.id: doc.data(),
    };

    final snapshot = await _firestore.collection('orders').get();
    return snapshot.docs.map((doc) {
      final data = doc.data();
      final userId = data['userId'];
      final userData = usersById[userId];
      final customerName = data['customerName'] ??
          userData?['displayName'] ??
          userData?['name'] ??
          userData?['email'] ??
          'Customer';
      return {
        'id': doc.id,
        'user_id': userId,
        'customer_name': customerName,
        'customer_email': data['customerEmail'] ?? userData?['email'] ?? '',
        'total_amount': (data['totalAmount'] ?? 0.0).toDouble(),
        'delivery_type': data['deliveryType'] ?? 'pickup',
        'payment_method': data['paymentMethod'] ?? 'Cash',
        'status': data['status'] ?? 'pending',
        'created_at': data['orderDate'] ?? DateTime.now().toIso8601String(),
        'order_items': data['items'] ?? [],
      };
    }).toList();
  }
  
  static Future<List<Map<String, dynamic>>> getOrdersByUser(String userId) async {
    final orders = await getAllOrders();
    return orders.where((o) => o['user_id'] == userId).toList();
  }
  
  static Future<void> updateOrderStatus({
    required String orderId,
    required String status,
  }) async {
    if (_useFirebase) {
      final orderDoc = await _firestore.collection('orders').doc(orderId).get();
      final currentStatus = orderDoc.data()?['status'] ?? 'pending';
      if (currentStatus != 'pending') {
        return;
      }

      await _firestore.collection('orders').doc(orderId).set({
        'status': status,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      final userId = orderDoc.data()?['userId'];
      if (userId != null) {
        await _firestore
            .collection('users')
            .doc(userId)
            .collection('orders')
            .doc(orderId)
            .set({
          'status': status,
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }
    } else {
      await MockDataService.updateOrderStatus(orderId, status);
    }
  }
  
  static Future<void> deleteOrder(String id) async {
    // Mock implementation - just remove from list
    debugPrint('Deleting order: $id');
  }
  
  // ==================== USERS MANAGEMENT ====================
  
  static Future<List<Map<String, dynamic>>> getAllUsers() async {
    if (!_useFirebase) {
      return [
        {
          'id': 'user1',
          'email': 'user1@example.com',
          'created_at':
              DateTime.now().subtract(const Duration(days: 30)).toIso8601String(),
        },
        {
          'id': 'user2',
          'email': 'user2@example.com',
          'created_at':
              DateTime.now().subtract(const Duration(days: 15)).toIso8601String(),
        },
        {
          'id': 'user3',
          'email': 'admin@example.com',
          'created_at':
              DateTime.now().subtract(const Duration(days: 60)).toIso8601String(),
        },
      ];
    }

    final snapshot = await _firestore.collection('users').get();
    return snapshot.docs.map((doc) {
      final data = doc.data();
      return {
        'id': doc.id,
        'email': data['email'] ?? '',
        'displayName': data['displayName'] ?? data['name'] ?? '',
        'created_at': data['createdAt'] ?? DateTime.now().toIso8601String(),
      };
    }).toList();
  }
  
  // ==================== IMAGE UPLOAD ====================
  
  static Future<String> uploadImage({
    required File imageFile,
    required String bucket,
    required String fileName,
  }) async {
    // Mock implementation - return local path for display
    debugPrint('Mock upload: $fileName to $bucket');
    return imageFile.path;
  }
  
  static Future<void> deleteImage({
    required String bucket,
    required String imageUrl,
  }) async {
    debugPrint('Mock delete image: $imageUrl from $bucket');
  }
  
  static Future<File?> pickImage() async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );
      
      if (pickedFile != null) {
        return File(pickedFile.path);
      }
      return null;
    } catch (e) {
      debugPrint('Error picking image: $e');
      return null;
    }
  }
  
  // ==================== ANALYTICS ====================
  
  static Future<Map<String, dynamic>> getSalesStats() async {
    if (!_useFirebase) {
      return await MockDataService.getSalesStats();
    }

    final snapshot = await _firestore.collection('orders').get();
    double totalRevenue = 0.0;
    int totalOrders = snapshot.docs.length;
    int pendingOrders = 0;

    for (final doc in snapshot.docs) {
      final data = doc.data();
      totalRevenue += (data['totalAmount'] ?? 0.0).toDouble();
      if ((data['status'] ?? 'pending') == 'pending') {
        pendingOrders += 1;
      }
    }

    return {
      'totalRevenue': totalRevenue,
      'totalOrders': totalOrders,
      'pendingOrders': pendingOrders,
    };
  }
  
  static Future<Map<String, dynamic>> getProductStats() async {
    if (!_useFirebase) {
      return await MockDataService.getProductStats();
    }

    final snapshot = await _firestore.collection('coffees').get();
    return {
      'totalProducts': snapshot.docs.length,
    };
  }
}
