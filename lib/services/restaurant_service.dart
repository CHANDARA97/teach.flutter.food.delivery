import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import '../models/restaurant.dart';
import '../models/food_item.dart';

class RestaurantService {
  // Change this to your computer's IP address when testing on mobile device
  static const String baseUrl = 'http://localhost:3001';

  Future<List<Restaurant>> getRestaurants({
    double? latitude,
    double? longitude,
    String? category,
    String? searchQuery,
  }) async {
    try {
      // Build query parameters
      final queryParams = <String, String>{};

      if (category != null && category.isNotEmpty) {
        queryParams['categories_like'] = category;
      }

      if (searchQuery != null && searchQuery.isNotEmpty) {
        queryParams['q'] = searchQuery;
      }

      final uri = Uri.parse(
        '$baseUrl/restaurants',
      ).replace(queryParameters: queryParams.isNotEmpty ? queryParams : null);

      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final List<dynamic> jsonData = json.decode(response.body);
        List<Restaurant> restaurants = jsonData
            .map((json) => Restaurant.fromJson(json))
            .toList();

        // Sort by distance if location provided
        if (latitude != null && longitude != null) {
          restaurants.sort((a, b) {
            final distanceA = _calculateDistance(
              latitude,
              longitude,
              a.latitude,
              a.longitude,
            );
            final distanceB = _calculateDistance(
              latitude,
              longitude,
              b.latitude,
              b.longitude,
            );
            return distanceA.compareTo(distanceB);
          });
        }

        return restaurants;
      } else {
        throw Exception('Failed to load restaurants: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load restaurants: $e');
    }
  }

  Future<Restaurant?> getRestaurantById(String id) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/restaurants/$id'));

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        return Restaurant.fromJson(jsonData);
      } else if (response.statusCode == 404) {
        return null;
      } else {
        throw Exception('Failed to load restaurant: ${response.statusCode}');
      }
    } catch (e) {
      return null;
    }
  }

  Future<List<FoodItem>> getMenuItems(
    String restaurantId, {
    String? category,
  }) async {
    try {
      final queryParams = <String, String>{'restaurantId': restaurantId};

      if (category != null && category.isNotEmpty) {
        queryParams['category'] = category;
      }

      final uri = Uri.parse(
        '$baseUrl/foodItems',
      ).replace(queryParameters: queryParams);

      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final List<dynamic> jsonData = json.decode(response.body);
        return jsonData.map((json) => FoodItem.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load menu items: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load menu items: $e');
    }
  }

  Future<List<String>> getMenuCategories(String restaurantId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/foodItems?restaurantId=$restaurantId'),
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonData = json.decode(response.body);
        final items = jsonData.map((json) => FoodItem.fromJson(json)).toList();
        final categories = items.map((item) => item.category).toSet().toList();
        return categories;
      } else {
        throw Exception(
          'Failed to load menu categories: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Failed to load menu categories: $e');
    }
  }

  double _calculateDistance(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const double radiusOfEarth = 6371; // Earth's radius in kilometers

    double dLat = _degreesToRadians(lat2 - lat1);
    double dLon = _degreesToRadians(lon2 - lon1);

    double a =
        sin(dLat / 2) * sin(dLat / 2) +
        cos(_degreesToRadians(lat1)) *
            cos(_degreesToRadians(lat2)) *
            sin(dLon / 2) *
            sin(dLon / 2);

    double c = 2 * atan2(sqrt(a), sqrt(1 - a));

    return radiusOfEarth * c;
  }

  double _degreesToRadians(double degrees) {
    return degrees * (pi / 180);
  }
}
