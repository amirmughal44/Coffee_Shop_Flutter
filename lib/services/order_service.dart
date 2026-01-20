import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/order.dart' as models;
import '../models/address.dart';
import '../models/cart_item.dart';
import '../utils/firebase_helper.dart';

class OrderService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Create new order
  Future<String> createOrder({
    required String userId,
    required List<CartItem> items,
    required Address address,
    required String deliveryType,
    required String paymentMethod,
    String? notes,
  }) async {
    // Validation
    if (!FirebaseHelper.isInitialized || userId.isEmpty) {
      throw Exception('Firebase not initialized or invalid user ID');
    }

    if (items.isEmpty) {
      throw Exception('Order must contain at least one item');
    }

    // Validate items
    for (var item in items) {
      if (item.quantity < 1) {
        throw Exception('Item quantity must be at least 1');
      }
      if (item.product.price <= 0) {
        throw Exception('Item price must be greater than 0');
      }
    }

    // Validate address
    if (address.fullName.isEmpty) {
      throw Exception('Address full name is required');
    }
    if (address.phoneNumber.isEmpty) {
      throw Exception('Phone number is required');
    }
    if (address.addressLine1.isEmpty) {
      throw Exception('Address line 1 is required');
    }
    if (address.city.isEmpty) {
      throw Exception('City is required');
    }
    if (address.state.isEmpty) {
      throw Exception('State is required');
    }
    if (address.zipCode.isEmpty) {
      throw Exception('Zip code is required');
    }

    // Generate unique order ID
    final orderId = _firestore.collection('orders').doc().id;
    
    // Calculate total amount with validation
    final totalAmount = items.fold<double>(
      0.0,
      (sum, item) => sum + item.totalPrice,
    );

    if (totalAmount <= 0) {
      throw Exception('Total amount must be greater than 0');
    }

    final order = models.Order(
      id: orderId,
      items: items,
      address: address,
      deliveryType: deliveryType == 'Home Delivery'
          ? models.DeliveryType.homeDelivery
          : models.DeliveryType.pickup,
      paymentMethod: paymentMethod,
      totalAmount: totalAmount,
      status: models.OrderStatus.pending,
      orderDate: DateTime.now(),
      deliveryTime: DateTime.now().add(
        Duration(
          minutes: deliveryType == 'Home Delivery' ? 30 : 5,
        ),
      ),
      notes: notes,
    );

    try {
      String customerName = 'Customer';
      String customerEmail = '';
      try {
        final userDoc = await _firestore.collection('users').doc(userId).get();
        if (userDoc.exists) {
          final data = userDoc.data();
          customerName = data?['displayName'] ??
              data?['name'] ??
              data?['email'] ??
              'Customer';
          customerEmail = data?['email'] ?? '';
        }
      } catch (_) {}

      // Save order
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('orders')
          .doc(orderId)
          .set(order.toMap());

      // Also save to main orders collection with userId and item details for admin queries
      final orderMap = order.toMap();
      orderMap['userId'] = userId; // Add userId for admin queries
      orderMap['customerName'] = customerName;
      orderMap['customerEmail'] = customerEmail;
      orderMap['total'] = totalAmount; // Ensure total is included
      // Add item details with category for analytics
      final itemsData = items.map((item) => {
        'productId': item.product.id,
        'productName': item.product.name,
        'category': item.product.coffeeType,
        'quantity': item.quantity,
        'price': item.product.price,
        'totalPrice': item.totalPrice,
      }).toList();
      orderMap['items'] = itemsData;
      await _firestore.collection('orders').doc(orderId).set(orderMap);

      // Clear cart after order
      final cartSnapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('cart')
          .get();

      for (var doc in cartSnapshot.docs) {
        await doc.reference.delete();
      }

      return orderId;
    } catch (e) {
      throw Exception('Failed to create order: $e');
    }
  }

  // Get user orders
  Stream<List<models.Order>> getUserOrders(String userId) {
    if (!FirebaseHelper.isInitialized || userId.isEmpty) {
      return Stream.value([]);
    }

    try {
      return _firestore
          .collection('users')
          .doc(userId)
          .collection('orders')
          .orderBy('orderDate', descending: true)
          .snapshots()
          .map((snapshot) => snapshot.docs
              .map((doc) => models.Order.fromMap(doc.data()))
              .toList());
    } catch (e) {
      return Stream.value([]);
    }
  }

  // Get order by ID
  Future<models.Order?> getOrderById(String userId, String orderId) async {
    if (!FirebaseHelper.isInitialized || userId.isEmpty) return null;

    try {
      final doc = await _firestore
          .collection('users')
          .doc(userId)
          .collection('orders')
          .doc(orderId)
          .get();

      if (doc.exists) {
        return models.Order.fromMap(doc.data()!);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Update order status
  Future<void> updateOrderStatus(String userId, String orderId, models.OrderStatus status) async {
    if (!FirebaseHelper.isInitialized || userId.isEmpty) return;

    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('orders')
          .doc(orderId)
          .update({'status': status.name});

      await _firestore
          .collection('orders')
          .doc(orderId)
          .update({'status': status.name});
    } on FirebaseException catch (e) {
      if (e.code == 'not-found') {
        await _firestore
            .collection('users')
            .doc(userId)
            .collection('orders')
            .doc(orderId)
            .set({'status': status.name}, SetOptions(merge: true));

        await _firestore
            .collection('orders')
            .doc(orderId)
            .set({'status': status.name}, SetOptions(merge: true));
      }
    } catch (e) {
      // Handle error
    }
  }

  // Cancel order
  Future<void> cancelOrder(String userId, String orderId) async {
    await updateOrderStatus(userId, orderId, models.OrderStatus.cancelled);
  }

  // Update order items (for modification within 1 minute)
  Future<bool> updateOrderItems(String userId, String orderId, List<CartItem> newItems) async {
    if (!FirebaseHelper.isInitialized || userId.isEmpty) return false;

    final totalAmount = newItems.fold<double>(
      0.0,
      (sum, item) => sum + item.totalPrice,
    );

    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('orders')
          .doc(orderId)
          .update({
        'items': newItems.map((item) => item.toMap()).toList(),
        'totalAmount': totalAmount,
      });

      await _firestore
          .collection('orders')
          .doc(orderId)
          .update({
        'items': newItems.map((item) => item.toMap()).toList(),
        'totalAmount': totalAmount,
      });

      return true;
    } on FirebaseException catch (e) {
      if (e.code == 'not-found') {
        await _firestore
            .collection('users')
            .doc(userId)
            .collection('orders')
            .doc(orderId)
            .set({
          'items': newItems.map((item) => item.toMap()).toList(),
          'totalAmount': totalAmount,
        }, SetOptions(merge: true));

        await _firestore
            .collection('orders')
            .doc(orderId)
            .set({
          'items': newItems.map((item) => item.toMap()).toList(),
          'totalAmount': totalAmount,
        }, SetOptions(merge: true));
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }
}

