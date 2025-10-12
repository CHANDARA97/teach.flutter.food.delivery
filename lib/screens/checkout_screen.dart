import 'package:flutter/material.dart';
import '../providers/cart_provider.dart';
import '../providers/order_provider.dart';
import '../services/payment_service.dart';
import '../services/location_service.dart';
import '../models/address.dart';
import '../widgets/location_selector.dart';
import 'order_tracking_screen.dart';

class CheckoutScreen extends StatefulWidget {
  final CartProvider cartProvider;

  const CheckoutScreen({super.key, required this.cartProvider});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final PaymentService _paymentService = PaymentService();
  final LocationService _locationService = LocationService.instance;
  final OrderProvider _orderProvider = OrderProvider();
  final TextEditingController _instructionsController = TextEditingController();

  List<Map<String, dynamic>> _paymentMethods = [];
  String? _selectedPaymentMethodId;
  bool _isLoading = false;
  String? _errorMessage;
  bool _isLoadingPayments = false;
  Address? _selectedAddress;

  @override
  void initState() {
    super.initState();
    _loadPaymentMethods();
    _loadCurrentLocation();
  }

  @override
  void dispose() {
    _instructionsController.dispose();
    super.dispose();
  }

  Future<void> _loadPaymentMethods() async {
    setState(() {
      _isLoadingPayments = true;
    });

    try {
      final methods = await _paymentService.getPaymentMethods();
      if (mounted) {
        setState(() {
          _paymentMethods = methods;
          _selectedPaymentMethodId = methods.firstWhere(
            (method) => method['isDefault'] == true,
            orElse: () => methods.isNotEmpty ? methods.first : {},
          )['id'];
          _isLoadingPayments = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Failed to load payment methods: $e';
          _isLoadingPayments = false;
        });
      }
    }
  }

  Future<void> _loadCurrentLocation() async {
    try {
      final position = await _locationService.getCurrentLocation();
      if (position != null) {
        final address = await _locationService.getCurrentAddress(
          position.latitude,
          position.longitude,
        );
        if (mounted) {
          setState(() {
            _selectedAddress = Address(
              id: DateTime.now().millisecondsSinceEpoch.toString(),
              label: 'Current Location',
              address: address,
              latitude: position.latitude,
              longitude: position.longitude,
              isDefault: true,
            );
          });
        }
      }
    } catch (e) {
      // Continue without location
      debugPrint('Failed to get current location: $e');
    }
  }

  Future<void> _placeOrder() async {
    if (!_validateForm()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Process payment first
      final selectedPaymentMethod = _paymentMethods.firstWhere(
        (method) => method['id'] == _selectedPaymentMethodId,
      );

      final paymentResult = await _paymentService.processPayment(
        paymentMethodId: _selectedPaymentMethodId!,
        amount: widget.cartProvider.total,
        currency: 'USD',
        orderId: 'temp_order_${DateTime.now().millisecondsSinceEpoch}',
      );

      if (paymentResult['status'] != 'succeeded') {
        throw Exception('Payment failed');
      }

      // Create order
      final order = await _orderProvider.createOrder(
        restaurantId: widget.cartProvider.currentRestaurant!.id,
        restaurantName: widget.cartProvider.currentRestaurant!.name,
        items: widget.cartProvider.items,
        deliveryAddress: _selectedAddress?.address ?? 'No address selected',
        paymentMethod: selectedPaymentMethod['name'],
        specialInstructions: _instructionsController.text.trim().isEmpty
            ? null
            : _instructionsController.text.trim(),
      );

      if (order != null) {
        // Clear cart
        await widget.cartProvider.clearCart();

        // Navigate to order tracking
        if (mounted) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              builder: (context) => OrderTrackingScreen(
                orderId: order.id,
                orderProvider: _orderProvider,
              ),
            ),
            (route) => route.isFirst,
          );
        }
      } else {
        throw Exception('Failed to create order');
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  bool _validateForm() {
    if (_selectedAddress == null) {
      setState(() {
        _errorMessage = 'Please select a delivery address';
      });
      return false;
    }

    if (_selectedPaymentMethodId == null) {
      setState(() {
        _errorMessage = 'Please select a payment method';
      });
      return false;
    }

    return true;
  }

  void _showAddPaymentMethodDialog() {
    showDialog(
      context: context,
      builder: (context) => _AddPaymentMethodDialog(
        paymentService: _paymentService,
        onPaymentMethodAdded: _loadPaymentMethods,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Checkout'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Order Summary Card
            _buildOrderSummaryCard(),
            const SizedBox(height: 16),

            // Delivery Address
            _buildDeliveryAddressCard(),
            const SizedBox(height: 16),

            // Payment Method
            _buildPaymentMethodCard(),
            const SizedBox(height: 16),

            // Special Instructions
            _buildSpecialInstructionsCard(),
            const SizedBox(height: 16),

            // Error Message
            if (_errorMessage != null)
              Container(
                padding: const EdgeInsets.all(16),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.red[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red[200]!),
                ),
                child: Row(
                  children: [
                    Icon(Icons.error_outline, color: Colors.red[600]),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _errorMessage!,
                        style: TextStyle(color: Colors.red[700]),
                      ),
                    ),
                  ],
                ),
              ),

            // Place Order Button
            ElevatedButton(
              onPressed: _isLoading || _isLoadingPayments ? null : _placeOrder,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: _isLoading
                  ? const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        ),
                        SizedBox(width: 8),
                        Text('Processing Order...'),
                      ],
                    )
                  : Text(
                      'Place Order • \$${widget.cartProvider.total.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderSummaryCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Order Summary',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text(
              widget.cartProvider.currentRestaurant!.name,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            ...widget.cartProvider.items.map(
              (item) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  children: [
                    Text('${item.quantity}x '),
                    Expanded(child: Text(item.foodItem.name)),
                    Text('\$${item.totalPrice.toStringAsFixed(2)}'),
                  ],
                ),
              ),
            ),
            const Divider(),
            _buildSummaryRow('Subtotal', widget.cartProvider.subtotal),
            _buildSummaryRow('Delivery Fee', widget.cartProvider.deliveryFee),
            _buildSummaryRow('Tax & Fees', widget.cartProvider.tax),
            const Divider(),
            _buildSummaryRow('Total', widget.cartProvider.total, isTotal: true),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, double amount, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            '\$${amount.toStringAsFixed(2)}',
            style: TextStyle(
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              color: isTotal ? Colors.green : null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDeliveryAddressCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.location_on, color: Colors.green),
                const SizedBox(width: 8),
                Text(
                  'Delivery Address',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            LocationSelector(
              selectedAddress: _selectedAddress,
              onAddressSelected: (Address address) {
                setState(() {
                  _selectedAddress = address;
                  _errorMessage = null; // Clear any validation errors
                });
              },
              hint: 'Select delivery address',
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: _loadCurrentLocation,
              icon: const Icon(Icons.my_location),
              label: const Text('Use Current Location'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentMethodCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.payment, color: Colors.green),
                const SizedBox(width: 8),
                Text(
                  'Payment Method',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: _showAddPaymentMethodDialog,
                  icon: const Icon(Icons.add),
                  label: const Text('Add'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_isLoadingPayments)
              const Center(child: CircularProgressIndicator())
            else if (_paymentMethods.isEmpty)
              const Text('No payment methods available. Please add one.')
            else
              ..._paymentMethods.map(
                (method) => RadioListTile<String>(
                  value: method['id'],
                  groupValue: _selectedPaymentMethodId,
                  onChanged: (value) {
                    setState(() {
                      _selectedPaymentMethodId = value;
                    });
                  },
                  title: Text(method['name']),
                  subtitle: method['isDefault'] ? const Text('Default') : null,
                  secondary: Icon(_getPaymentIcon(method['brand'])),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSpecialInstructionsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.note, color: Colors.green),
                const SizedBox(width: 8),
                Text(
                  'Special Instructions',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _instructionsController,
              decoration: const InputDecoration(
                hintText: 'Any special requests for your order?',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
              maxLength: 200,
            ),
          ],
        ),
      ),
    );
  }

  IconData _getPaymentIcon(String brand) {
    switch (brand.toLowerCase()) {
      case 'visa':
        return Icons.credit_card;
      case 'mastercard':
        return Icons.credit_card;
      case 'amex':
        return Icons.credit_card;
      default:
        return Icons.payment;
    }
  }
}

