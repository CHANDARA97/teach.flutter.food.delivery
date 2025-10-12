class PaymentService {
  static const String baseUrl = 'https://api.payments.com';

  // Mock payment methods
  static final List<Map<String, dynamic>> _paymentMethods = [
    {
      'id': 'card_1',
      'type': 'credit_card',
      'name': 'Visa ending in 1234',
      'last4': '1234',
      'brand': 'visa',
      'expiryMonth': 12,
      'expiryYear': 2025,
      'isDefault': true,
    },
    {
      'id': 'card_2',
      'type': 'credit_card',
      'name': 'Mastercard ending in 5678',
      'last4': '5678',
      'brand': 'mastercard',
      'expiryMonth': 8,
      'expiryYear': 2026,
      'isDefault': false,
    },
  ];

  Future<List<Map<String, dynamic>>> getPaymentMethods() async {
    try {
      await Future.delayed(const Duration(milliseconds: 500));
      return List.from(_paymentMethods);
    } catch (e) {
      throw Exception('Failed to load payment methods: $e');
    }
  }

  Future<Map<String, dynamic>> addPaymentMethod({
    required String cardNumber,
    required String expiryMonth,
    required String expiryYear,
    required String cvc,
    required String cardholderName,
  }) async {
    try {
      await Future.delayed(const Duration(milliseconds: 1000));

      // Validate card number (basic validation)
      if (cardNumber.length < 13 || cardNumber.length > 19) {
        throw Exception('Invalid card number');
      }

      // Determine card brand
      String brand = 'unknown';
      if (cardNumber.startsWith('4')) {
        brand = 'visa';
      } else if (cardNumber.startsWith('5') || cardNumber.startsWith('2')) {
        brand = 'mastercard';
      } else if (cardNumber.startsWith('3')) {
        brand = 'amex';
      }

      final newCard = {
        'id': 'card_${DateTime.now().millisecondsSinceEpoch}',
        'type': 'credit_card',
        'name':
            '$brand ending in ${cardNumber.substring(cardNumber.length - 4)}',
        'last4': cardNumber.substring(cardNumber.length - 4),
        'brand': brand,
        'expiryMonth': int.parse(expiryMonth),
        'expiryYear': int.parse(expiryYear),
        'isDefault': _paymentMethods.isEmpty,
      };

      _paymentMethods.add(newCard);
      return newCard;
    } catch (e) {
      throw Exception('Failed to add payment method: $e');
    }
  }

  Future<bool> removePaymentMethod(String paymentMethodId) async {
    try {
      await Future.delayed(const Duration(milliseconds: 500));

      final index = _paymentMethods.indexWhere(
        (method) => method['id'] == paymentMethodId,
      );
      if (index == -1) {
        throw Exception('Payment method not found');
      }

      _paymentMethods.removeAt(index);
      return true;
    } catch (e) {
      throw Exception('Failed to remove payment method: $e');
    }
  }

  Future<Map<String, dynamic>> setDefaultPaymentMethod(
    String paymentMethodId,
  ) async {
    try {
      await Future.delayed(const Duration(milliseconds: 400));

      // Set all methods to non-default
      for (var method in _paymentMethods) {
        method['isDefault'] = false;
      }

      // Set the selected method as default
      final method = _paymentMethods.firstWhere(
        (method) => method['id'] == paymentMethodId,
        orElse: () => throw Exception('Payment method not found'),
      );

      method['isDefault'] = true;
      return method;
    } catch (e) {
      throw Exception('Failed to set default payment method: $e');
    }
  }

  Future<Map<String, dynamic>> processPayment({
    required String paymentMethodId,
    required double amount,
    required String currency,
    required String orderId,
  }) async {
    try {
      await Future.delayed(const Duration(milliseconds: 2000));

      // Find payment method
      final paymentMethod = _paymentMethods.firstWhere(
        (method) => method['id'] == paymentMethodId,
        orElse: () => throw Exception('Payment method not found'),
      );

      // Simulate payment processing
      final random = DateTime.now().millisecondsSinceEpoch % 100;

      // 5% chance of payment failure for simulation
      if (random < 5) {
        throw Exception('Payment declined by your bank');
      }

      return {
        'id': 'payment_${DateTime.now().millisecondsSinceEpoch}',
        'status': 'succeeded',
        'amount': amount,
        'currency': currency,
        'orderId': orderId,
        'paymentMethod': paymentMethod,
        'createdAt': DateTime.now().toIso8601String(),
      };
    } catch (e) {
      throw Exception('Payment failed: $e');
    }
  }

  Future<Map<String, dynamic>> refundPayment({
    required String paymentId,
    required double amount,
    String? reason,
  }) async {
    try {
      await Future.delayed(const Duration(milliseconds: 1500));

      return {
        'id': 'refund_${DateTime.now().millisecondsSinceEpoch}',
        'status': 'succeeded',
        'amount': amount,
        'paymentId': paymentId,
        'reason': reason ?? 'Order cancelled',
        'createdAt': DateTime.now().toIso8601String(),
      };
    } catch (e) {
      throw Exception('Refund failed: $e');
    }
  }

  bool isCardNumberValid(String cardNumber) {
    // Remove spaces and dashes
    cardNumber = cardNumber.replaceAll(RegExp(r'[\s-]'), '');

    // Check length
    if (cardNumber.length < 13 || cardNumber.length > 19) {
      return false;
    }

    // Check if all characters are digits
    if (!RegExp(r'^\d+$').hasMatch(cardNumber)) {
      return false;
    }

    // Luhn algorithm for card validation
    int sum = 0;
    bool alternate = false;

    for (int i = cardNumber.length - 1; i >= 0; i--) {
      int digit = int.parse(cardNumber[i]);

      if (alternate) {
        digit *= 2;
        if (digit > 9) {
          digit = (digit % 10) + 1;
        }
      }

      sum += digit;
      alternate = !alternate;
    }

    return sum % 10 == 0;
  }

  bool isExpiryDateValid(String month, String year) {
    try {
      final now = DateTime.now();
      final expiryMonth = int.parse(month);
      final expiryYear = int.parse(year);

      // Check valid month
      if (expiryMonth < 1 || expiryMonth > 12) {
        return false;
      }

      // Check if not expired
      final expiryDate = DateTime(expiryYear, expiryMonth + 1, 0);
      return expiryDate.isAfter(now);
    } catch (e) {
      return false;
    }
  }

  bool isCvcValid(String cvc, String cardBrand) {
    if (cardBrand.toLowerCase() == 'amex') {
      return cvc.length == 4 && RegExp(r'^\d{4}$').hasMatch(cvc);
    } else {
      return cvc.length == 3 && RegExp(r'^\d{3}$').hasMatch(cvc);
    }
  }
}
