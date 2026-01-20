import 'package:flutter/foundation.dart';
import '../models/cart_item.dart';
import '../services/user_data_service.dart';

class CartProvider extends ChangeNotifier {
  final UserDataService _userDataService = UserDataService();
  String? _userId;
  List<CartItem> _cartItems = [];
  bool _isLoading = false;

  List<CartItem> get cartItems => _cartItems;
  bool get isLoading => _isLoading;
  int get itemCount => _cartItems.fold(0, (sum, item) => sum + item.quantity);
  double get totalPrice => _cartItems.fold(0.0, (sum, item) => sum + item.totalPrice);

  /// Set user ID and load cart
  void setUserId(String? userId) {
    if (_userId != userId) {
      _userId = userId;
      _cartItems = [];
      if (userId != null) {
        _loadCart();
      }
    }
  }

  /// Load cart items from Firestore
  void _loadCart() {
    if (_userId == null) return;

    _userDataService.getCartItems(_userId!).listen(
      (items) {
        if (_cartItems.length != items.length || 
            !_cartItems.every((item) => items.any((i) => i.id == item.id))) {
          _cartItems = items;
          notifyListeners();
        }
      },
      onError: (error) {
        debugPrint('Error loading cart: $error');
        _cartItems = [];
        notifyListeners();
      },
    );
  }

  /// Add item to cart
  Future<bool> addToCart(CartItem item) async {
    if (_userId == null) return false;

    try {
      _isLoading = true;
      notifyListeners();

      await _userDataService.addToCart(_userId!, item);
      
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error adding to cart: $e');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Remove item from cart
  Future<bool> removeFromCart(String itemId) async {
    if (_userId == null) return false;

    try {
      _isLoading = true;
      notifyListeners();

      await _userDataService.removeFromCart(_userId!, itemId);
      
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error removing from cart: $e');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Update item quantity
  Future<bool> updateQuantity(String itemId, int quantity) async {
    if (_userId == null || quantity < 1 || quantity > 99) return false;

    try {
      _isLoading = true;
      notifyListeners();

      await _userDataService.updateCartItemQuantity(_userId!, itemId, quantity);
      
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error updating quantity: $e');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Update entire cart item (for editing customization)
  Future<bool> updateCartItem(CartItem updatedItem) async {
    if (_userId == null) return false;

    try {
      _isLoading = true;
      notifyListeners();

      // Remove old item and add updated one
      await _userDataService.removeFromCart(_userId!, updatedItem.id);
      await _userDataService.addToCart(_userId!, updatedItem);
      
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error updating cart item: $e');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Clear cart
  Future<void> clearCart() async {
    if (_userId == null) return;

    for (var item in _cartItems) {
      await removeFromCart(item.id);
    }
  }
}

