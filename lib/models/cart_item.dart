import 'coffee_product.dart';
import 'coffee_customization.dart';

class CartItem {
  final String id;
  final CoffeeProduct product;
  final CoffeeCustomization customization;
  final int quantity;

  CartItem({
    required this.id,
    required this.product,
    required this.customization,
    this.quantity = 1,
  });

  double get totalPrice {
    return product.price * quantity;
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'product': product.toFirestore(),
      'customization': customization.toMap(),
      'quantity': quantity,
    };
  }

  factory CartItem.fromMap(Map<String, dynamic> map) {
    return CartItem(
      id: map['id'] ?? '',
      product: CoffeeProduct.fromFirestore(
        map['product'] as Map<String, dynamic>,
        map['id'] ?? '',
      ),
      customization: CoffeeCustomization.fromMap(
        map['customization'] as Map<String, dynamic>,
      ),
      quantity: map['quantity'] ?? 1,
    );
  }
}

