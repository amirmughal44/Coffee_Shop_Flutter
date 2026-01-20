import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/coffee_product.dart';
import '../models/coffee_customization.dart';
import '../models/cart_item.dart';
import '../services/user_data_service.dart';
import 'address_selection_screen.dart';
import 'payment_screen.dart';
import 'order_confirmation_screen.dart';
import 'delivery_type_screen.dart';
import '../services/order_service.dart';
import '../models/address.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../theme/app_theme.dart';

class CustomizationScreen extends StatefulWidget {
  final CoffeeProduct coffee;
  final int quantity;
  final bool isBuyNow;
  final bool isOrderEdit;
  final String? cartItemId;
  final CoffeeCustomization? initialCustomization;

  const CustomizationScreen({
    super.key,
    required this.coffee,
    this.quantity = 1,
    this.isBuyNow = false,
    this.isOrderEdit = false,
    this.cartItemId, // If provided, we're editing an existing cart item
    this.initialCustomization,
  });

  @override
  State<CustomizationScreen> createState() => _CustomizationScreenState();
}

class _CustomizationScreenState extends State<CustomizationScreen> {
  late CoffeeCustomization _customization;
  final _userDataService = UserDataService();
  final _orderService = OrderService();

  final List<String> _coffeeTypes = ['Beans', 'Powder', 'Ground', 'Instant'];
  final List<String> _milkTypes = ['Whole Milk', 'Oat Milk', 'Almond Milk', 'Soy Milk', 'Coconut Milk', 'None'];
  final List<String> _sugarLevels = ['No Sugar', 'Low', 'Medium', 'High', 'Extra'];
  final List<String> _sizes = ['Small', 'Medium', 'Large', 'Extra Large'];
  final List<String> _extras = ['Cream', 'Chocolate', 'Caramel', 'Vanilla', 'Hazelnut', 'Cinnamon'];
  final List<String> _iceLevels = ['No Ice', 'Light Ice', 'Regular Ice', 'Extra Ice'];

  @override
  void initState() {
    super.initState();
    _customization = widget.initialCustomization?.copyWith() ?? CoffeeCustomization();
  }

