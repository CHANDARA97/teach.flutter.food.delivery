import 'package:flutter/foundation.dart';
import '../models/order.dart';
import '../services/order_service.dart';

class OrderProvider extends ChangeNotifier {
  final OrderService _orderService = OrderService();

  List<Order> _orders = [];
  Order? _currentOrder;
  bool _isLoading = false;
  String? _errorMessage;

  List<Order> get orders => List.unmodifiable(_orders);
  Order? get currentOrder => _currentOrder;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<Order> get activeOrders => _orders
      .where(
        (order) =>
            order.status != OrderStatus.delivered &&
            order.status != OrderStatus.cancelled,
      )
      .toList();

  List<Order> get completedOrders => _orders
      .where(
        (order) =>
            order.status == OrderStatus.delivered ||
            order.status == OrderStatus.cancelled,
      )
      .toList();

  Future<void> loadOrders() async {
    try {
      _setLoading(true);
      _clearError();

      _orders = await _orderService.getUserOrders();
      notifyListeners();
    } catch (e) {
      _setError('Failed to load orders: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<Order?> createOrder({
    required String restaurantId,
    required String restaurantName,
    required List<dynamic> items,
    required String deliveryAddress,
    required String paymentMethod,
    String? specialInstructions,
  }) async {
    try {
      _setLoading(true);
      _clearError();

      final order = await _orderService.createOrder(
        restaurantId: restaurantId,
        restaurantName: restaurantName,
        items: items.cast(),
        deliveryAddress: deliveryAddress,
        paymentMethod: paymentMethod,
        specialInstructions: specialInstructions,
      );

      _orders.insert(0, order);
      _currentOrder = order;
      notifyListeners();

      // Start listening for order updates
      _startOrderTracking(order.id);

      return order;
    } catch (e) {
      _setError('Failed to create order: $e');
      return null;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> cancelOrder(String orderId) async {
    try {
      _setLoading(true);
      _clearError();

      await _orderService.cancelOrder(orderId);

      // Update local order status
      final orderIndex = _orders.indexWhere((order) => order.id == orderId);
      if (orderIndex >= 0) {
        final updatedOrder = await _orderService.getOrderById(orderId);
        if (updatedOrder != null) {
          _orders[orderIndex] = updatedOrder;

          if (_currentOrder?.id == orderId) {
            _currentOrder = updatedOrder;
          }
        }
      }

      notifyListeners();
    } catch (e) {
      _setError('Failed to cancel order: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> refreshOrder(String orderId) async {
    try {
      _clearError();

      final updatedOrder = await _orderService.getOrderById(orderId);
      if (updatedOrder != null) {
        final orderIndex = _orders.indexWhere((order) => order.id == orderId);
        if (orderIndex >= 0) {
          _orders[orderIndex] = updatedOrder;

          if (_currentOrder?.id == orderId) {
            _currentOrder = updatedOrder;
          }

          notifyListeners();
        }
      }
    } catch (e) {
      _setError('Failed to refresh order: $e');
    }
  }

  void setCurrentOrder(Order? order) {
    _currentOrder = order;
    notifyListeners();
  }

  Order? getOrderById(String orderId) {
    try {
      return _orders.firstWhere((order) => order.id == orderId);
    } catch (e) {
      return null;
    }
  }

  void _startOrderTracking(String orderId) {
    // Simulate real-time order tracking
    _trackOrderUpdates(orderId);
  }

  Future<void> _trackOrderUpdates(String orderId) async {
    // Poll for order updates every 30 seconds
    while (true) {
      await Future.delayed(const Duration(seconds: 30));

      final order = getOrderById(orderId);
      if (order == null ||
          order.status == OrderStatus.delivered ||
          order.status == OrderStatus.cancelled) {
        break;
      }

      try {
        await refreshOrder(orderId);
      } catch (e) {
        debugPrint('Failed to refresh order during tracking: $e');
      }
    }
  }

  String getOrderStatusMessage(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return 'Order received and being processed';
      case OrderStatus.confirmed:
        return 'Restaurant confirmed your order';
      case OrderStatus.preparing:
        return 'Your food is being prepared';
      case OrderStatus.ready:
        return 'Order ready for pickup';
      case OrderStatus.pickedUp:
        return 'Driver is on the way';
      case OrderStatus.delivered:
        return 'Order delivered successfully';
      case OrderStatus.cancelled:
        return 'Order has been cancelled';
    }
  }

  double getOrderProgress(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return 0.1;
      case OrderStatus.confirmed:
        return 0.3;
      case OrderStatus.preparing:
        return 0.5;
      case OrderStatus.ready:
        return 0.7;
      case OrderStatus.pickedUp:
        return 0.9;
      case OrderStatus.delivered:
        return 1.0;
      case OrderStatus.cancelled:
        return 0.0;
    }
  }

  bool canCancelOrder(OrderStatus status) {
    return status == OrderStatus.pending || status == OrderStatus.confirmed;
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

  @override
  void dispose() {
    // Clean up any ongoing tracking
    super.dispose();
  }
}
