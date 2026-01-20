import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import '../models/order.dart';
import '../services/order_service.dart';
import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';

class TrackOrderScreen extends StatefulWidget {
  final String orderId;
  final Order order;
  final int remainingSeconds;
  final String? deliveryType;
  final int? minutes;
  final String token;

  const TrackOrderScreen({
    super.key,
    required this.orderId,
    required this.order,
    required this.remainingSeconds,
    this.deliveryType,
    this.minutes,
    required this.token,
  });

  @override
  State<TrackOrderScreen> createState() => _TrackOrderScreenState();
}

class _TrackOrderScreenState extends State<TrackOrderScreen> {
  Timer? _timer;
  int _remainingSeconds = 0;
  final _orderService = OrderService();

  @override
  void initState() {
    super.initState();
    _remainingSeconds = widget.remainingSeconds;
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          if (_remainingSeconds > 0) {
            _remainingSeconds--;
          } else {
            _timer?.cancel();
            // Auto-update order status to completed
            final authProvider = Provider.of<AuthProvider>(context, listen: false);
            if (authProvider.user?.uid != null) {
              _orderService.updateOrderStatus(
                authProvider.user!.uid,
                widget.orderId,
                OrderStatus.completed,
              );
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

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      backgroundColor: isDark ? AppTheme.darkBrown : AppTheme.cream,
      appBar: AppBar(
        title: const Text(
          'Track Order',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
        elevation: 0,
        backgroundColor: isDark ? AppTheme.darkBrown : AppTheme.darkBrown,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Timer Display
              Container(
                padding: const EdgeInsets.all(40),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.primaryBrown,
                      AppTheme.darkBrown,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primaryBrown.withOpacity(0.4),
                      blurRadius: 30,
                      spreadRadius: 10,
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.timer_outlined,
                      size: 48,
                      color: Colors.white,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      _formatTime(_remainingSeconds),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 56,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 3,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      widget.order.deliveryType == DeliveryType.homeDelivery
                          ? 'Estimated arrival time'
                          : 'Estimated ready time',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
              // Order Info Card
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: isDark ? Colors.grey.shade800 : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Order #${widget.orderId.substring(0, 8)}',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : AppTheme.darkBrown,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildInfoRow(
                      'Status',
                      widget.order.statusText,
                      isDark,
                    ),
                    const Divider(height: 24),
                    _buildInfoRow(
                      'Delivery Type',
                      widget.order.deliveryTypeText,
                      isDark,
                    ),
                    if (widget.token.isNotEmpty) ...[
                      const Divider(height: 24),
                      _buildInfoRow(
                        'Token Number',
                        widget.token,
                        isDark,
                        isHighlighted: true,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, bool isDark, {bool isHighlighted = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            color: isDark ? Colors.white70 : Colors.grey.shade600,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: isHighlighted
                ? AppTheme.primaryBrown
                : (isDark ? Colors.white : AppTheme.darkBrown),
          ),
        ),
      ],
    );
  }
}

