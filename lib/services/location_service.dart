import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';

class LocationService {
  static LocationService? _instance;
  static LocationService get instance => _instance ??= LocationService._();
  LocationService._();

  Future<bool> requestLocationPermission() async {
    try {
      // Check if location service is enabled first
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        // Try to open location settings
        await Geolocator.openLocationSettings();
        // Check again after potential settings change
        serviceEnabled = await Geolocator.isLocationServiceEnabled();
        if (!serviceEnabled) {
          throw Exception('Location services are disabled');
        }
      }

      // Check current permission status using Geolocator
      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        // Request permission using Geolocator
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.deniedForever) {
        // Open app settings for user to enable location manually
        await openAppSettings();
        return false;
      }

      return permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always;
    } catch (e) {
      throw Exception('Failed to request location permission: $e');
    }
  }

  Future<bool> hasLocationPermission() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      return permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always;
    } catch (e) {
      return false;
    }
  }

  Future<bool> isLocationServiceEnabled() async {
    try {
      return await Geolocator.isLocationServiceEnabled();
    } catch (e) {
      return false;
    }
  }

  Future<Position?> getCurrentLocation() async {
    try {
      // Check if location service is enabled
      bool serviceEnabled = await isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw Exception('Location services are disabled');
      }

      // Check and request permissions
      bool hasPermission = await requestLocationPermission();
      if (!hasPermission) {
        throw Exception('Location permissions are denied');
      }

      // Get current position
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );

      return position;
    } catch (e) {
      throw Exception('Failed to get current location: $e');
    }
  }

  Future<String> getCurrentAddress(double latitude, double longitude) async {
    try {
      // Simulate network delay
      await Future.delayed(const Duration(milliseconds: 800));

      // Generate a realistic mock address based on coordinates
      final List<String> streetNames = [
        'Main Street',
        'Oak Avenue',
        'Pine Street',
        'Elm Drive',
        'Maple Lane',
        'Cedar Road',
        'Birch Way',
        'Willow Court',
        'Cherry Boulevard',
        'Ash Street',
      ];

      final List<String> cities = [
        'San Francisco',
        'Oakland',
        'Berkeley',
        'San Jose',
        'Palo Alto',
        'Mountain View',
        'Sunnyvale',
        'Fremont',
        'Hayward',
        'Richmond',
      ];

      // Use coordinates to generate consistent address
      final streetIndex =
          (latitude * longitude * 1000).abs().toInt() % streetNames.length;
      final cityIndex = (latitude * 1000).abs().toInt() % cities.length;
      final streetNumber =
          100 + ((latitude * longitude * 10000).abs().toInt() % 9900);
      final zipCode = 94000 + (latitude * 1000).abs().toInt() % 199;

      return '$streetNumber ${streetNames[streetIndex]}, ${cities[cityIndex]}, CA $zipCode';
    } catch (e) {
      throw Exception('Failed to get address: $e');
    }
  }

  Future<double> calculateDistance(
    double startLatitude,
    double startLongitude,
    double endLatitude,
    double endLongitude,
  ) async {
    try {
      return Geolocator.distanceBetween(
        startLatitude,
        startLongitude,
        endLatitude,
        endLongitude,
      );
    } catch (e) {
      throw Exception('Failed to calculate distance: $e');
    }
  }

  Stream<Position> getLocationStream() {
    try {
      return Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 10, // Update every 10 meters
        ),
      );
    } catch (e) {
      throw Exception('Failed to get location stream: $e');
    }
  }

  Future<bool> openLocationSettings() async {
    try {
      return await Geolocator.openLocationSettings();
    } catch (e) {
      return false;
    }
  }

  // Mock method to simulate driver location updates
  Stream<Map<String, double>> getDriverLocation(String driverId) async* {
    // Simulate driver moving from restaurant to delivery location
    double lat = 37.7749;
    double lng = -122.4194;

    for (int i = 0; i < 100; i++) {
      await Future.delayed(const Duration(seconds: 5));

      // Simulate movement
      lat += (0.001 * (i % 10 - 5)) / 10;
      lng += (0.001 * (i % 10 - 5)) / 10;

      yield {'latitude': lat, 'longitude': lng};
    }
  }

  Future<List<Map<String, dynamic>>> getNearbyRestaurants(
    double latitude,
    double longitude, {
    double radiusInKm = 5.0,
  }) async {
    try {
      await Future.delayed(const Duration(milliseconds: 800));

      // Mock nearby restaurants
      return [
        {
          'id': '1',
          'name': 'Pizza Palace',
          'latitude': latitude + 0.01,
          'longitude': longitude + 0.01,
          'distance': 1.2,
        },
        {
          'id': '2',
          'name': 'Burger House',
          'latitude': latitude - 0.01,
          'longitude': longitude - 0.01,
          'distance': 1.8,
        },
        {
          'id': '3',
          'name': 'Sushi Zen',
          'latitude': latitude + 0.02,
          'longitude': longitude - 0.01,
          'distance': 2.5,
        },
      ];
    } catch (e) {
      throw Exception('Failed to get nearby restaurants: $e');
    }
  }

  Future<Map<String, dynamic>> getDeliveryEstimate({
    required double restaurantLat,
    required double restaurantLng,
    required double deliveryLat,
    required double deliveryLng,
  }) async {
    try {
      await Future.delayed(const Duration(milliseconds: 600));

      // Calculate distance
      double distance = await calculateDistance(
        restaurantLat,
        restaurantLng,
        deliveryLat,
        deliveryLng,
      );

      // Convert to km
      distance = distance / 1000;

      // Estimate delivery time (assuming average speed of 30 km/h)
      int estimatedMinutes = ((distance / 30) * 60).ceil();

      // Add preparation time
      estimatedMinutes += 20;

      return {
        'distance': distance,
        'estimatedMinutes': estimatedMinutes,
        'deliveryFee': distance < 2
            ? 1.99
            : distance < 5
            ? 2.99
            : 4.99,
      };
    } catch (e) {
      throw Exception('Failed to get delivery estimate: $e');
    }
  }
}
