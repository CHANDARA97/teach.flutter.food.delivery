import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/food_item.dart';
import '../models/restaurant.dart';

class CartProvider extends ChangeNotifier {
  List<CartItem> _items = [];
  Restaurant? _currentRestaurant;
  String? _errorMessage;
  bool _isLoading = false;

  List<CartItem> get items => List.unmodifiable(_items);
  Restaurant? get currentRestaurant => _currentRestaurant;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _isLoading;

  int get itemCount => _items.fold(0, (total, item) => total + item.quantity);

  double get subtotal =>
      _items.fold(0.0, (total, item) => total + item.totalPrice);

  double get deliveryFee => _currentRestaurant?.deliveryFee ?? 0.0;

  double get tax => subtotal * 0.08; // 8% tax

  double get total => subtotal + deliveryFee + tax;

  bool get isEmpty => _items.isEmpty;

  bool get isMinimumOrderMet =>
      _currentRestaurant == null ||
      subtotal >= _currentRestaurant!.minimumOrder;

  CartProvider() {
    _loadCartFromStorage();
  }

  Future<void> addItem(
    FoodItem foodItem,
    Restaurant restaurant, {
    int quantity = 1,
    String? specialInstructions,
  }) async {
    try {
      _setLoading(true);
      _clearError();

      // Check if item is available
      if (!foodItem.isAvailable) {
        throw Exception('${foodItem.name} is currently unavailable');
      }

      // Check if adding from different restaurant
      if (_currentRestaurant != null &&
          _currentRestaurant!.id != restaurant.id) {
        throw Exception(
          'You can only order from one restaurant at a time. Clear your cart to order from ${restaurant.name}',
        );
      }

      // Check if restaurant is open
      if (!restaurant.isOpen) {
        throw Exception('${restaurant.name} is currently closed');
      }

      _currentRestaurant = restaurant;

      // Check if item already exists in cart
      final existingItemIndex = _items.indexWhere(
        (item) => item.foodItem.id == foodItem.id,
      );

      if (existingItemIndex >= 0) {
        // Update quantity of existing item
        _items[existingItemIndex].quantity += quantity;
      } else {
        // Add new item to cart
        _items.add(
          CartItem(
            foodItem: foodItem,
            quantity: quantity,
            specialInstructions: specialInstructions,
          ),
        );
      }

      await _saveCartToStorage();
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<void> removeItem(String foodItemId) async {
    try {
      _setLoading(true);
      _clearError();

      _items.removeWhere((item) => item.foodItem.id == foodItemId);

      if (_items.isEmpty) {
        _currentRestaurant = null;
      }

      await _saveCartToStorage();
      notifyListeners();
    } catch (e) {
      _setError('Failed to remove item: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updateQuantity(String foodItemId, int newQuantity) async {
    try {
      _setLoading(true);
      _clearError();

      if (newQuantity <= 0) {
        await removeItem(foodItemId);
        return;
      }

      final itemIndex = _items.indexWhere(
        (item) => item.foodItem.id == foodItemId,
      );
      if (itemIndex >= 0) {
        _items[itemIndex].quantity = newQuantity;
        await _saveCartToStorage();
        notifyListeners();
      }
    } catch (e) {
      _setError('Failed to update quantity: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> clearCart() async {
    try {
      _setLoading(true);
      _clearError();

      _items.clear();
      _currentRestaurant = null;

      await _saveCartToStorage();
      notifyListeners();
    } catch (e) {
      _setError('Failed to clear cart: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updateSpecialInstructions(
    String foodItemId,
    String? instructions,
  ) async {
    try {
      _clearError();

      final itemIndex = _items.indexWhere(
        (item) => item.foodItem.id == foodItemId,
      );
      if (itemIndex >= 0) {
        _items[itemIndex] = CartItem(
          foodItem: _items[itemIndex].foodItem,
          quantity: _items[itemIndex].quantity,
          specialInstructions: instructions,
        );
        await _saveCartToStorage();
        notifyListeners();
      }
    } catch (e) {
      _setError('Failed to update instructions: $e');
    }
  }

  int getItemQuantity(String foodItemId) {
    final item = _items.firstWhere(
      (item) => item.foodItem.id == foodItemId,
      orElse: () => CartItem(
        foodItem: FoodItem(
          id: '',
          name: '',
          description: '',
          imageUrl: '',
          price: 0,
          category: '',
          restaurantId: '',
          isAvailable: false,
          ingredients: [],
          isVegetarian: false,
          isVegan: false,
          isSpicy: false,
          rating: 0,
          reviewCount: 0,
        ),
        quantity: 0,
      ),
    );
    return item.quantity;
  }

  bool isItemInCart(String foodItemId) {
    return _items.any((item) => item.foodItem.id == foodItemId);
  }

  Future<void> _saveCartToStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cartData = {
        'items': _items.map((item) => item.toJson()).toList(),
        'restaurant': _currentRestaurant?.toJson(),
      };
      await prefs.setString('cart_data', jsonEncode(cartData));
    } catch (e) {
      debugPrint('Failed to save cart to storage: $e');
    }
  }

  Future<void> _loadCartFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cartDataString = prefs.getString('cart_data');

      if (cartDataString != null) {
        final cartData = jsonDecode(cartDataString);

        _items =
            (cartData['items'] as List?)
                ?.map((item) => CartItem.fromJson(item))
                .toList() ??
            [];

        _currentRestaurant = cartData['restaurant'] != null
            ? Restaurant.fromJson(cartData['restaurant'])
            : null;

        notifyListeners();
      }
    } catch (e) {
      debugPrint('Failed to load cart from storage: $e');
      // Clear corrupted data
      _items.clear();
      _currentRestaurant = null;
    }
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _errorMessage = error;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
  }

  void clearError() {
    _clearError();
    notifyListeners();
  }
}
