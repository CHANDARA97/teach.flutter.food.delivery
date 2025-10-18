import 'dart:convert';
import 'package:uuid/uuid.dart';
import 'package:http/http.dart' as http;
import '../models/order.dart';
import '../models/food_item.dart';

class OrderService {
  // Change this to your computer's IP address when testing on mobile device
  static const String baseUrl = 'http://localhost:3001';
  static const _uuid = Uuid();

  Future<Order> createOrder({
    required String restaurantId,
    required String restaurantName,
    required List<CartItem> items,
    required String deliveryAddress,
    required String paymentMethod,
    String? specialInstructions,
  }) async {
    try {
      // Calculate totals
      final subtotal = items.fold(0.0, (sum, item) => sum + item.totalPrice);
      final deliveryFee = 2.99;
      final tax = subtotal * 0.08; // 8% tax
      final total = subtotal + deliveryFee + tax;

      final orderData = {
        'id': _uuid.v4(),
        'restaurantId': restaurantId,
        'restaurantName': restaurantName,
        'items': items.map((item) => item.toJson()).toList(),
        'subtotal': subtotal,
        'deliveryFee': deliveryFee,
        'tax': tax,
        'total': total,
        'status': 'pending',
        'createdAt': DateTime.now().toIso8601String(),
        'estimatedDeliveryTime': DateTime.now()
            .add(const Duration(minutes: 30))
            .toIso8601String(),
        'deliveryAddress': deliveryAddress,
        'specialInstructions': specialInstructions,
        'paymentMethod': paymentMethod,
        'paymentStatus': 'completed',
      };

      print('Creating order with data: ${json.encode(orderData)}');

      final response = await http.post(
        Uri.parse('$baseUrl/orders'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(orderData),
      );

      if (response.statusCode == 201) {
        print('Order creation successful - Status: ${response.statusCode}');
        print('Response body: ${response.body}');

        final jsonData = json.decode(response.body);
        print('Parsed JSON data: $jsonData');

        final order = Order.fromJson(jsonData);
        print('Order created successfully: ${order.id}');

        // Simulate order processing
        _simulateOrderProgress(order.id);

        return order;
      } else {
        print('Order creation failed - Status: ${response.statusCode}');
        print('Response body: ${response.body}');
        throw Exception(
          'Failed to create order: ${response.statusCode} - ${response.body}',
        );
      }
    } catch (e) {
      print('Order creation exception: $e');
      throw Exception('Failed to create order: $e');
    }
  }

  Future<List<Order>> getUserOrders() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/orders?_sort=createdAt&_order=desc'),
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonData = json.decode(response.body);
        return jsonData.map((json) => Order.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load orders: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load orders: $e');
    }
  }

  Future<Order?> getOrderById(String orderId) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/orders/$orderId'));

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        return Order.fromJson(jsonData);
      } else if (response.statusCode == 404) {
        return null;
      } else {
        throw Exception('Order not found');
      }
    } catch (e) {
      return null;
    }
  }

  Future<Order> updateOrderStatus(String orderId, OrderStatus newStatus) async {
    try {
      // First get the current order
      final currentOrder = await getOrderById(orderId);
      if (currentOrder == null) {
        throw Exception('Order not found');
      }

      // Update the status
      final updatedOrderData = {
        ...currentOrder.toJson(),
        'status': newStatus.toString().split('.').last,
      };

      final response = await http.put(
        Uri.parse('$baseUrl/orders/$orderId'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(updatedOrderData),
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        return Order.fromJson(jsonData);
      } else {
        throw Exception(
          'Failed to update order status: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Failed to update order status: $e');
    }
  }

  Future<Order> assignDriver(
    String orderId, {
    required String driverId,
    required String driverName,
    required String driverPhone,
  }) async {
    try {
      // First get the current order
      final currentOrder = await getOrderById(orderId);
      if (currentOrder == null) {
        throw Exception('Order not found');
      }

      // Update with driver information
      final updatedOrderData = {
        ...currentOrder.toJson(),
        'driverId': driverId,
        'driverName': driverName,
        'driverPhone': driverPhone,
        'driverLatitude': 37.7749, // Mock location
        'driverLongitude': -122.4194,
      };

      final response = await http.put(
        Uri.parse('$baseUrl/orders/$orderId'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(updatedOrderData),
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        return Order.fromJson(jsonData);
      } else {
        throw Exception('Failed to assign driver: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to assign driver: $e');
    }
  }

  void _simulateOrderProgress(String orderId) {
    // Simulate order status updates
    Future.delayed(const Duration(seconds: 5), () {
      updateOrderStatus(orderId, OrderStatus.confirmed);
    });

    Future.delayed(const Duration(minutes: 2), () {
      updateOrderStatus(orderId, OrderStatus.preparing);
    });

    Future.delayed(const Duration(minutes: 15), () {
      updateOrderStatus(orderId, OrderStatus.ready);
      assignDriver(
        orderId,
        driverId: 'driver_${_uuid.v4().substring(0, 8)}',
        driverName: 'John Driver',
        driverPhone: '+1234567890',
      );
    });

    Future.delayed(const Duration(minutes: 20), () {
      updateOrderStatus(orderId, OrderStatus.pickedUp);
    });

    Future.delayed(const Duration(minutes: 35), () {
      updateOrderStatus(orderId, OrderStatus.delivered);
    });
  }

  Future<bool> cancelOrder(String orderId) async {
    try {
      final order = await getOrderById(orderId);
      if (order == null) {
        throw Exception('Order not found');
      }

      // Only allow cancellation for certain statuses
      if (order.status == OrderStatus.delivered ||
          order.status == OrderStatus.cancelled ||
          order.status == OrderStatus.pickedUp) {
        throw Exception('Cannot cancel order at this stage');
      }

      await updateOrderStatus(orderId, OrderStatus.cancelled);
      return true;
    } catch (e) {
      throw Exception('Failed to cancel order: $e');
    }
  }
}
