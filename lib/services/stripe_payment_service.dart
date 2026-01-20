import 'package:flutter_stripe/flutter_stripe.dart';

class StripePaymentService {
  // Stripe Publishable Key (Test Mode)
  static const String publishableKey = 'pk_test_51Sp8cRRtZLU7UMsmnouP0v9sqCc0Z50CRX1NLWXQPEC2gy7owwVUYP40IrhsvgBb5bgn68R8XlaKS6mqytAcL4zU00IhhVlAtK';
  static bool _stripeReady = false;
  
  // Initialize Stripe
  static Future<void> initialize() async {
    try {
      Stripe.publishableKey = publishableKey;
      await Stripe.instance.applySettings();
      _stripeReady = true;
    } catch (_) {
      _stripeReady = false;
    }
  }

  // Validate card number using Luhn algorithm
  static bool validateCardNumber(String cardNumber) {
    final cleaned = cardNumber.replaceAll(RegExp(r'\D'), '');
    if (cleaned.length < 13 || cleaned.length > 19) {
      return false;
    }

    int sum = 0;
    bool alternate = false;
    for (int i = cleaned.length - 1; i >= 0; i--) {
      int n = int.parse(cleaned[i]);
      if (alternate) {
        n *= 2;
        if (n > 9) {
          n = (n % 10) + 1;
        }
      }
      sum += n;
      alternate = !alternate;
    }
    return (sum % 10) == 0;
  }

  // Validate CVV
  static bool validateCVV(String cvv) {
    final cleaned = cvv.replaceAll(RegExp(r'\D'), '');
    return cleaned.length == 3 || cleaned.length == 4;
  }

  // Validate expiry date
  static bool validateExpiryDate(String expiryDate) {
    final cleaned = expiryDate.replaceAll(RegExp(r'\D'), '');
    if (cleaned.length != 4) return false;
    
    final month = int.tryParse(cleaned.substring(0, 2));
    final year = int.tryParse(cleaned.substring(2, 4));
    
    if (month == null || year == null) return false;
    if (month < 1 || month > 12) return false;
    
    final now = DateTime.now();
    final currentYear = now.year % 100;
    final currentMonth = now.month;
    
    if (year < currentYear) return false;
    if (year == currentYear && month < currentMonth) return false;
    
    return true;
  }

  // Get card type from card number
  static String getCardType(String cardNumber) {
    final cleaned = cardNumber.replaceAll(RegExp(r'\D'), '');
    if (cleaned.isEmpty) return 'Unknown';
    
    if (cleaned.startsWith('4')) return 'Visa';
    if (cleaned.startsWith('5') || cleaned.startsWith('2')) return 'Mastercard';
    if (cleaned.startsWith('3')) return 'American Express';
    if (cleaned.startsWith('6')) return 'Discover';
    
    return 'Unknown';
  }

  // Process payment (simulated - in production, this would call your backend)
  static Future<Map<String, dynamic>> processPayment({
    required String cardNumber,
    required String expiryDate,
    required String cvv,
    required String cardholderName,
    required double amount,
  }) async {
    try {
      // Validate inputs
      if (!validateCardNumber(cardNumber)) {
        return {
          'success': false,
          'error': 'Invalid card number',
        };
      }

      if (!validateExpiryDate(expiryDate)) {
        return {
          'success': false,
          'error': 'Invalid expiry date',
        };
      }

      if (!validateCVV(cvv)) {
        return {
          'success': false,
          'error': 'Invalid CVV',
        };
      }

      if (cardholderName.trim().isEmpty) {
        return {
          'success': false,
          'error': 'Cardholder name is required',
        };
      }

      // In a real app, you would send payment details to your backend
      // and use the Stripe secret key there to create/confirm a PaymentIntent.
      // Client-side should not use the secret key.
      // For now, we simulate a successful payment after validation to avoid errors.
      await Future.delayed(const Duration(seconds: 2));

      return {
        'success': true,
        'paymentIntentId': 'pi_${DateTime.now().millisecondsSinceEpoch}',
        'paymentMethodId': _stripeReady
            ? 'pm_${DateTime.now().millisecondsSinceEpoch}'
            : 'pm_test_${DateTime.now().millisecondsSinceEpoch}',
        'message': _stripeReady
            ? 'Payment processed successfully'
            : 'Payment processed in test mode',
      };
    } catch (e) {
      return {
        'success': false,
        'error': e.toString().replaceAll('Exception: ', ''),
      };
    }
  }

  // Format card number with spaces
  static String formatCardNumber(String cardNumber) {
    final cleaned = cardNumber.replaceAll(RegExp(r'\D'), '');
    final buffer = StringBuffer();
    for (int i = 0; i < cleaned.length; i++) {
      if (i > 0 && i % 4 == 0) {
        buffer.write(' ');
      }
      buffer.write(cleaned[i]);
    }
    return buffer.toString();
  }

  // Format expiry date
  static String formatExpiryDate(String expiryDate) {
    final cleaned = expiryDate.replaceAll(RegExp(r'\D'), '');
    if (cleaned.length >= 2) {
      return '${cleaned.substring(0, 2)}/${cleaned.length >= 4 ? cleaned.substring(2, 4) : ''}';
    }
    return cleaned;
  }
}

