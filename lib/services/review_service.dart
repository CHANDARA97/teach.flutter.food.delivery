import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/review.dart';

class ReviewService {
  // Change this to your computer's IP address when testing on mobile device
  static const String baseUrl = 'http://localhost:3001';

  Future<List<Review>> getRestaurantReviews(String restaurantId) async {
    try {
      final response = await http.get(
        Uri.parse(
          '$baseUrl/reviews?restaurantId=$restaurantId&_sort=createdAt&_order=desc',
        ),
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonData = json.decode(response.body);
        return jsonData.map((json) => Review.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load reviews: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load reviews: $e');
    }
  }

  Future<Review> createReview({
    required String restaurantId,
    String? orderId,
    required String userId,
    required String userName,
    required int rating,
    required String comment,
    int? foodQuality,
    int? deliverySpeed,
    int? customerService,
  }) async {
    try {
      final reviewData = {
        'restaurantId': restaurantId,
        'orderId': orderId,
        'userId': userId,
        'userName': userName,
        'rating': rating,
        'comment': comment,
        'createdAt': DateTime.now().toIso8601String(),
        'helpful': 0,
        'foodQuality': foodQuality ?? rating,
        'deliverySpeed': deliverySpeed ?? rating,
        'customerService': customerService ?? rating,
      };

      final response = await http.post(
        Uri.parse('$baseUrl/reviews'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(reviewData),
      );

      if (response.statusCode == 201) {
        final jsonData = json.decode(response.body);
        return Review.fromJson(jsonData);
      } else {
        throw Exception('Failed to create review: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to create review: $e');
    }
  }

  Future<bool> markReviewHelpful(String reviewId) async {
    try {
      // First get the current review
      final response = await http.get(Uri.parse('$baseUrl/reviews/$reviewId'));

      if (response.statusCode == 200) {
        final reviewData = json.decode(response.body);
        final currentHelpful = reviewData['helpful'] ?? 0;

        // Update the helpful count
        final updatedData = {...reviewData, 'helpful': currentHelpful + 1};

        final updateResponse = await http.put(
          Uri.parse('$baseUrl/reviews/$reviewId'),
          headers: {'Content-Type': 'application/json'},
          body: json.encode(updatedData),
        );

        return updateResponse.statusCode == 200;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<double> getAverageRating(String restaurantId) async {
    try {
      final reviews = await getRestaurantReviews(restaurantId);
      if (reviews.isEmpty) return 0.0;

      final totalRating = reviews.fold(
        0.0,
        (sum, review) => sum + review.rating,
      );
      return totalRating / reviews.length;
    } catch (e) {
      return 0.0;
    }
  }
}
