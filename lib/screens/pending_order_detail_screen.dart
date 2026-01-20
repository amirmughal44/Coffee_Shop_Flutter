import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import '../models/order.dart';
import '../services/order_service.dart';
import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';
import 'customization_screen.dart';
import '../models/cart_item.dart';
import '../providers/cart_provider.dart';
import '../models/coffee_customization.dart';

class PendingOrderDetailScreen extends StatefulWidget {
  final Order order;
  final String orderId;
  final int? minutes;

  const PendingOrderDetailScreen({
    super.key,
    required this.order,
    required this.orderId,
    this.minutes,
  });

  @override
  State<PendingOrderDetailScreen> createState() => _PendingOrderDetailScreenState();
}

class _PendingOrderDetailScreenState extends State<PendingOrderDetailScreen> {
  Timer? _timer;
  int _remainingSeconds = 0;
  int _modificationWindowSeconds = 60;
  bool _canModify = true;
  final _orderService = OrderService();

  @override
  void initState() {
    super.initState();
    // Calculate remaining time
    final totalMinutes = widget.minutes ?? widget.order.estimatedMinutes;
    final orderAge = DateTime.now().difference(widget.order.orderDate).inSeconds;
    final totalSeconds = totalMinutes * 60;
    _remainingSeconds = (totalSeconds - orderAge).clamp(0, totalSeconds);
    
    // Calculate modification window
    final orderAgeForModify = DateTime.now().difference(widget.order.orderDate).inSeconds;
    _modificationWindowSeconds = (60 - orderAgeForModify).clamp(0, 60);
    _canModify = _modificationWindowSeconds > 0;
    
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          // Update modification window
          final orderAge = DateTime.now().difference(widget.order.orderDate).inSeconds;
          _modificationWindowSeconds = (60 - orderAge).clamp(0, 60);
          _canModify = _modificationWindowSeconds > 0;
          
          // Update remaining time
          final totalMinutes = widget.minutes ?? widget.order.estimatedMinutes;
          final totalSeconds = totalMinutes * 60;
          _remainingSeconds = (totalSeconds - orderAge).clamp(0, totalSeconds);
          
          // Auto-complete when timer ends
          if (_remainingSeconds <= 0 && widget.order.status == OrderStatus.pending) {
            _timer?.cancel();
            final authProvider = Provider.of<AuthProvider>(context, listen: false);
            if (authProvider.user?.uid != null) {
              _orderService.updateOrderStatus(
                authProvider.user!.uid,
                widget.orderId,
                OrderStatus.completed,
              );
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Row(
                      children: [
                        Icon(Icons.check_circle, color: Colors.white),
                        SizedBox(width: 12),
                        Text('Your order is ready!'),
                      ],
                    ),
                    backgroundColor: Colors.green,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
                Navigator.pop(context);
              }
            }
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  Future<void> _cancelOrder() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel Order?'),
        content: const Text('Are you sure you want to cancel this order?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('No'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Yes, Cancel', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      if (authProvider.user?.uid != null) {
        await _orderService.updateOrderStatus(
          authProvider.user!.uid,
          widget.orderId,
          OrderStatus.cancelled,
        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Order cancelled successfully'),
              backgroundColor: Colors.orange,
            ),
          );
          Navigator.pop(context);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      backgroundColor: isDark ? AppTheme.darkBrown : AppTheme.cream,
      appBar: AppBar(
        title: const Text(
          'Order Details',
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
            // Status Badge
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(color: Colors.orange, width: 2),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.access_time, color: Colors.orange, size: 20),
                    const SizedBox(width: 8),
                    const Text(
                      'Preparing',
                      style: TextStyle(
                        color: Colors.orange,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            
            // Timer Card
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppTheme.primaryBrown,
                    AppTheme.darkBrown,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryBrown.withOpacity(0.4),
                    blurRadius: 20,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: Column(
                children: [
                  Text(
                    widget.order.deliveryType == DeliveryType.homeDelivery
                        ? 'Estimated Arrival Time'
                        : 'Estimated Ready Time',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _formatTime(_remainingSeconds),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 56,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 3,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${(widget.minutes ?? widget.order.estimatedMinutes)} minutes total',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            
            // Modification Window
            if (_canModify)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.blue, width: 1.5),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.blue, size: 24),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'You can modify this order within ${_formatTime(_modificationWindowSeconds)}',
                            style: const TextStyle(
                              color: Colors.blue,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              )
            else
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey, width: 1.5),
                ),
                child: Row(
                  children: [
                    Icon(Icons.lock, color: Colors.grey, size: 24),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'Order is now being prepared and cannot be modified',
                        style: TextStyle(
                          color: Colors.grey,
                          fontWeight: FontWeight.w500,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 24),
            
            // Order Items
            Text(
              'Order Items',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : AppTheme.darkBrown,
              ),
            ),
            const SizedBox(height: 12),
            ...widget.order.items.map((item) => _buildOrderItemCard(item, isDark)),
            const SizedBox(height: 24),
            
            // Order Info
            _buildInfoCard('Order Type', widget.order.deliveryTypeText, isDark),
            const SizedBox(height: 12),
            _buildInfoCard('Payment Method', widget.order.paymentMethod, isDark),
            const SizedBox(height: 12),
            _buildInfoCard('Total Amount', '\$ ${widget.order.totalAmount.toStringAsFixed(2)}', isDark, isHighlighted: true),
            const SizedBox(height: 32),
            
            // Action Buttons
            if (_canModify) ...[
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        // Navigate to customization screen to edit
                        final firstItem = widget.order.items.first;
                        if (mounted) {
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => CustomizationScreen(
                                coffee: firstItem.product,
                                quantity: firstItem.quantity,
                                isOrderEdit: true,
                                initialCustomization: firstItem.customization,
                              ),
                            ),
                          );
                          
                          // After editing, update the order if result is not null
                          if (result != null && result is CoffeeCustomization && mounted) {
                            final updatedItem = CartItem(
                              id: firstItem.id,
                              product: firstItem.product,
                              customization: result,
                              quantity: firstItem.quantity,
                            );
                            
                            // Update order with new item
                            final success = await _orderService.updateOrderItems(
                              Provider.of<AuthProvider>(context, listen: false).user!.uid,
                              widget.orderId,
                              [updatedItem],
                            );
                            
                            if (success && mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Order updated successfully'),
                                  backgroundColor: Colors.green,
                                ),
                              );
                              Navigator.pop(context);
                            }
                          }
                          }
                      },
                      icon: const Icon(Icons.edit),
                      label: const Text('Edit Order'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        side: BorderSide(color: AppTheme.primaryBrown, width: 2),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _cancelOrder,
                      icon: const Icon(Icons.cancel),
                      label: const Text('Cancel Order'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                  ),
                ],
              ),
            ] else ...[
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: null,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text(
                    'Order Cannot Be Modified',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildOrderItemCard(CartItem item, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey.shade800 : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Coffee Image
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Colors.brown.shade200,
              borderRadius: BorderRadius.circular(12),
            ),
            child: item.product.imageUrl.isNotEmpty
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: _buildProductImage(item.product.imageUrl),
                  )
                : Icon(Icons.local_cafe, color: AppTheme.primaryBrown),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.product.name,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : AppTheme.darkBrown,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Quantity: ${item.quantity}',
                  style: TextStyle(
                    color: isDark ? Colors.white70 : Colors.grey.shade600,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '\$ ${item.totalPrice.toStringAsFixed(2)}',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: isDark ? AppTheme.lightBrown : AppTheme.primaryBrown,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(String label, String value, bool isDark, {bool isHighlighted = false}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey.shade800 : Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: isDark ? Colors.white70 : Colors.grey.shade600,
              fontSize: 14,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: isHighlighted
                  ? (isDark ? AppTheme.lightBrown : AppTheme.primaryBrown)
                  : (isDark ? Colors.white : AppTheme.darkBrown),
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductImage(String imageUrl) {
    if (imageUrl.startsWith('assets/')) {
      return Image.asset(imageUrl, fit: BoxFit.cover);
    }

    if (imageUrl.startsWith('http://') || imageUrl.startsWith('https://')) {
      return Image.network(imageUrl, fit: BoxFit.cover);
    }

    final filePath = imageUrl.replaceFirst('file://', '');
    return Image.file(File(filePath), fit: BoxFit.cover);
  }

}