  Future<void> _handleConfirm() async {
    if (widget.isOrderEdit) {
      if (mounted) {
        Navigator.pop(context, _customization);
      }
      return;
    }
    
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    if (authProvider.user?.uid == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please login to continue'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    
    await _userDataService.saveCustomization(
      authProvider.user!.uid,
      widget.coffee.id,
      _customization,
    );

    if (widget.isBuyNow) {
      final cartItem = CartItem(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        product: widget.coffee,
        customization: _customization,
        quantity: widget.quantity,
      );

      // Navigate to delivery type selection for single item
      if (mounted) {
        // Pop customization screen first, then navigate to delivery type
        Navigator.pop(context);
        await Navigator.push(
          context,
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                DeliveryTypeScreen(
              items: [cartItem],
              totalAmount: cartItem.totalPrice,
              isSingleItem: true,
            ),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(
                opacity: animation,
                child: child,
              );
            },
            transitionDuration: const Duration(milliseconds: 300),
          ),
        );
      }
      return;
    } else {
      final cartProvider = Provider.of<CartProvider>(context, listen: false);
      
      // If cartItemId is provided, we're editing an existing item
      if (widget.cartItemId != null) {
        // Find the existing cart item and update it
        final existingItem = cartProvider.cartItems.firstWhere(
          (item) => item.id == widget.cartItemId,
          orElse: () => cartProvider.cartItems.first,
        );
        
        final updatedItem = CartItem(
          id: existingItem.id, // Keep the same ID
          product: widget.coffee,
          customization: _customization,
          quantity: widget.quantity,
        );
        
        final success = await cartProvider.updateCartItem(updatedItem);
        
        if (mounted) {
          if (success) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('${widget.coffee.name} updated in cart'),
                backgroundColor: AppTheme.primaryBrown,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            );
            Navigator.pop(context);
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Failed to update item in cart'),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      } else {
        // Adding new item to cart
        final cartItem = CartItem(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          product: widget.coffee,
          customization: _customization,
          quantity: widget.quantity,
        );

        final success = await cartProvider.addToCart(cartItem);

        if (mounted) {
          if (success) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('${widget.coffee.name} added to cart'),
                backgroundColor: AppTheme.primaryBrown,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            );
            Navigator.pop(context);
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Failed to add item to cart'),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text(
          'Customize Your Coffee',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
        elevation: 0,
        backgroundColor: isDark ? AppTheme.darkBrown : AppTheme.darkBrown,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Coffee Info Card - Beautiful Design
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDark
                      ? [
                          AppTheme.darkBrown.withOpacity(0.5),
                          AppTheme.darkBrown.withOpacity(0.3),
                        ]
                      : [
                          Colors.brown.shade50,
                          Colors.brown.shade100,
                        ],
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isDark ? AppTheme.lightBrown.withOpacity(0.3) : Colors.brown.shade200,
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      width: 100,
                      height: 100,
                      color: Colors.brown.shade200,
                      child: widget.coffee.imageUrl.isNotEmpty
                          ? _buildCoffeeImage(widget.coffee.imageUrl, isDark)
                          : Icon(
                              Icons.local_cafe,
                              size: 50,
                              color: isDark ? AppTheme.lightBrown : AppTheme.primaryBrown,
                            ),
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.coffee.name,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : AppTheme.darkBrown,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Quantity: ${widget.quantity}',
                          style: TextStyle(
                            fontSize: 14,
                            color: isDark ? Colors.white70 : Colors.grey.shade700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '\$ ${(widget.coffee.price * widget.quantity).toStringAsFixed(2)}',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: isDark ? AppTheme.lightBrown : AppTheme.primaryBrown,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            // 1. Size - Dropdown
            _buildSectionTitle('1️⃣ Size', isDark),
            const SizedBox(height: 12),
            _buildDropdown(
              value: _customization.size ?? _sizes[1],
              items: _sizes,
              onChanged: (value) {
                setState(() {
                  _customization = _customization.copyWith(size: value);
                });
              },
              isDark: isDark,
            ),
            const SizedBox(height: 24),
            // 2. Coffee Type - Dropdown
            _buildSectionTitle('2️⃣ Coffee Type', isDark),
            const SizedBox(height: 12),
            _buildDropdown(
              value: _customization.coffeeType ?? _coffeeTypes[0],
              items: _coffeeTypes,
              onChanged: (value) {
                setState(() {
                  _customization = _customization.copyWith(coffeeType: value);
                });
              },
              isDark: isDark,
            ),
            const SizedBox(height: 24),
            // 3. Milk Type - Dropdown
            _buildSectionTitle('3️⃣ Milk Type', isDark),
            const SizedBox(height: 12),
            _buildDropdown(
              value: _customization.milkType ?? _milkTypes[0],
              items: _milkTypes,
              onChanged: (value) {
                setState(() {
                  _customization = _customization.copyWith(milkType: value);
                });
              },
              isDark: isDark,
            ),
            const SizedBox(height: 24),
            // 4. Sugar Level - Dropdown
            _buildSectionTitle('4️⃣ Sugar Level', isDark),
            const SizedBox(height: 12),
            _buildDropdown(
              value: _customization.sugarLevel ?? _sugarLevels[1],
              items: _sugarLevels,
              onChanged: (value) {
                setState(() {
                  _customization = _customization.copyWith(sugarLevel: value);
                });
              },
              isDark: isDark,
            ),
            const SizedBox(height: 24),
            // 5. Ice Level - Dropdown (for cold drinks)
            _buildSectionTitle('5️⃣ Ice Level', isDark),
            const SizedBox(height: 12),
            _buildDropdown(
              value: _customization.iceLevel ?? _iceLevels[2],
              items: _iceLevels,
              onChanged: (value) {
                setState(() {
                  _customization = _customization.copyWith(iceLevel: value);
                });
              },
              isDark: isDark,
            ),
            const SizedBox(height: 24),
            // 6. Extras / Toppings - Multi-select chips
            _buildSectionTitle('6️⃣ Extras / Toppings', isDark),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: _extras.map((extra) {
                final isSelected = _customization.extras.contains(extra);
                return FilterChip(
                  label: Text(extra),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      final newExtras = List<String>.from(_customization.extras);
                      if (selected) {
                        newExtras.add(extra);
                      } else {
                        newExtras.remove(extra);
                      }
                      _customization = _customization.copyWith(extras: newExtras);
                    });
                  },
                  selectedColor: isDark ? AppTheme.lightBrown : AppTheme.primaryBrown,
                  checkmarkColor: Colors.white,
                  labelStyle: TextStyle(
                    color: isSelected
                        ? Colors.white
                        : (isDark ? Colors.white70 : Colors.black87),
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                  backgroundColor: isDark
                      ? Colors.grey.shade800
                      : Colors.grey.shade200,
                );
              }).toList(),
            ),
            const SizedBox(height: 40),
            // Confirm Button - Beautiful Design
            Container(
              width: double.infinity,
              height: 56,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.orange.shade600,
                    Colors.amber.shade600,
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.orange.withOpacity(0.4),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: _handleConfirm,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Text(
                  widget.isOrderEdit
                      ? 'Confirm Changes'
                      : (widget.isBuyNow 
                          ? 'Buy Now' 
                          : (widget.cartItemId != null ? 'Save Changes' : 'Add to Cart')),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildCoffeeImage(String imageUrl, bool isDark) {
    if (imageUrl.startsWith('assets/')) {
      return Image.asset(
        imageUrl,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Icon(
          Icons.local_cafe,
          size: 50,
          color: isDark ? AppTheme.lightBrown : AppTheme.primaryBrown,
        ),
      );
    }

    if (imageUrl.startsWith('http://') || imageUrl.startsWith('https://')) {
      return Image.network(
        imageUrl,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Icon(
          Icons.local_cafe,
          size: 50,
          color: isDark ? AppTheme.lightBrown : AppTheme.primaryBrown,
        ),
      );
    }

    final filePath = imageUrl.replaceFirst('file://', '');
    return Image.file(
      File(filePath),
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => Icon(
        Icons.local_cafe,
        size: 50,
        color: isDark ? AppTheme.lightBrown : AppTheme.primaryBrown,
      ),
    );
  }

  Widget _buildSectionTitle(String title, bool isDark) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: isDark ? Colors.white : AppTheme.darkBrown,
        letterSpacing: 0.5,
      ),
    );
  }

  Widget _buildDropdown({
    required String value,
    required List<String> items,
    required Function(String?) onChanged,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey.shade800 : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppTheme.lightBrown.withOpacity(0.3) : Colors.grey.shade300,
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          icon: Icon(
            Icons.arrow_drop_down,
            color: isDark ? AppTheme.lightBrown : AppTheme.primaryBrown,
          ),
          style: TextStyle(
            color: isDark ? Colors.white : AppTheme.darkBrown,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
          items: items.map((String item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Text(item),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}
