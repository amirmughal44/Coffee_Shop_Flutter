import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';
import '../models/address.dart';
import '../models/order.dart';
import 'address_selection_screen.dart';
import 'payment_screen.dart';
import 'order_confirmation_screen.dart';
import '../services/order_service.dart';
import '../models/cart_item.dart';
import '../providers/cart_provider.dart';

class DeliveryTypeScreen extends StatefulWidget {
  final List<CartItem> items;
  final double totalAmount;
  final bool isSingleItem;

  const DeliveryTypeScreen({
    super.key,
    required this.items,
    required this.totalAmount,
    this.isSingleItem = false,
  });

  @override
  State<DeliveryTypeScreen> createState() => _DeliveryTypeScreenState();
}

class _DeliveryTypeScreenState extends State<DeliveryTypeScreen> {
  String? _selectedDeliveryType; // 'takeaway' or 'delivery'

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Select Delivery Type',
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
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Delivery Type Selection
            Text(
              'How would you like to receive your order?',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : AppTheme.darkBrown,
              ),
            ),
            const SizedBox(height: 24),
            // Takeaway Option
            _buildDeliveryOption(
              context: context,
              icon: Icons.store,
              title: 'Takeaway',
              subtitle: 'Pick up from store',
              description: 'Your order will be ready in 5 minutes',
              isSelected: _selectedDeliveryType == 'takeaway',
              onTap: () {
                setState(() {
                  _selectedDeliveryType = 'takeaway';
                });
              },
            ),
            const SizedBox(height: 16),
            // Delivery Option
            _buildDeliveryOption(
              context: context,
              icon: Icons.delivery_dining,
              title: 'Home Delivery',
              subtitle: 'Delivered to your address',
              description: 'Estimated delivery time: 30 minutes',
              isSelected: _selectedDeliveryType == 'delivery',
              onTap: () {
                setState(() {
                  _selectedDeliveryType = 'delivery';
                });
              },
            ),
            const SizedBox(height: 40),
            // Continue Button
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDark
                      ? [
                          AppTheme.lightBrown,
                          AppTheme.lightBrown.withOpacity(0.9),
                        ]
                      : [
                          AppTheme.primaryBrown,
                          AppTheme.darkBrown,
                        ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: (isDark ? AppTheme.lightBrown : AppTheme.primaryBrown)
                        .withOpacity(0.4),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: _selectedDeliveryType == null
                    ? null
                    : () => _handleContinue(context, authProvider),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  foregroundColor: isDark ? AppTheme.darkBrown : Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  disabledBackgroundColor: Colors.grey.shade300,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Continue',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      Icons.arrow_forward_rounded,
                      size: 20,
                      color: _selectedDeliveryType == null
                          ? Colors.grey
                          : (isDark ? AppTheme.darkBrown : Colors.white),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDeliveryOption({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required String description,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isSelected
              ? (isDark
                  ? AppTheme.lightBrown.withOpacity(0.2)
                  : AppTheme.primaryBrown.withOpacity(0.1))
              : (isDark
                  ? Colors.grey.shade800
                  : Colors.grey.shade100),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? (isDark ? AppTheme.lightBrown : AppTheme.primaryBrown)
                : Colors.transparent,
            width: 2,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: (isDark ? AppTheme.lightBrown : AppTheme.primaryBrown)
                        .withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isSelected
                      ? [
                          AppTheme.primaryBrown,
                          AppTheme.darkBrown,
                        ]
                      : [
                          Colors.grey.shade400,
                          Colors.grey.shade500,
                        ],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: Colors.white,
                size: 32,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : AppTheme.darkBrown,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 14,
                      color: isDark ? Colors.white70 : Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? Colors.white60 : Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              isSelected ? Icons.check_circle : Icons.radio_button_unchecked,
              color: isSelected
                  ? (isDark ? AppTheme.lightBrown : AppTheme.primaryBrown)
                  : Colors.grey,
              size: 28,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleContinue(
      BuildContext context, AuthProvider authProvider) async {
    if (authProvider.user?.uid == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please login to continue'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_selectedDeliveryType == 'delivery') {
      // For delivery, ask for address first
      final addressResult = await Navigator.push<Address>(
        context,
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) =>
              AddressSelectionScreen(
            onAddressSelected: (addr) {
              // This callback is called when address is selected
              // The actual return happens via Navigator.pop(context, addr)
            },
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

      if (addressResult == null || !mounted) return;
      final selectedAddress = addressResult;

      // Then proceed to payment
      String? paymentMethod;
      final paymentResult = await Navigator.push<String>(
        context,
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) => PaymentScreen(
            totalAmount: widget.totalAmount,
            onPaymentSelected: (method) {
              paymentMethod = method;
              Navigator.pop(context, method);
            },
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

      paymentMethod = paymentResult;
      if (paymentMethod == null || !mounted) return;

      // Show modification confirmation dialog
      if (!mounted) return;
      final confirmed = await _showModificationConfirmation(
        context,
        widget.items,
        widget.totalAmount,
        'Home Delivery',
        selectedAddress!,
        paymentMethod!,
      );
      
      if (!confirmed || !mounted) return;

      // Create order with delivery
      await _createOrder(
        context,
        authProvider,
        selectedAddress!,
        paymentMethod!,
        'Home Delivery',
        30, // 30 minutes for delivery
      );
    } else {
      // For takeaway, go directly to payment
      String? paymentMethod;
      final paymentResult = await Navigator.push<String>(
        context,
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) => PaymentScreen(
            totalAmount: widget.totalAmount,
            onPaymentSelected: (method) {
              paymentMethod = method;
              Navigator.pop(context, method);
            },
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

      paymentMethod = paymentResult;
      if (paymentMethod == null || !mounted) return;

      // Show modification confirmation dialog
      if (!mounted) return;
      final confirmed = await _showModificationConfirmation(
        context,
        widget.items,
        widget.totalAmount,
        'Takeaway',
        null,
        paymentMethod!,
      );
      
      if (!confirmed || !mounted) return;

      // Create order with takeaway (no address needed)
      await _createOrder(
        context,
        authProvider,
        null, // No address for takeaway
        paymentMethod!,
        'Takeaway',
        5, // 5 minutes for takeaway
      );
    }
  }

  Future<bool> _showModificationConfirmation(
    BuildContext context,
    List<CartItem> items,
    double totalAmount,
    String deliveryType,
    Address? address,
    String paymentMethod,
  ) async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isDark
                  ? [AppTheme.darkBrown, AppTheme.primaryBrown]
                  : [Colors.white, Colors.white],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 20,
                spreadRadius: 5,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.shopping_cart_checkout,
                    size: 32,
                    color: isDark ? AppTheme.lightBrown : AppTheme.primaryBrown,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Confirm Your Order',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : AppTheme.darkBrown,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                'Order Summary',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white70 : Colors.grey.shade700,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isDark ? Colors.grey.shade800 : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    ...items.take(3).map((item) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              '${item.quantity}x ${item.product.name}',
                              style: TextStyle(
                                color: isDark ? Colors.white : Colors.black87,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          Text(
                            '\$ ${item.totalPrice.toStringAsFixed(2)}',
                            style: TextStyle(
                              color: isDark ? Colors.white : Colors.black87,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    )),
                    if (items.length > 3)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          '+ ${items.length - 3} more items',
                          style: TextStyle(
                            color: isDark ? Colors.white60 : Colors.grey.shade600,
                            fontSize: 12,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _buildSummaryRow('Delivery Type', deliveryType, isDark),
              _buildSummaryRow('Payment Method', paymentMethod, isDark),
              const Divider(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total Amount',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : AppTheme.darkBrown,
                    ),
                  ),
                  Text(
                    '\$ ${totalAmount.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: isDark ? AppTheme.lightBrown : AppTheme.primaryBrown,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                'Do you need any modifications to your order?',
                style: TextStyle(
                  fontSize: 14,
                  color: isDark ? Colors.white70 : Colors.grey.shade700,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context, false),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        side: BorderSide(
                          color: isDark ? Colors.white38 : Colors.grey.shade400,
                        ),
                      ),
                      child: Text(
                        'Modify',
                        style: TextStyle(
                          color: isDark ? Colors.white70 : Colors.grey.shade700,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context, true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isDark ? AppTheme.lightBrown : AppTheme.primaryBrown,
                        foregroundColor: isDark ? AppTheme.darkBrown : Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: const Text(
                        'Confirm',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ) ?? false;
  }
  
  Widget _buildSummaryRow(String label, String value, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: isDark ? Colors.white60 : Colors.grey.shade600,
              fontSize: 14,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: isDark ? Colors.white : Colors.black87,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _createOrder(
    BuildContext context,
    AuthProvider authProvider,
    Address? address,
    String paymentMethod,
    String deliveryType,
    int minutes,
  ) async {
    if (!mounted) return;
    
    try {
      // Show beautiful loading
      final isDark = Theme.of(context).brightness == Brightness.dark;
      showDialog(
        context: context,
        barrierDismissible: false,
        barrierColor: Colors.black.withOpacity(0.7),
        builder: (context) => Center(
          child: Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDark
                    ? [AppTheme.darkBrown, AppTheme.primaryBrown]
                    : [Colors.white, Colors.white],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 30,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [
                        AppTheme.primaryBrown,
                        AppTheme.darkBrown,
                      ],
                    ),
                  ),
                  child: const CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    strokeWidth: 3,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Placing your order...',
                  style: TextStyle(
                    color: isDark ? Colors.white : AppTheme.primaryBrown,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Please wait',
                  style: TextStyle(
                    color: isDark ? Colors.white70 : Colors.grey.shade600,
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      final orderService = OrderService();
      
      // For takeaway, create a dummy address or handle it differently
      final orderAddress = address ??
          Address(
            id: 'takeaway',
            fullName: authProvider.user?.displayName ?? 'Customer',
            phoneNumber: authProvider.user?.phoneNumber ?? '',
            addressLine1: 'Store Pickup',
            city: 'Store',
            state: 'Store',
            zipCode: '00000',
            isDefault: false,
          );

      final orderId = await orderService.createOrder(
        userId: authProvider.user!.uid,
        items: widget.items,
        address: orderAddress,
        deliveryType: deliveryType,
        paymentMethod: paymentMethod,
      );

      if (!mounted || orderId.isEmpty) {
        if (mounted) {
          Navigator.pop(context); // Close loading dialog
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Failed to create order. Please try again.'),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }
      
      // Clear cart if this was a cart order (not buy now)
      if (!widget.isSingleItem && mounted) {
        Provider.of<CartProvider>(context, listen: false).clearCart();
      }
      
      if (!mounted) return;
      
      Navigator.pop(context); // Close loading dialog
      
      if (!mounted) return;
      
      // Get the order details
      Order? order;
      try {
        order = await orderService.getOrderById(authProvider.user!.uid, orderId);
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error retrieving order: ${e.toString()}'),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 3),
            ),
          );
          // Navigate back to home
          Navigator.of(context).popUntil((route) => route.isFirst);
        }
        return;
      }
      
      if (order == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Order created but could not retrieve order details. Please check your order history.'),
              backgroundColor: Colors.orange,
              duration: Duration(seconds: 3),
            ),
          );
          // Navigate back to home
          Navigator.of(context).popUntil((route) => route.isFirst);
        }
        return;
      }

      // Navigate to order confirmation screen
      if (mounted && order != null) {
        // Clear navigation stack and push order confirmation
        Navigator.pushAndRemoveUntil(
          context,
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                OrderConfirmationScreen(
              orderId: orderId,
              order: order!, // We've already checked it's not null above
              deliveryType: deliveryType,
              minutes: minutes,
            ),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(
                opacity: animation,
                child: child,
              );
            },
            transitionDuration: const Duration(milliseconds: 500),
          ),
          (route) => route.isFirst, // Keep only the first route (home/main)
        );
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context); // Close loading
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error creating order: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}

