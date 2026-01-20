import 'package:flutter/material.dart';
import 'card_payment_screen.dart';
import '../theme/app_theme.dart';

class PaymentScreen extends StatefulWidget {
  final double totalAmount;
  final Function(String) onPaymentSelected;

  const PaymentScreen({
    super.key,
    required this.totalAmount,
    required this.onPaymentSelected,
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  String? _selectedPaymentMethod;

  final List<Map<String, dynamic>> _paymentMethods = [
    {
      'name': 'Cash on Delivery',
      'icon': Icons.money,
      'available': true,
      'description': 'Pay when you receive your order',
      'type': 'cash',
    },
    {
      'name': 'Credit/Debit Card',
      'icon': Icons.credit_card,
      'available': true,
      'description': 'Pay securely with Stripe',
      'type': 'card',
    },
  ];

  @override
  void initState() {
    super.initState();
    // Auto-select Cash on Delivery
    _selectedPaymentMethod = 'Cash on Delivery';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : AppTheme.cream, // Explicit Background
      appBar: AppBar(
        title: const Text(
          'Select Payment Method',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: isDark ? const Color(0xFF1E1E1E) : AppTheme.darkBrown,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Total Amount Card
          Container(
            margin: const EdgeInsets.all(20),
            padding: const EdgeInsets.all(20),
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
                  color: AppTheme.primaryBrown.withOpacity(0.3),
                  blurRadius: 15,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Total Amount',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white70,
                  ),
                ),
                Text(
                  '\$ ${widget.totalAmount.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ),
          
          // Payment Methods List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: _paymentMethods.length,
              itemBuilder: (context, index) {
                final method = _paymentMethods[index];
                final isSelected = _selectedPaymentMethod == method['name'];
                final isAvailable = method['available'] as bool;

                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: isDark 
                        ? (isSelected ? const Color(0xFF2C1E18) : const Color(0xFF1E1E1E)) // Distinct Dark Cards
                        : (isSelected ? AppTheme.primaryBrown.withOpacity(0.05) : Colors.white),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isSelected
                          ? (isDark ? AppTheme.lightBrown : AppTheme.primaryBrown)
                          : (isDark ? Colors.white10 : Colors.grey.shade200),
                      width: isSelected ? 2 : 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(isDark ? 0.3 : 0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: isAvailable
                          ? () async {
                              if (method['type'] == 'card') {
                                // Navigate to card payment screen
                                final result = await Navigator.push<bool>(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => CardPaymentScreen(
                                      totalAmount: widget.totalAmount,
                                      onPaymentComplete: (success, error) {
                                        if (success) {
                                          widget.onPaymentSelected('Credit/Debit Card');
                                        }
                                      },
                                    ),
                                  ),
                                );
                                if (result == true && mounted) {
                                  Navigator.pop(context, 'Credit/Debit Card');
                                  return;
                                }
                              } else {
                                setState(() {
                                  _selectedPaymentMethod = method['name'];
                                });
                              }
                            }
                          : null,
                      borderRadius: BorderRadius.circular(20),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                        child: Row(
                          children: [
                            // Icon Container
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: isSelected 
                                    ? (isDark ? AppTheme.lightBrown.withOpacity(0.2) : AppTheme.primaryBrown.withOpacity(0.1))
                                    : (isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade100),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                method['icon'],
                                color: isSelected
                                    ? (isDark ? AppTheme.lightBrown : AppTheme.primaryBrown)
                                    : (isDark ? Colors.white70 : Colors.grey.shade600),
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 16),
                            // Text Info
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    method['name'],
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                                      color: isDark ? Colors.white : Colors.black87,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    method['description'],
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: isDark ? Colors.white60 : Colors.grey.shade600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            // Selection Indicator
                            if (isSelected)
                              Icon(
                                Icons.check_circle_rounded,
                                color: isDark ? AppTheme.lightBrown : AppTheme.primaryBrown,
                                size: 28,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          
          // Continue Button
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(isDark ? 0.3 : 0.05),
                  blurRadius: 20,
                  offset: const Offset(0, -5),
                ),
              ],
              borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
            ),
            child: SafeArea(
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _selectedPaymentMethod != null
                      ? () {
                          widget.onPaymentSelected(_selectedPaymentMethod!);
                          Navigator.pop(context, _selectedPaymentMethod!);
                        }
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.lightBrown, // Always gold/brown for button
                    foregroundColor: AppTheme.darkBrown,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shadowColor: AppTheme.lightBrown.withOpacity(0.4),
                    elevation: 5,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'Confirm Payment',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

