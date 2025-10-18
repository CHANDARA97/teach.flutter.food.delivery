class FoodItem {
  final String id;
  final String name;
  final String description;
  final String imageUrl;
  final double price;
  final String category;
  final String restaurantId;
  final bool isAvailable;
  final List<String> ingredients;
  final Map<String, dynamic>? nutritionalInfo;
  final bool isVegetarian;
  final bool isVegan;
  final bool isSpicy;
  final double rating;
  final int reviewCount;

  FoodItem({
    required this.id,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.price,
    required this.category,
    required this.restaurantId,
    required this.isAvailable,
    required this.ingredients,
    this.nutritionalInfo,
    required this.isVegetarian,
    required this.isVegan,
    required this.isSpicy,
    required this.rating,
    required this.reviewCount,
  });

  factory FoodItem.fromJson(Map<String, dynamic> json) {
    return FoodItem(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      imageUrl: json['imageUrl'] ?? '',
      price: (json['price'] ?? 0.0).toDouble(),
      category: json['category'] ?? '',
      restaurantId: json['restaurantId'] ?? '',
      isAvailable: json['isAvailable'] ?? true,
      ingredients: List<String>.from(json['ingredients'] ?? []),
      nutritionalInfo: json['nutritionalInfo'],
      isVegetarian: json['isVegetarian'] ?? false,
      isVegan: json['isVegan'] ?? false,
      isSpicy: json['isSpicy'] ?? false,
      rating: (json['rating'] ?? 0.0).toDouble(),
      reviewCount: json['reviewCount'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'imageUrl': imageUrl,
      'price': price,
      'category': category,
      'restaurantId': restaurantId,
      'isAvailable': isAvailable,
      'ingredients': ingredients,
      'nutritionalInfo': nutritionalInfo,
      'isVegetarian': isVegetarian,
      'isVegan': isVegan,
      'isSpicy': isSpicy,
      'rating': rating,
      'reviewCount': reviewCount,
    };
  }
}

class CartItem {
  final FoodItem foodItem;
  int quantity;
  final String? specialInstructions;

  CartItem({
    required this.foodItem,
    required this.quantity,
    this.specialInstructions,
  });

  double get totalPrice => foodItem.price * quantity;

  Map<String, dynamic> toJson() {
    return {
      'id': foodItem.id,
      'name': foodItem.name,
      'price': foodItem.price,
      'quantity': quantity,
      'totalPrice': totalPrice,
      'specialInstructions': specialInstructions,
    };
  }

  factory CartItem.fromJson(Map<String, dynamic> json) {
    // Handle both old nested format and new flat format for compatibility
    if (json.containsKey('foodItem')) {
      // Old nested format
      return CartItem(
        foodItem: FoodItem.fromJson(json['foodItem']),
        quantity: json['quantity'] ?? 1,
        specialInstructions: json['specialInstructions'],
      );
    } else {
      // New flat format - create a minimal FoodItem from the flat data
      final foodItem = FoodItem(
        id: json['id'] ?? '',
        name: json['name'] ?? '',
        description: '',
        imageUrl: '',
        price: (json['price'] ?? 0.0).toDouble(),
        category: '',
        restaurantId: '',
        isAvailable: true,
        ingredients: [],
        nutritionalInfo: {},
        isVegetarian: false,
        isVegan: false,
        isSpicy: false,
        rating: 0.0,
        reviewCount: 0,
      );

      return CartItem(
        foodItem: foodItem,
        quantity: json['quantity'] ?? 1,
        specialInstructions: json['specialInstructions'],
      );
    }
  }
}
