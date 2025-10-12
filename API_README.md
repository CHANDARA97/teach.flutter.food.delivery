# Food Delivery API Server

This is a mock REST API server for the Food Delivery Flutter app using [json-server](https://www.npmjs.com/package/json-server).

## Setup

1. Install Node.js (if not already installed)
2. Install json-server globally:

   ```bash
   npm install -g json-server
   ```

3. Or install dependencies locally:
   ```bash
   npm install
   ```

## Running the Server

### Start the server (production mode):

```bash
npm start
```

### Start the server with delay (development mode):

```bash
npm run dev
```

### Reset database to initial state:

```bash
npm run reset
```

The server will run on `http://localhost:3001` by default.

## API Endpoints

### Restaurants

- `GET /restaurants` - Get all restaurants
- `GET /restaurants/:id` - Get restaurant by ID
- `GET /restaurants?category=Italian` - Filter by category
- `GET /restaurants?q=pizza` - Search restaurants

### Food Items

- `GET /foodItems` - Get all food items
- `GET /foodItems?restaurantId=1` - Get food items by restaurant
- `GET /foodItems?category=Pizza` - Filter by category

### Orders

- `GET /orders` - Get all orders
- `POST /orders` - Create new order
- `GET /orders/:id` - Get order by ID
- `PUT /orders/:id` - Update order
- `DELETE /orders/:id` - Delete order

### Reviews

- `GET /reviews` - Get all reviews
- `GET /reviews?restaurantId=1` - Get reviews by restaurant
- `POST /reviews` - Create new review

### Users

- `GET /users` - Get all users
- `GET /users/:id` - Get user by ID

### Drivers

- `GET /drivers` - Get all drivers
- `GET /drivers?isActive=true` - Get active drivers

### Categories

- `GET /categories` - Get all categories

## Query Parameters

json-server supports various query parameters:

- **Filter**: `?property=value`
- **Search**: `?q=search_term`
- **Sort**: `?_sort=property&_order=asc|desc`
- **Paginate**: `?_page=1&_limit=10`
- **Slice**: `?_start=0&_end=10`

## Examples

### Get restaurants sorted by rating (descending):

```
GET /restaurants?_sort=rating&_order=desc
```

### Get food items for a specific restaurant:

```
GET /foodItems?restaurantId=1
```

### Search restaurants by name:

```
GET /restaurants?q=pizza
```

### Get paginated orders:

```
GET /orders?_page=1&_limit=5
```

### Create a new order:

```
POST /orders
Content-Type: application/json

{
  "restaurantId": "1",
  "restaurantName": "Pizza Palace",
  "items": [
    {
      "id": "1",
      "name": "Margherita Pizza",
      "price": 14.99,
      "quantity": 1,
      "totalPrice": 14.99
    }
  ],
  "subtotal": 14.99,
  "deliveryFee": 2.99,
  "tax": 1.20,
  "total": 19.18,
  "status": "pending",
  "deliveryAddress": "123 Customer St, City",
  "paymentMethod": "Credit Card"
}
```

## Data Structure

The database contains the following collections:

- **restaurants**: Restaurant information with location, ratings, and delivery details
- **foodItems**: Menu items with pricing, ingredients, and dietary information
- **orders**: Order history with status tracking and payment information
- **reviews**: Customer reviews and ratings
- **users**: User profiles with addresses and payment methods
- **drivers**: Delivery driver information and current status
- **categories**: Food categories for filtering

## CORS

The server is configured to accept requests from all origins for development purposes.

## Database Backup

The `db-backup.json` file contains the initial data structure. Use `npm run reset` to restore the database to its original state.

## Notes for Flutter Integration

Update your Flutter app's service classes to point to the json-server endpoints:

```dart
class RestaurantService {
  static const String baseUrl = 'http://localhost:3001'; // or your server IP

  Future<List<Restaurant>> getRestaurants() async {
    final response = await http.get(Uri.parse('$baseUrl/restaurants'));
    // Handle response...
  }
}
```

For mobile testing, replace `localhost` with your computer's IP address:

```dart
static const String baseUrl = 'http://192.168.1.XXX:3001';
```
