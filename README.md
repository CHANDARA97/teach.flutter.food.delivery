# Food Delivery App

A comprehensive food delivery platform built with Flutter featuring restaurant browsing, menu display, cart management, order tracking, payment integration, reviews and ratings, and delivery tracking.

## 🚀 Features

### Core Features

- **Restaurant Browsing**: Browse restaurants with filtering by category, search, and location-based sorting
- **Menu Display with Categories**: Organized menu items with categorized tabs and search functionality
- **Cart Management**: Add items to cart, modify quantities, special instructions, and minimum order validation
- **Order Tracking**: Real-time order status updates with progress tracking and estimated delivery times
- **Payment Integration**: Multiple payment methods, secure payment processing, and payment validation
- **Reviews and Ratings**: Star ratings, detailed reviews, and review submission functionality
- **Delivery Tracking**: Driver information, location tracking, and delivery updates

### Additional Features

- **Error Handling**: Comprehensive error handling for network issues, empty states, and unexpected errors
- **State Management**: Implemented using ValueNotifier and setState() for efficient state management
- **Location Services**: GPS location detection, address autocomplete, and distance calculation
- **Responsive UI**: Modern Material Design with consistent theming and animations
- **Mock Data**: Realistic mock data for testing and demonstration

## 📱 Screens

### 1. Restaurant List Screen (`restaurant_list_screen.dart`)

- Display list of available restaurants
- Search functionality
- Category filtering
- Location-based sorting
- Restaurant cards with ratings, delivery info, and status

### 2. Restaurant Detail Screen (`restaurant_detail_screen.dart`)

- Restaurant information and images
- Menu categories with tabbed navigation
- Add items to cart functionality
- Reviews and ratings display
- Restaurant info cards (delivery time, fee, minimum order)

### 3. Menu Screen (`menu_screen.dart`)

- Detailed menu item display
- Search through menu items
- Category-wise organization
- Item details with ingredients and dietary information
- Quantity selection and special instructions

### 4. Cart Screen (`cart_screen.dart`)

- Display cart items with images
- Quantity controls (add/remove items)
- Special instructions for items
- Order summary with price breakdown
- Minimum order validation
- Proceed to checkout

### 5. Checkout Screen (`checkout_screen.dart`)

- Delivery address input with current location
- Payment method selection
- Add new payment methods
- Special instructions for order
- Order total and place order functionality
- Payment processing

### 6. Order Tracking Screen (`order_tracking_screen.dart`)

- Real-time order status updates
- Order progress visualization
- Driver information and contact
- Order details and items
- Cancel order functionality
- Estimated delivery time

### 7. Reviews Screen (`reviews_screen.dart`)

- Display restaurant reviews and ratings
- Rating breakdown and statistics
- Write new reviews with star ratings
- Review photos and helpful votes
- Average rating calculation

## 🏗️ Architecture

### Project Structure

```
lib/
├── main.dart                          # App entry point
├── models/                            # Data models
│   ├── restaurant.dart               # Restaurant model
│   ├── food_item.dart               # Food item and cart item models
│   ├── order.dart                   # Order model with status enum
│   └── review.dart                  # Review model
├── services/                         # Business logic and API services
│   ├── restaurant_service.dart      # Restaurant data and menu management
│   ├── order_service.dart          # Order creation and management
│   ├── payment_service.dart        # Payment processing and validation
│   └── location_service.dart       # GPS and location services
├── screens/                         # UI screens
│   ├── restaurant_list_screen.dart  # Main restaurant listing
│   ├── restaurant_detail_screen.dart # Restaurant details and menu
│   ├── menu_screen.dart            # Detailed menu browser
│   ├── cart_screen.dart            # Shopping cart management
│   ├── checkout_screen.dart        # Order checkout and payment
│   ├── order_tracking_screen.dart  # Real-time order tracking
│   └── reviews_screen.dart         # Reviews and ratings
├── widgets/                         # Reusable UI components
│   ├── restaurant_card.dart        # Restaurant display card
│   ├── food_item_card.dart        # Food item display card
│   ├── cart_item_widget.dart      # Cart item with controls
│   └── rating_widget.dart         # Star rating components
└── providers/                       # State management
    ├── cart_provider.dart          # Cart state management
    └── order_provider.dart         # Order state management
```

### State Management

- **ValueNotifier & setState()**: Used as specified in requirements
- **CartProvider**: Manages cart items, quantities, and calculations
- **OrderProvider**: Handles order creation, tracking, and updates
- **Local Storage**: SharedPreferences for cart persistence

### Error Handling

- **Network Errors**: Retry mechanisms with user-friendly messages
- **Empty States**: Informative empty state screens
- **Validation**: Form validation and business rule checking
- **Exception Handling**: Try-catch blocks with proper error propagation
- **User Feedback**: SnackBars and dialogs for user notifications

## 🛠️ Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8

  # HTTP client for API requests
  http: ^1.1.0

  # Location services
  geolocator: ^10.1.0
  permission_handler: ^11.0.1

  # Maps
  google_maps_flutter: ^2.5.0

  # Image handling
  cached_network_image: ^3.3.0

  # State management and utilities
  shared_preferences: ^2.2.2
  uuid: ^4.1.0

  # UI components
  flutter_rating_bar: ^4.0.1
