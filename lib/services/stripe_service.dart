import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:flutter/material.dart';

class StripeService {
  // Stripe Configuration
  static const String publishableKey = 'pk_test_51Sp8cRRtZLU7UMsmnouP0v9sqCc0Z50CRX1NLWXQPEC2gy7owwVUYP40IrhsvgBb5bgn68R8XlaKS6mqytAcL4zU00IhhVlAtK';
  // ⚠️ SECRET KEY MUST BE ON BACKEND ONLY - DO NOT USE IN FLUTTER APP
  // static const String secretKey = 'sk_test_...'; // NEVER expose this!
  
  /// Initialize Stripe
  static Future<void> initialize() async {
    try {
      Stripe.publishableKey = publishableKey;
      await Stripe.instance.applySettings();
      debugPrint('✅ Stripe initialized successfully');
    } catch (e) {
      debugPrint('❌ Failed to initialize Stripe: $e');
      throw Exception('Failed to initialize Stripe: $e');
    }
  }
  
  /// Create payment intent (this should be done on backend in production)
  /// For now, this is a placeholder - you'll need a backend endpoint
  static Future<Map<String, dynamic>> createPaymentIntent({
    required double amount,
    required String currency,
  }) async {
    // TODO: Call your backend API to create payment intent
    // Backend should use the secret key to create payment intent
    // and return the client secret
    
    throw UnimplementedError(
      'Payment intent creation must be implemented on backend.\n'
      'Create an endpoint that uses the Stripe secret key to create payment intents.'
    );
  }
  
  /// Present payment sheet
  static Future<bool> presentPaymentSheet({
    required String clientSecret,
    required String merchantDisplayName,
  }) async {
    try {
      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: clientSecret,
          merchantDisplayName: merchantDisplayName,
          style: ThemeMode.system,
        ),
      );
      
      await Stripe.instance.presentPaymentSheet();
      debugPrint('✅ Payment successful');
      return true;
    } on StripeException catch (e) {
      debugPrint('❌ Stripe error: ${e.error.localizedMessage}');
      return false;
    } catch (e) {
      debugPrint('❌ Payment failed: $e');
      return false;
    }
  }
  
  /// Validate card number
  static bool isValidCardNumber(String cardNumber) {
    if (cardNumber.isEmpty) return false;
    
    // Remove spaces
    cardNumber = cardNumber.replaceAll(' ', '');
    
    // Check length (13-19 digits for most cards)
    if (cardNumber.length < 13 || cardNumber.length > 19) return false;
    
    // Luhn algorithm
    int sum = 0;
    bool alternate = false;
    
    for (int i = cardNumber.length - 1; i >= 0; i--) {
      int digit = int.tryParse(cardNumber[i]) ?? 0;
      
      if (alternate) {
        digit *= 2;
        if (digit > 9) digit -= 9;
      }
      
      sum += digit;
      alternate = !alternate;
    }
    
    return sum % 10 == 0;
  }
  
  /// Validate expiry date (MM/YY format)
  static bool isValidExpiryDate(String expiry) {
    if (expiry.isEmpty) return false;
    
    final parts = expiry.split('/');
    if (parts.length != 2) return false;
    
    final month = int.tryParse(parts[0]);
    final year = int.tryParse(parts[1]);
    
    if (month == null || year == null) return false;
    if (month < 1 || month > 12) return false;
    
    // Get current date
    final now = DateTime.now();
    final currentYear = now.year % 100; // Last 2 digits
    final currentMonth = now.month;
    
    // Check if card is expired
    if (year < currentYear) return false;
    if (year == currentYear && month < currentMonth) return false;
    
    return true;
  }
  
  /// Validate CVV
  static bool isValidCVV(String cvv) {
    if (cvv.isEmpty) return false;
    return cvv.length == 3 || cvv.length == 4;
  }
  
  /// Format card number with spaces
  static String formatCardNumber(String cardNumber) {
    cardNumber = cardNumber.replaceAll(' ', '');
    final buffer = StringBuffer();
    
    for (int i = 0; i < cardNumber.length; i++) {
      if (i > 0 && i % 4 == 0) {
        buffer.write(' ');
      }
      buffer.write(cardNumber[i]);
    }
    
    return buffer.toString();
  }
  
  /// Format expiry date (MM/YY)
  static String formatExpiryDate(String expiry) {
    expiry = expiry.replaceAll('/', '');
    
    if (expiry.length >= 2) {
      return '${expiry.substring(0, 2)}/${expiry.substring(2)}';
    }
    
    return expiry;
  }
  
  /// Get card type from number
  static String getCardType(String cardNumber) {
    cardNumber = cardNumber.replaceAll(' ', '');
    
    if (cardNumber.isEmpty) return 'Unknown';
    
    // Visa
    if (cardNumber.startsWith('4')) return 'Visa';
    
    // Mastercard
    if (cardNumber.startsWith(RegExp(r'5[1-5]'))) return 'Mastercard';
    
    // American Express
    if (cardNumber.startsWith(RegExp(r'3[47]'))) return 'American Express';
    
    // Discover
    if (cardNumber.startsWith('6011') || cardNumber.startsWith('65')) {
      return 'Discover';
    }
    
    return 'Unknown';
  }
}