class _AddPaymentMethodDialog extends StatefulWidget {
  final PaymentService paymentService;
  final VoidCallback onPaymentMethodAdded;

  const _AddPaymentMethodDialog({
    required this.paymentService,
    required this.onPaymentMethodAdded,
  });

  @override
  State<_AddPaymentMethodDialog> createState() =>
      _AddPaymentMethodDialogState();
}

class _AddPaymentMethodDialogState extends State<_AddPaymentMethodDialog> {
  final _formKey = GlobalKey<FormState>();
  final _cardNumberController = TextEditingController();
  final _expiryController = TextEditingController();
  final _cvcController = TextEditingController();
  final _nameController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _cardNumberController.dispose();
    _expiryController.dispose();
    _cvcController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _addPaymentMethod() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final expiry = _expiryController.text.split('/');
      await widget.paymentService.addPaymentMethod(
        cardNumber: _cardNumberController.text.replaceAll(' ', ''),
        expiryMonth: expiry[0].trim(),
        expiryYear: '20${expiry[1].trim()}',
        cvc: _cvcController.text,
        cardholderName: _nameController.text,
      );

      widget.onPaymentMethodAdded();
      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Payment Method'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _cardNumberController,
              decoration: const InputDecoration(
                labelText: 'Card Number',
                hintText: '1234 5678 9012 3456',
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter card number';
                }
                if (!widget.paymentService.isCardNumberValid(value)) {
                  return 'Invalid card number';
                }
                return null;
              },
            ),
            TextFormField(
              controller: _expiryController,
              decoration: const InputDecoration(
                labelText: 'Expiry Date',
                hintText: 'MM/YY',
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter expiry date';
                }
                final parts = value.split('/');
                if (parts.length != 2) {
                  return 'Invalid format (MM/YY)';
                }
                if (!widget.paymentService.isExpiryDateValid(
                  parts[0],
                  '20${parts[1]}',
                )) {
                  return 'Invalid or expired date';
                }
                return null;
              },
            ),
            TextFormField(
              controller: _cvcController,
              decoration: const InputDecoration(
                labelText: 'CVC',
                hintText: '123',
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter CVC';
                }
                if (!widget.paymentService.isCvcValid(value, 'visa')) {
                  return 'Invalid CVC';
                }
                return null;
              },
            ),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Cardholder Name'),
              textCapitalization: TextCapitalization.words,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter cardholder name';
                }
                return null;
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _addPaymentMethod,
          child: _isLoading
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Add Card'),
        ),
      ],
    );
  }
}
