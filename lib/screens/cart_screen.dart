import 'package:flutter/material.dart';
import '../providers/cart_provider.dart';
import '../widgets/cart_item_widget.dart';
import 'checkout_screen.dart';

class CartScreen extends StatefulWidget {
  final CartProvider cartProvider;

  const CartScreen({super.key, required this.cartProvider});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Cart'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        actions: [
          if (widget.cartProvider.items.isNotEmpty)
            TextButton(
              onPressed: _showClearCartDialog,
              child: const Text(
                'Clear All',
                style: TextStyle(color: Colors.white),
              ),
            ),
        ],
      ),
      body: AnimatedBuilder(
        animation: widget.cartProvider,
        builder: (context, child) {
          if (widget.cartProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (widget.cartProvider.errorMessage != null) {
            return _buildErrorState();
          }

          if (widget.cartProvider.isEmpty) {
            return _buildEmptyCart();
          }

          return Column(
            children: [
              // Restaurant Header
              if (widget.cartProvider.currentRestaurant != null)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  color: Colors.grey[100],
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Ordering from',
                        style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.cartProvider.currentRestaurant!.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),

              // Cart Items List
              Expanded(
                child: ListView.builder(
                  itemCount: widget.cartProvider.items.length,
                  itemBuilder: (context, index) {
                    final cartItem = widget.cartProvider.items[index];
                    return CartItemWidget(
                      cartItem: cartItem,
                      onIncrement: () => _updateQuantity(
                        cartItem.foodItem.id,
                        cartItem.quantity + 1,
                      ),
                      onDecrement: () => _updateQuantity(
                        cartItem.foodItem.id,
                        cartItem.quantity - 1,
                      ),
                      onRemove: () => _removeItem(cartItem.foodItem.id),
                      onUpdateInstructions: (instructions) =>
                          _updateInstructions(
                            cartItem.foodItem.id,
                            instructions,
                          ),
                    );
                  },
                ),
              ),

              // Order Summary
              _buildOrderSummary(),
            ],
          );
        },
      ),
    );
  }

  Widget _buildEmptyCart() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.shopping_cart_outlined, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'Your cart is empty',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w500,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Add some delicious food to get started',
            style: TextStyle(fontSize: 16, color: Colors.grey[500]),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
            ),
            child: const Text('Browse Restaurants'),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 80, color: Colors.red[400]),
          const SizedBox(height: 16),
          Text(
            'Something went wrong',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w500,
              color: Colors.grey[700],
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              widget.cartProvider.errorMessage!,
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              widget.cartProvider.clearError();
            },
            child: const Text('Try Again'),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderSummary() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.3),
            spreadRadius: 1,
            blurRadius: 3,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Minimum Order Warning
          if (!widget.cartProvider.isMinimumOrderMet)
            Container(
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Colors.orange[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.orange[200]!),
              ),
              child: Row(
                children: [
                  Icon(Icons.warning_amber, color: Colors.orange[600]),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Minimum order: \$${widget.cartProvider.currentRestaurant!.minimumOrder.toStringAsFixed(2)}. Add \$${(widget.cartProvider.currentRestaurant!.minimumOrder - widget.cartProvider.subtotal).toStringAsFixed(2)} more.',
                      style: TextStyle(color: Colors.orange[700]),
                    ),
                  ),
                ],
              ),
            ),

          // Price Breakdown
          _buildPriceRow(
            'Subtotal',
            '\$${widget.cartProvider.subtotal.toStringAsFixed(2)}',
          ),
          _buildPriceRow(
            'Delivery Fee',
            '\$${widget.cartProvider.deliveryFee.toStringAsFixed(2)}',
          ),
          _buildPriceRow(
            'Tax & Fees',
            '\$${widget.cartProvider.tax.toStringAsFixed(2)}',
          ),
          const Divider(thickness: 1),
          _buildPriceRow(
            'Total',
            '\$${widget.cartProvider.total.toStringAsFixed(2)}',
            isTotal: true,
          ),
          const SizedBox(height: 16),

          // Checkout Button
          ElevatedButton(
            onPressed:
                widget.cartProvider.isMinimumOrderMet &&
                    !widget.cartProvider.isLoading
                ? _proceedToCheckout
                : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              disabledBackgroundColor: Colors.grey[300],
            ),
            child: Text(
              widget.cartProvider.isLoading
                  ? 'Processing...'
                  : 'Proceed to Checkout',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceRow(String label, String amount, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: isTotal ? 16 : 14,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              color: isTotal ? Colors.black : Colors.grey[700],
            ),
          ),
          Text(
            amount,
            style: TextStyle(
              fontSize: isTotal ? 16 : 14,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              color: isTotal ? Colors.green : Colors.grey[700],
            ),
          ),
        ],
      ),
    );
  }

  void _updateQuantity(String foodItemId, int newQuantity) async {
    try {
      await widget.cartProvider.updateQuantity(foodItemId, newQuantity);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
        );
      }
    }
  }

  void _removeItem(String foodItemId) async {
    try {
      await widget.cartProvider.removeItem(foodItemId);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
        );
      }
    }
  }

  void _updateInstructions(String foodItemId, String? instructions) async {
    try {
      await widget.cartProvider.updateSpecialInstructions(
        foodItemId,
        instructions,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
        );
      }
    }
  }

  void _showClearCartDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear Cart'),
        content: const Text(
          'Are you sure you want to remove all items from your cart?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              widget.cartProvider.clearCart();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Clear All'),
          ),
        ],
      ),
    );
  }

  void _proceedToCheckout() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CheckoutScreen(cartProvider: widget.cartProvider),
      ),
    );
  }
}
