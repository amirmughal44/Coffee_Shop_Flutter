import 'cart_item.dart';
import 'address.dart';

enum OrderStatus { pending, completed, cancelled }
enum DeliveryType { homeDelivery, pickup }

class Order {
  final String id;
  final List<CartItem> items;
  final Address address;
  final DeliveryType deliveryType;
  final String paymentMethod;
  final double totalAmount;
  final OrderStatus status;
  final DateTime orderDate;
  final DateTime? deliveryTime;
  final String? notes;

  Order({
    required this.id,
    required this.items,
    required this.address,
    required this.deliveryType,
    required this.paymentMethod,
    required this.totalAmount,
    required this.status,
    required this.orderDate,
    this.deliveryTime,
    this.notes,
  });

  String get statusText {
    switch (status) {
      case OrderStatus.pending:
        return '⏳ Pending';
      case OrderStatus.completed:
        return '✅ Completed';
      case OrderStatus.cancelled:
        return '❌ Cancelled';
    }
  }

  String get deliveryTypeText {
    return deliveryType == DeliveryType.homeDelivery
        ? 'Home Delivery'
        : 'Pickup / Takeaway';
  }

  int get estimatedMinutes {
    return deliveryType == DeliveryType.homeDelivery ? 30 : 5;
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'items': items.map((item) => item.toMap()).toList(),
      'address': address.toMap(),
      'deliveryType': deliveryType == DeliveryType.homeDelivery
          ? 'homeDelivery'
          : 'pickup',
      'paymentMethod': paymentMethod,
      'totalAmount': totalAmount,
      'status': status.name,
      'orderDate': orderDate.toIso8601String(),
      'deliveryTime': deliveryTime?.toIso8601String(),
      'notes': notes,
    };
  }

  factory Order.fromMap(Map<String, dynamic> map) {
    return Order(
      id: map['id'] ?? '',
      items: (map['items'] as List<dynamic>?)
              ?.map((item) => CartItem.fromMap(item as Map<String, dynamic>))
              .toList() ??
          [],
      address: Address.fromMap(map['address'] as Map<String, dynamic>),
      deliveryType: map['deliveryType'] == 'homeDelivery'
          ? DeliveryType.homeDelivery
          : DeliveryType.pickup,
      paymentMethod: map['paymentMethod'] ?? 'Cash on Delivery',
      totalAmount: (map['totalAmount'] ?? 0.0).toDouble(),
      status: OrderStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => OrderStatus.pending,
      ),
      orderDate: DateTime.parse(map['orderDate']),
      deliveryTime: map['deliveryTime'] != null
          ? DateTime.parse(map['deliveryTime'])
          : null,
      notes: map['notes'],
    );
  }
}