```

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (>=3.8.1)
- Dart SDK
- Android Studio / VS Code
- iOS Simulator / Android Emulator

### Installation

1. **Clone the repository**

   ```bash
   git clone <repository-url>
   cd food_delivery_app
   ```

2. **Install dependencies**

   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   flutter run
   ```

### Configuration

#### Location Services

- iOS: Add location permissions to `ios/Runner/Info.plist`
- Android: Location permissions are automatically configured

#### Payment Integration

- The app uses mock payment services
- For production, integrate with real payment providers (Stripe, PayPal, etc.)

## 📱 Usage

### Basic Flow

1. **Browse Restaurants**

   - Open the app to see the restaurant list
   - Use search or category filters to find restaurants
   - Tap on a restaurant to view details

2. **View Menu**

   - Browse menu categories
   - Search for specific items
   - Tap items to see detailed information
   - Add items to cart with quantities and special instructions

3. **Manage Cart**

   - Review cart items
   - Modify quantities or remove items
   - Add special instructions
   - Proceed to checkout when ready

4. **Checkout Process**

   - Enter delivery address
   - Select payment method
   - Add order instructions
   - Place order and confirm payment

5. **Track Order**

   - Monitor order status in real-time
   - Contact driver when assigned
   - Receive delivery updates

6. **Review Experience**
   - Rate and review restaurants
   - View other customer reviews
   - Help others make informed decisions

### Key Features

#### Restaurant Discovery

- **Search**: Find restaurants by name or cuisine
- **Categories**: Filter by cuisine type
- **Location**: Sort by distance from your location
- **Status**: See which restaurants are open/closed

#### Menu Browsing

- **Categories**: Organized menu sections
- **Search**: Find specific dishes
- **Details**: Ingredients, dietary info, and photos
- **Customization**: Special instructions and quantity selection

#### Cart Management

- **Persistence**: Cart saved between app sessions
- **Validation**: Minimum order requirements
- **Flexibility**: Easy quantity adjustments
- **Instructions**: Item-specific special requests

#### Order Tracking

- **Real-time Updates**: Live order status
- **Progress Tracking**: Visual progress indicator
- **Driver Info**: Contact details and location
- **Communication**: Call driver functionality

#### Payment System

- **Multiple Methods**: Support for various payment types
- **Security**: Secure payment processing
- **Validation**: Card validation and error handling
- **Management**: Add/remove payment methods

## 🔧 Customization

### Adding New Features

#### New Payment Provider

1. Create service in `services/` directory
2. Implement payment interface
3. Add to checkout screen selection
4. Handle success/error states

#### Additional Restaurant Data

1. Update `Restaurant` model
2. Modify `RestaurantService` to handle new data
3. Update UI components to display new information

#### Enhanced Tracking

1. Integrate real map services
2. Add GPS tracking for drivers
3. Implement push notifications

### Styling

- Modify theme in `main.dart`
- Update component styles in widget files
- Add custom colors and typography

## 🧪 Testing

### Running Tests

```bash
# Run all tests
flutter test

# Run specific test file
flutter test test/widget_test.dart

# Run with coverage
flutter test --coverage
```

### Test Structure

- **Widget Tests**: UI component testing
- **Unit Tests**: Business logic testing
- **Integration Tests**: Full app flow testing

## 🚀 Deployment

### Android

```bash
flutter build apk --release
```

### iOS

```bash
flutter build ios --release
```

### Web

```bash
flutter build web --release
```

## 📊 Performance Considerations

### Optimization Techniques

- **Image Caching**: Using `cached_network_image`
- **List Performance**: Efficient list rendering
- **State Management**: Minimal rebuilds with ValueNotifier
- **Memory Management**: Proper disposal of controllers and streams

### Monitoring

- **Error Tracking**: Implement crash reporting
- **Analytics**: Track user behavior and app performance
- **Network Monitoring**: API response time tracking

## 🔒 Security

### Data Protection

- **Input Validation**: All user inputs validated
- **Payment Security**: Secure payment processing
- **Location Privacy**: User consent for location access
- **Data Storage**: Secure local storage practices

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Submit a pull request

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 📞 Support

For support and questions:

- Create an issue in the repository
- Check existing documentation
- Review error handling guidelines

## 🎯 Future Enhancements

### Planned Features

- **Push Notifications**: Real-time order updates
- **Social Features**: Share favorite restaurants
- **Loyalty Program**: Rewards and points system
- **Advanced Filtering**: Dietary restrictions, price range
- **Offline Support**: Basic functionality without internet
- **Multi-language**: Internationalization support

### Technical Improvements

- **Backend Integration**: Replace mock services with real APIs
- **Advanced Caching**: Improve performance with better caching
- **Real-time Updates**: WebSocket integration for live updates
- **Enhanced Security**: Additional security measures
- **Accessibility**: Better accessibility support
- **Performance**: Further optimization for large datasets

---

**Built with ❤️ using Flutter**
