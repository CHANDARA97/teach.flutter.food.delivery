import 'package:flutter/material.dart';
import '../models/restaurant.dart';
import '../models/food_item.dart';
import '../services/restaurant_service.dart';
import '../widgets/food_item_card.dart';
import '../providers/cart_provider.dart';

class MenuScreen extends StatefulWidget {
  final Restaurant restaurant;
  final CartProvider cartProvider;

  const MenuScreen({
    super.key,
    required this.restaurant,
    required this.cartProvider,
  });

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen>
    with SingleTickerProviderStateMixin {
  final RestaurantService _restaurantService = RestaurantService();
  late TabController _tabController;

  List<String> _categories = [];
  Map<String, List<FoodItem>> _itemsByCategory = {};
  bool _isLoading = false;
  String? _errorMessage;
  String? _searchQuery;

  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadMenuData();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadMenuData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final categories = await _restaurantService.getMenuCategories(
        widget.restaurant.id,
      );
      final menuItems = await _restaurantService.getMenuItems(
        widget.restaurant.id,
      );

      if (mounted) {
        setState(() {
          _categories = categories;
          _itemsByCategory = _groupItemsByCategory(menuItems);
          _isLoading = false;
        });

        _tabController = TabController(length: _categories.length, vsync: this);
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

  Map<String, List<FoodItem>> _groupItemsByCategory(List<FoodItem> items) {
    Map<String, List<FoodItem>> grouped = {};
    for (String category in _categories) {
      grouped[category] = items
          .where((item) => item.category == category)
          .toList();
    }
    return grouped;
  }

  void _onSearchChanged() {
    setState(() {
      _searchQuery = _searchController.text.trim().toLowerCase();
    });
  }

  List<FoodItem> _getFilteredItems(List<FoodItem> items) {
    if (_searchQuery == null || _searchQuery!.isEmpty) {
      return items;
    }

    return items.where((item) {
      return item.name.toLowerCase().contains(_searchQuery!) ||
          item.description.toLowerCase().contains(_searchQuery!) ||
          item.ingredients.any(
            (ingredient) => ingredient.toLowerCase().contains(_searchQuery!),
          );
    }).toList();
  }

  void _addToCart(FoodItem foodItem) async {
    try {
      await widget.cartProvider.addItem(foodItem, widget.restaurant);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${foodItem.name} added to cart'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  void _showFoodItemDetails(FoodItem foodItem) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _FoodItemDetailSheet(
        foodItem: foodItem,
        cartProvider: widget.cartProvider,
        restaurant: widget.restaurant,
        onAddToCart: _addToCart,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.restaurant.name),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Search Bar
          Container(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search menu items...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.grey[100],
              ),
            ),
          ),

          // Error Message
          if (_errorMessage != null)
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(16),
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
                  TextButton(
                    onPressed: _loadMenuData,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),

          // Loading or Content
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _categories.isEmpty
                ? _buildEmptyState()
                : Column(
                    children: [
                      // Category Tabs
                      Container(
                        color: Colors.white,
                        child: TabBar(
                          controller: _tabController,
                          isScrollable: true,
                          labelColor: Colors.green,
                          unselectedLabelColor: Colors.grey,
                          indicatorColor: Colors.green,
                          tabs: _categories
                              .map((category) => Tab(text: category))
                              .toList(),
                        ),
                      ),

                      // Menu Items
                      Expanded(
                        child: TabBarView(
                          controller: _tabController,
                          children: _categories.map((category) {
                            final items = _itemsByCategory[category] ?? [];
                            final filteredItems = _getFilteredItems(items);

                            if (filteredItems.isEmpty) {
                              return _buildEmptyCategory(category);
                            }

                            return ListView.builder(
                              padding: const EdgeInsets.only(bottom: 100),
                              itemCount: filteredItems.length,
                              itemBuilder: (context, index) {
                                final item = filteredItems[index];
                                return AnimatedBuilder(
                                  animation: widget.cartProvider,
                                  builder: (context, child) {
                                    return FoodItemCard(
                                      foodItem: item,
                                      cartQuantity: widget.cartProvider
                                          .getItemQuantity(item.id),
                                      onAddToCart: () => _addToCart(item),
                                      onTap: () => _showFoodItemDetails(item),
                                    );
                                  },
                                );
                              },
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.restaurant_menu, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'No menu available',
            style: TextStyle(fontSize: 18, color: Colors.grey[600]),
          ),
          const SizedBox(height: 8),
          Text(
            'Please try again later',
            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyCategory(String category) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 60, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            _searchQuery != null && _searchQuery!.isNotEmpty
                ? 'No items found'
                : 'No items in $category',
            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
          ),
          if (_searchQuery != null && _searchQuery!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              'Try adjusting your search',
              style: TextStyle(fontSize: 14, color: Colors.grey[500]),
            ),
          ],
        ],
      ),
    );
  }
}

class _FoodItemDetailSheet extends StatefulWidget {
  final FoodItem foodItem;
  final CartProvider cartProvider;
  final Restaurant restaurant;
  final Function(FoodItem) onAddToCart;

  const _FoodItemDetailSheet({
    required this.foodItem,
    required this.cartProvider,
    required this.restaurant,
    required this.onAddToCart,
  });

  @override
  State<_FoodItemDetailSheet> createState() => _FoodItemDetailSheetState();
}

class _FoodItemDetailSheetState extends State<_FoodItemDetailSheet> {
  final TextEditingController _instructionsController = TextEditingController();
  int _quantity = 1;

  @override
  void dispose() {
    _instructionsController.dispose();
    super.dispose();
  }

  void _addToCartWithOptions() async {
    try {
      for (int i = 0; i < _quantity; i++) {
        await widget.cartProvider.addItem(
          widget.foodItem,
          widget.restaurant,
          specialInstructions: _instructionsController.text.trim().isEmpty
              ? null
              : _instructionsController.text.trim(),
        );
      }

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${widget.foodItem.name} added to cart'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.8,
      maxChildSize: 0.95,
      minChildSize: 0.5,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              // Handle
              Container(
                margin: const EdgeInsets.symmetric(vertical: 8),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  controller: scrollController,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Food Image
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          width: double.infinity,
                          height: 200,
                          color: Colors.grey[300],
                          child: const Icon(
                            Icons.fastfood,
                            size: 60,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Name and Price
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              widget.foodItem.name,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Text(
                            '\$${widget.foodItem.price.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      // Description
                      Text(
                        widget.foodItem.description,
                        style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                      ),
                      const SizedBox(height: 16),

                      // Dietary Info
                      Wrap(
                        spacing: 8,
                        children: [
                          if (widget.foodItem.isVegetarian)
                            Chip(
                              label: const Text('Vegetarian'),
                              backgroundColor: Colors.green[100],
                              labelStyle: TextStyle(color: Colors.green[700]),
                            ),
                          if (widget.foodItem.isVegan)
                            Chip(
                              label: const Text('Vegan'),
                              backgroundColor: Colors.green[100],
                              labelStyle: TextStyle(color: Colors.green[700]),
                            ),
                          if (widget.foodItem.isSpicy)
                            Chip(
                              label: const Text('Spicy'),
                              backgroundColor: Colors.red[100],
                              labelStyle: TextStyle(color: Colors.red[700]),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Ingredients
                      if (widget.foodItem.ingredients.isNotEmpty) ...[
                        const Text(
                          'Ingredients',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 4,
                          children: widget.foodItem.ingredients.map((
                            ingredient,
                          ) {
                            return Chip(
                              label: Text(ingredient),
                              backgroundColor: Colors.grey[100],
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 16),
                      ],

                      // Special Instructions
                      const Text(
                        'Special Instructions',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _instructionsController,
                        decoration: const InputDecoration(
                          hintText: 'Any special requests? (optional)',
                          border: OutlineInputBorder(),
                        ),
                        maxLines: 3,
                        maxLength: 200,
                      ),
                      const SizedBox(height: 16),

                      // Quantity and Add to Cart
                      Row(
                        children: [
                          const Text(
                            'Quantity:',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Container(
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey[300]!),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  onPressed: _quantity > 1
                                      ? () => setState(() => _quantity--)
                                      : null,
                                  icon: const Icon(Icons.remove),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                  ),
                                  child: Text(
                                    _quantity.toString(),
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  onPressed: () => setState(() => _quantity++),
                                  icon: const Icon(Icons.add),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),

              // Add to Cart Button
              Container(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: widget.foodItem.isAvailable
                        ? _addToCartWithOptions
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      widget.foodItem.isAvailable
                          ? 'Add to Cart • \$${(widget.foodItem.price * _quantity).toStringAsFixed(2)}'
                          : 'Currently Unavailable',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
