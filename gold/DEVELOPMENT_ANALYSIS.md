# Gold Jewelry E-Commerce App - Development Analysis

## 📱 Current App Features Analysis

### ✅ Implemented Features (Frontend)

#### 1. **Authentication (`/features/auth`)**
- User Registration (Email/Phone + Password)
- User Login (Email/Phone + Password)
- Profile Management
- **Status**: ✅ Fully implemented with backend integration

#### 2. **Home Screen (`/features/home`)**
- Categories display (Necklaces, Earrings, Rings, etc.)
- Promo sliders
- New Arrivals section
- Recommendations grid
- Best Sellers section
- Exclusive Collections
- **Status**: ⚠️ Using mock/static data - needs backend integration

#### 3. **Profile Management (`/features/profile`)**
- View user profile
- Edit profile (name, email, phone, address, avatar)
- Upload avatar (camera/gallery)
- Permission handling for camera and gallery
- **Status**: ✅ Fully implemented with backend integration

#### 4. **Cart (`/features/cart`)**
- Add/remove items
- Update quantities
- View subtotal and total
- **Status**: ⚠️ Using mock data - needs backend integration

#### 5. **Product Details (`/features/product_details`)**
- Product showcase with hero animation
- Size selection
- Add to cart
- Wishlist toggle
- Reviews section
- **Status**: ⚠️ UI complete but needs backend integration

#### 6. **Other Features (UI Only)**
- Checkout screen
- Orders screen
- Wishlist screen
- Search screen
- Notifications screen
- Settings screen
- Vouchers screen
- Store/Shop screen
- Followed stores
- Support screen
- Menu/Navigation drawer
- **Status**: ⚠️ Basic UI implemented - needs full implementation

---

## 🎯 Suggested Improvements

### Priority 1: Backend Integration

#### 1. **Products & Categories**
- Replace mock data with real API calls
- Implement proper product models
- Add category filtering and navigation
- Implement search functionality

#### 2. **Cart Management**
- Persistent cart (save to backend)
- Cart synchronization across devices
- Stock availability check
- Price calculations with taxes

#### 3. **Orders & Checkout**
- Complete checkout flow
- Payment gateway integration (Stripe, Razorpay, etc.)
- Order tracking
- Order history

### Priority 2: Enhanced Features

#### 1. **User Experience**
- Add skeleton loaders for better UX
- Implement pull-to-refresh
- Add empty states for all screens
- Error handling with retry options
- Offline mode support

#### 2. **Product Features**
- Product filtering (price, rating, material, etc.)
- Product sorting (newest, price, popularity)
- Product variants (size, color, material)
- 360° product view or multiple images
- Augmented Reality try-on (for jewelry)

#### 3. **Social Features**
- Product reviews and ratings
- Share products on social media
- Follow/unfollow stores
- Wishlist sharing

#### 4. **Personalization**
- Recommendation engine based on browsing history
- Recently viewed products
- Personalized offers
- Push notifications for deals

### Priority 3: Advanced Features

#### 1. **Multi-language Support**
- Implement i18n/l10n
- Support multiple languages

#### 2. **Analytics**
- User behavior tracking
- Product view analytics
- Conversion tracking

#### 3. **Admin Features**
- Inventory management
- Order management
- Customer support chat

---

## 🔌 Required Backend APIs

### **Currently Implemented (Backend):**
1. ✅ POST `/api/auth/register` - User registration
2. ✅ POST `/api/auth/login` - User login
3. ✅ GET `/api/auth/profile` - Get user profile
4. ✅ PUT `/api/auth/profile` - Update user profile
5. ✅ POST `/api/upload` - File upload
6. ✅ GET `/api/products` - Get all products
7. ✅ GET `/api/products/:id` - Get product by ID
8. ✅ POST `/api/products` - Create product (Protected, Admin TODO)
9. ✅ PUT `/api/products/:id` - Update product (Protected)
10. ✅ DELETE `/api/products/:id` - Delete product (Protected)
11. ✅ GET `/api/products/search` - Search products
12. ✅ GET `/api/products/featured` - Get featured products
13. ✅ GET `/api/products/new-arrivals` - Get new arrivals
14. ✅ GET `/api/products/best-sellers` - Get best sellers
15. ✅ GET `/api/products/recommendations` - Get recommendations
16. ✅ GET `/api/categories` - Get all categories
17. ✅ GET `/api/categories/:id` - Get category by ID
18. ✅ GET `/api/categories/:id/products` - Get products in category
19. ✅ POST `/api/categories` - Create category (Protected + Admin)
20. ✅ PUT `/api/categories/:id` - Update category (Protected + Admin)
21. ✅ DELETE `/api/categories/:id` - Delete category (Protected + Admin)

### **APIs Needed:**

#### **Products Module**
```
GET    /api/products                    - Get all products (with pagination, filters)
GET    /api/products/:id                - Get product by ID
POST   /api/products                    - Create product (Admin only)
PUT    /api/products/:id                - Update product (Admin only)
DELETE /api/products/:id                - Delete product (Admin only)
GET    /api/products/search             - Search products
GET    /api/products/featured           - Get featured products
GET    /api/products/new-arrivals       - Get new arrivals
GET    /api/products/best-sellers       - Get best sellers
GET    /api/products/recommendations    - Get recommendations for user
```

#### **Categories Module**
```
GET    /api/categories                  - Get all categories
GET    /api/categories/:id              - Get category by ID
GET    /api/categories/:id/products     - Get products in category
POST   /api/categories                  - Create category (Admin)
PUT    /api/categories/:id              - Update category (Admin)
DELETE /api/categories/:id              - Delete category (Admin)
```

#### **Cart Module**
```
GET    /api/cart                        - Get user's cart
POST   /api/cart                        - Add item to cart
PUT    /api/cart/:itemId                - Update cart item quantity
DELETE /api/cart/:itemId                - Remove item from cart
DELETE /api/cart                        - Clear cart
POST   /api/cart/sync                   - Sync cart from device to server
```

#### **Wishlist Module**
```
GET    /api/wishlist                    - Get user's wishlist
POST   /api/wishlist                    - Add item to wishlist
DELETE /api/wishlist/:productId         - Remove item from wishlist
```

#### **Orders Module**
```
GET    /api/orders                      - Get user's orders
GET    /api/orders/:id                  - Get order details
POST   /api/orders                      - Create new order
PUT    /api/orders/:id/cancel           - Cancel order
GET    /api/orders/:id/track            - Track order status
```

#### **Reviews Module**
```
GET    /api/products/:id/reviews        - Get product reviews
POST   /api/products/:id/reviews        - Add review to product
PUT    /api/reviews/:id                 - Update review
DELETE /api/reviews/:id                 - Delete review
POST   /api/reviews/:id/helpful         - Mark review as helpful
```

#### **Addresses Module**
```
GET    /api/addresses                   - Get user's saved addresses
POST   /api/addresses                   - Add new address
PUT    /api/addresses/:id               - Update address
DELETE /api/addresses/:id               - Delete address
PUT    /api/addresses/:id/default       - Set default address
```

#### **Notifications Module**
```
GET    /api/notifications               - Get user notifications
PUT    /api/notifications/:id/read      - Mark notification as read
DELETE /api/notifications/:id           - Delete notification
PUT    /api/notifications/read-all      - Mark all as read
POST   /api/notifications/register      - Register device for push notifications
```

#### **Payment Module**
```
POST   /api/payment/intent              - Create payment intent
POST   /api/payment/verify              - Verify payment
GET    /api/payment/methods             - Get saved payment methods
POST   /api/payment/methods             - Add payment method
DELETE /api/payment/methods/:id         - Remove payment method
```

#### **Vouchers/Coupons Module**
```
GET    /api/vouchers                    - Get available vouchers
POST   /api/vouchers/apply              - Apply voucher to cart
GET    /api/vouchers/:code              - Validate voucher code
GET    /api/vouchers/my-vouchers        - Get user's claimed vouchers
```

#### **Stores/Vendors Module**
```
GET    /api/stores                      - Get all stores
GET    /api/stores/:id                  - Get store details
GET    /api/stores/:id/products         - Get store products
POST   /api/stores/:id/follow           - Follow store
DELETE /api/stores/:id/follow           - Unfollow store
GET    /api/stores/following            - Get followed stores
```

#### **Search Module**
```
GET    /api/search                      - Global search (products, categories, stores)
GET    /api/search/suggestions          - Search suggestions
GET    /api/search/trending             - Trending searches
POST   /api/search/history              - Save search history
GET    /api/search/history              - Get search history
```

#### **Support Module**
```
GET    /api/support/faqs                - Get FAQs
POST   /api/support/tickets             - Create support ticket
GET    /api/support/tickets             - Get user's tickets
GET    /api/support/tickets/:id         - Get ticket details
POST   /api/support/tickets/:id/reply   - Reply to ticket
```

#### **Admin Module** (If needed)
```
GET    /api/admin/dashboard             - Admin dashboard stats
GET    /api/admin/users                 - Get all users
GET    /api/admin/orders                - Get all orders
PUT    /api/admin/orders/:id/status     - Update order status
GET    /api/admin/analytics             - Get analytics data
```

---

## 📄 README.md Structure

### Essential Sections for Your README:

```markdown
# 🏆 Gold - Premium Jewelry E-Commerce App

[App Logo/Banner Image]

## 📖 Description
A beautiful and feature-rich mobile application for buying premium jewelry online. Built with Flutter for cross-platform support and Node.js for the backend.

## ✨ Features
- 🔐 User Authentication (Email/Phone)
- 🏠 Beautiful Home Screen with Categories
- 🛍️ Product Browsing & Search
- 🛒 Shopping Cart Management
- ❤️ Wishlist
- 📦 Order Tracking
- 💳 Secure Payment Integration
- 📸 AR Try-On (Coming Soon)
- 🌙 Dark Mode Support
- 🔔 Push Notifications

## 🚀 Tech Stack

### Frontend (Mobile App)
- **Framework**: Flutter 3.38.4
- **State Management**: GetX
- **Local Storage**: Shared Preferences
- **Image Handling**: photo_manager, camera
- **Permissions**: permission_handler
- **UI**: Custom widgets with Material Design

### Backend (API Server)
- **Runtime**: Node.js
- **Framework**: Express.js
- **Database**: MongoDB
- **Authentication**: JWT
- **File Upload**: Multer
- **Validation**: Zod

## 📋 Prerequisites

### For Mobile App:
- Flutter SDK (3.38.4 or higher)
- Dart SDK
- Xcode (for iOS development)
- Android Studio (for Android development)
- iOS Simulator or Physical Device
- Android Emulator or Physical Device

### For Backend:
- Node.js (v18+ recommended)
- MongoDB (running locally or cloud)
- npm or yarn

## 🛠️ Installation

### Backend Setup

1. Clone the repository
```bash
git clone <repository-url>
cd gold/backend
```

2. Install dependencies
```bash
npm install
```

3. Configure environment variables
```bash
cp .env.example .env
```

Edit `.env`:
```env
PORT=5001
MONGO_URI=mongodb://localhost:27017/camops
JWT_SECRET=your_jwt_secret_key_here
NODE_ENV=development
SESSION_SECRET=your_session_secret_here
```

4. Start MongoDB
```bash
# macOS with Homebrew
brew services start mongodb-community

# Or using mongod
mongod --dbpath /path/to/data
```

5. Run the server
```bash
npm run dev
```

Server should be running on `http://localhost:5001`

### Mobile App Setup

1. Navigate to the app directory
```bash
cd gold
```

2. Install Flutter dependencies
```bash
flutter pub get
```

3. Configure API endpoint
   - Open `lib/core/network/api_constants.dart`
   - Update `localNetworkIp` with your computer's IP address
   ```dart
   static const String localNetworkIp = '192.168.x.x'; // Your IP
   ```

4. Install iOS dependencies (iOS only)
```bash
cd ios
pod install
cd ..
```

5. Run the app
```bash
# For iOS
flutter run -d ios

# For Android
flutter run -d android

# For specific device
flutter devices  # List available devices
flutter run -d <device-id>
```

## 📱 Running on Physical Device

### iOS Device:
1. Connect iPhone via USB
2. Open Xcode workspace: `open ios/Runner.xcworkspace`
3. Configure signing in Xcode (Signing & Capabilities)
4. Make sure iPhone and Mac are on same WiFi network
5. Run: `flutter run`

### Android Device:
1. Enable Developer Options on Android device
2. Enable USB Debugging
3. Connect device via USB
4. Run: `flutter run`

## 🌐 Network Configuration

For testing on physical devices:
1. Ensure device and computer are on the same WiFi network
2. Find your computer's IP: `ifconfig | grep "inet " | grep -v 127.0.0.1`
3. Update `lib/core/network/api_constants.dart` with your IP
4. Restart the app

## 📸 Screenshots
[Add screenshots of your app here]

## 🔑 API Documentation

### Authentication
- `POST /api/auth/register` - Register new user
- `POST /api/auth/login` - Login user
- `GET /api/auth/profile` - Get user profile (Protected)
- `PUT /api/auth/profile` - Update profile (Protected)

### Upload
- `POST /api/upload` - Upload image file

[See full API documentation](./API_DOCUMENTATION.md)

## 🎨 App Structure
```
lib/
├── core/               # Core functionality
│   ├── network/        # API services
│   └── storage/        # Local storage
├── features/           # Feature modules
│   ├── auth/          # Authentication
│   ├── home/          # Home screen
│   ├── profile/       # User profile
│   ├── cart/          # Shopping cart
│   └── ...
├── routes/            # App routing
├── theme/             # App theming
├── utils/             # Utilities
└── widgets/           # Reusable widgets
```

## 🧪 Testing
```bash
# Run tests
flutter test

# Run with coverage
flutter test --coverage
```

## 📦 Building for Production

### iOS
```bash
flutter build ios --release
```

### Android
```bash
flutter build apk --release
# or
flutter build appbundle --release
```

## 🐛 Known Issues
- [ ] Search functionality not yet implemented
- [ ] Payment gateway integration pending
- [ ] Push notifications not configured

## 📝 TODO
- [ ] Implement product search
- [ ] Add payment gateway (Stripe/Razorpay)
- [ ] Implement order tracking
- [ ] Add product reviews and ratings
- [ ] Setup push notifications
- [ ] Add multi-language support
- [ ] Implement AR try-on feature

## 🤝 Contributing
Contributions are welcome! Please feel free to submit a Pull Request.

## 📄 License
[Your License Here]

## 👥 Authors
- Your Name - [Your GitHub](https://github.com/yourusername)

## 🙏 Acknowledgments
- Flutter team for the amazing framework
- GetX for state management
- All open-source contributors

## 📞 Support
For support, email support@yourapp.com or join our Slack channel.

## 🔗 Links
- [Website](https://yourwebsite.com)
- [Documentation](https://docs.yourwebsite.com)
- [Blog](https://blog.yourwebsite.com)
```

---

## 🎯 Recommended Development Roadmap

### Phase 1: Core Backend (1-2 weeks)
1. Implement Products API
2. Implement Categories API
3. Implement Cart API
4. Add image optimization and CDN support

### Phase 2: Enhanced Shopping (1-2 weeks)
1. Implement Orders API
2. Integrate payment gateway
3. Implement Wishlist API
4. Add email notifications

### Phase 3: Social & Reviews (1 week)
1. Implement Reviews API
2. Add Stores/Vendors API
3. Implement follow/unfollow functionality

### Phase 4: User Experience (1 week)
1. Implement Search API
2. Add Notifications API
3. Implement Vouchers/Coupons API
4. Add Support/FAQ system

### Phase 5: Analytics & Admin (1 week)
1. Add analytics tracking
2. Create admin dashboard
3. Implement inventory management
4. Add reporting features

### Phase 6: Testing & Deployment (1 week)
1. Unit testing
2. Integration testing
3. Performance optimization
4. Deploy to production

---

## 💡 Additional Recommendations

### Database Models Needed:
1. **User** - Already exists
2. **Product** - id, name, description, price, images, category, stock, ratings
3. **Category** - id, name, description, image, parent_category
4. **Cart** - user_id, items[{product_id, quantity, size}]
5. **Order** - id, user_id, items, total, status, address, payment_info
6. **Review** - id, product_id, user_id, rating, comment, images
7. **Wishlist** - user_id, product_ids[]
8. **Address** - user_id, street, city, state, zip, is_default
9. **Voucher** - code, discount, expiry, usage_limit
10. **Store** - id, name, description, logo, products[]

### Security Enhancements:
- Implement rate limiting
- Add request validation on all endpoints
- Enable HTTPS in production
- Implement CSRF protection
- Add input sanitization
- Set up proper CORS policies

### Performance Optimizations:
- Implement caching (Redis)
- Add database indexing
- Optimize image loading (lazy loading, CDN)
- Implement pagination for all list APIs
- Add request debouncing on frontend

---

**Generated**: January 2026
**Version**: 1.0.0

---

## 🔗 API Integration & Data Model Relationships

### Overview
This section details how all APIs interconnect, their relationships, and the complete data model structure based on the implemented features.

---

## 📊 Data Models & Relationships

### Core Entity Relationship Diagram (ERD)

```
┌─────────────────┐
│      User       │
│  (UserModel)    │
└────────┬────────┘
         │
         │ owns
         ├─────────────────────┐
         │                     │
         ▼                     ▼
┌─────────────────┐   ┌─────────────────┐
│      Cart       │   │    Wishlist     │
│ (CartItemModel) │   │(WishlistItemModel)│
└────────┬────────┘   └────────┬────────┘
         │                     │
         │ contains            │ contains
         ▼                     ▼
┌──────────────────────────────────────┐
│            Product                   │
│         (ProductModel)               │
└────────────┬─────────────────────────┘
             │
             │ belongs to
             ▼
┌─────────────────┐
│    Category     │
│ (CategoryModel) │
└─────────────────┘
```

---

## 📦 Complete Data Models

### 1. **UserModel** (Authentication & Profile)
**Purpose**: User authentication and profile management

**Fields**:
```dart
{
  id: String,              // Unique user ID
  name: String,            // User's full name
  email: String?,          // Email (optional, can use phone instead)
  phone: String?,          // Phone number (optional, can use email instead)
  avatar: String?,         // Profile image URL
  address: String?         // User's address
}
```

**Relationships**:
- One User → Many Cart Items (1:N)
- One User → Many Wishlist Items (1:N)
- One User → Many Orders (1:N)
- One User → Many Reviews (1:N)
- One User → Many Addresses (1:N)

**API Endpoints**:
- `POST /api/auth/register` - Create new user
- `POST /api/auth/login` - Authenticate user
- `GET /api/auth/profile` - Get user profile
- `PUT /api/auth/profile` - Update user profile

**Storage**:
- Backend: MongoDB collection
- Frontend: Shared Preferences (token, basic info)

---

### 2. **ProductModel** (Products)
**Purpose**: Core product information for jewelry items

**Fields**:
```dart
{
  id: String,                // Unique product ID
  name: String,              // Product name
  description: String,       // Detailed description
  price: double,             // Current selling price
  originalPrice: double?,    // Original price (for discount calculation)
  images: List<String>,      // Array of image URLs
  category: String,          // Category ID reference
  material: String?,         // Material (Gold, Silver, Diamond, etc.)
  weight: double?,           // Weight in grams
  sizes: List<String>?,      // Available sizes (if applicable)
  stock: int,                // Available quantity
  rating: double,            // Average rating (0-5)
  numReviews: int,           // Total number of reviews
  isFeatured: bool,          // Featured product flag
  isNewArrival: bool,        // New arrival flag
  isBestSeller: bool,        // Best seller flag
  tags: List<String>?,       // Product tags for search
  soldCount: int,            // Total units sold
  viewCount: int,            // Total views
  createdAt: DateTime,       // Creation timestamp
  updatedAt: DateTime        // Last update timestamp
}
```

**Relationships**:
- Many Products → One Category (N:1)
- One Product → Many Cart Items (1:N)
- One Product → Many Wishlist Items (1:N)
- One Product → Many Reviews (1:N)
- One Product → Many Order Items (1:N)

**API Endpoints**:
- `GET /api/products` - Get all products (with filters, pagination)
- `GET /api/products/:id` - Get single product
- `GET /api/products/featured` - Get featured products
- `GET /api/products/new-arrivals` - Get new arrivals
- `GET /api/products/best-sellers` - Get best sellers
- `GET /api/products/recommendations` - Get personalized recommendations
- `GET /api/products/search?q=query` - Search products
- `POST /api/products` - Create product (Admin)
- `PUT /api/products/:id` - Update product (Admin)
- `DELETE /api/products/:id` - Delete product (Admin)

**Storage**:
- Backend: MongoDB collection
- Frontend: SQLite (offline cache)

---

### 3. **CategoryModel** (Categories)
**Purpose**: Product categorization and navigation

**Fields**:
```dart
{
  id: String,              // Unique category ID
  name: String,            // Category name (e.g., "Necklaces")
  description: String?,    // Category description
  image: String?,          // Category image URL
  createdAt: DateTime,     // Creation timestamp
  updatedAt: DateTime      // Last update timestamp
}
```

**Relationships**:
- One Category → Many Products (1:N)

**API Endpoints**:
- `GET /api/categories` - Get all categories
- `GET /api/categories/:id` - Get single category
- `GET /api/categories/:id/products` - Get products in category
- `POST /api/categories` - Create category (Admin)
- `PUT /api/categories/:id` - Update category (Admin)
- `DELETE /api/categories/:id` - Delete category (Admin)

**Storage**:
- Backend: MongoDB collection
- Frontend: SQLite (offline cache)

---

### 4. **CartItemModel** (Shopping Cart)
**Purpose**: User's shopping cart management

**Fields**:
```dart
{
  id: String,              // Unique cart item ID
  productId: String,       // Product ID reference
  product: ProductModel?,  // Populated product details (from join)
  quantity: int,           // Quantity in cart
  size: String?,           // Selected size (if applicable)
  addedAt: DateTime        // When added to cart
}
```

**Relationships**:
- Many Cart Items → One User (N:1)
- Many Cart Items → One Product (N:1)

**API Endpoints** (To Be Implemented):
- `GET /api/cart` - Get user's cart
- `POST /api/cart` - Add item to cart
- `PUT /api/cart/:itemId` - Update cart item quantity
- `DELETE /api/cart/:itemId` - Remove item from cart
- `DELETE /api/cart` - Clear entire cart
- `POST /api/cart/sync` - Sync local cart to server

**Storage**:
- Backend: MongoDB collection (embedded in User or separate)
- Frontend: SQLite (local cart)

---

### 5. **WishlistItemModel** (Wishlist)
**Purpose**: User's saved/favorite products

**Fields**:
```dart
{
  id: String,              // Unique wishlist item ID
  productId: String,       // Product ID reference
  product: ProductModel?,  // Populated product details
  addedAt: DateTime        // When added to wishlist
}
```

**Relationships**:
- Many Wishlist Items → One User (N:1)
- Many Wishlist Items → One Product (N:1)

**API Endpoints** (To Be Implemented):
- `GET /api/wishlist` - Get user's wishlist
- `POST /api/wishlist` - Add item to wishlist
- `DELETE /api/wishlist/:productId` - Remove from wishlist

**Storage**:
- Backend: MongoDB collection
- Frontend: SQLite (local cache)

---

### 6. **OrderModel** (Orders) - To Be Implemented

**Purpose**: Track customer orders

**Fields**:
```dart
{
  id: String,                    // Unique order ID
  userId: String,                // User ID reference
  items: List<OrderItem>,        // Order items
  subtotal: double,              // Subtotal amount
  tax: double,                   // Tax amount
  shippingCost: double,          // Shipping cost
  discount: double,              // Discount applied
  total: double,                 // Total amount
  status: OrderStatus,           // Order status enum
  paymentMethod: String,         // Payment method used
  paymentStatus: PaymentStatus,  // Payment status enum
  shippingAddress: Address,      // Shipping address
  billingAddress: Address?,      // Billing address (optional)
  trackingNumber: String?,       // Shipping tracking number
  notes: String?,                // Order notes
  createdAt: DateTime,           // Order creation time
  updatedAt: DateTime            // Last update time
}
```

**OrderItem Structure**:
```dart
{
  productId: String,
  product: ProductModel,
  quantity: int,
  size: String?,
  price: double,              // Price at time of purchase
  subtotal: double            // quantity * price
}
```

**OrderStatus Enum**:
```dart
enum OrderStatus {
  pending,           // Order created, awaiting payment
  confirmed,         // Payment confirmed
  processing,        // Being prepared
  shipped,           // Out for delivery
  delivered,         // Delivered to customer
  cancelled,         // Cancelled by user/admin
  refunded          // Refunded
}
```

**PaymentStatus Enum**:
```dart
enum PaymentStatus {
  pending,          // Awaiting payment
  processing,       // Payment processing
  completed,        // Payment successful
  failed,           // Payment failed
  refunded          // Payment refunded
}
```

**Relationships**:
- Many Orders → One User (N:1)
- One Order → Many Order Items (1:N)
- Many Order Items → One Product (N:1)

**API Endpoints**:
- `GET /api/orders` - Get user's orders
- `GET /api/orders/:id` - Get order details
- `POST /api/orders` - Create new order (checkout)
- `PUT /api/orders/:id/cancel` - Cancel order
- `GET /api/orders/:id/track` - Track order

---

### 7. **AddressModel** (Addresses) - To Be Implemented

**Purpose**: Store user delivery addresses

**Fields**:
```dart
{
  id: String,              // Unique address ID
  userId: String,          // User ID reference
  name: String,            // Recipient name
  phone: String,           // Contact phone
  addressLine1: String,    // Street address line 1
  addressLine2: String?,   // Street address line 2
  city: String,            // City
  state: String,           // State/Province
  postalCode: String,      // ZIP/Postal code
  country: String,         // Country
  isDefault: bool,         // Default address flag
  createdAt: DateTime,
  updatedAt: DateTime
}
```

**Relationships**:
- Many Addresses → One User (N:1)

**API Endpoints**:
- `GET /api/addresses` - Get user's addresses
- `POST /api/addresses` - Add new address
- `PUT /api/addresses/:id` - Update address
- `DELETE /api/addresses/:id` - Delete address
- `PUT /api/addresses/:id/default` - Set as default

---

### 8. **ReviewModel** (Product Reviews) - To Be Implemented

**Purpose**: Product reviews and ratings

**Fields**:
```dart
{
  id: String,              // Unique review ID
  productId: String,       // Product ID reference
  userId: String,          // User ID reference
  user: UserModel?,        // Populated user details
  rating: double,          // Rating (1-5)
  title: String?,          // Review title
  comment: String,         // Review comment
  images: List<String>?,   // Review images
  isVerifiedPurchase: bool, // Verified purchase flag
  helpfulCount: int,       // Number of helpful votes
  createdAt: DateTime,
  updatedAt: DateTime
}
```

**Relationships**:
- Many Reviews → One Product (N:1)
- Many Reviews → One User (N:1)

**API Endpoints**:
- `GET /api/products/:id/reviews` - Get product reviews
- `POST /api/products/:id/reviews` - Add review
- `PUT /api/reviews/:id` - Update review
- `DELETE /api/reviews/:id` - Delete review
- `POST /api/reviews/:id/helpful` - Mark review as helpful

---

### 9. **VoucherModel** (Coupons/Vouchers) - To Be Implemented

**Purpose**: Discount coupons and vouchers

**Fields**:
```dart
{
  id: String,              // Unique voucher ID
  code: String,            // Voucher code
  type: VoucherType,       // Percentage or fixed amount
  value: double,           // Discount value
  minPurchase: double?,    // Minimum purchase amount
  maxDiscount: double?,    // Maximum discount amount
  description: String,     // Voucher description
  startDate: DateTime,     // Valid from date
  endDate: DateTime,       // Valid until date
  usageLimit: int?,        // Total usage limit
  usedCount: int,          // Times used
  isActive: bool,          // Active status
  createdAt: DateTime,
  updatedAt: DateTime
}
```

**VoucherType Enum**:
```dart
enum VoucherType {
  percentage,        // e.g., 10% off
  fixed             // e.g., $20 off
}
```

**API Endpoints**:
- `GET /api/vouchers` - Get available vouchers
- `POST /api/vouchers/apply` - Apply voucher to cart
- `GET /api/vouchers/:code` - Validate voucher
- `GET /api/vouchers/my-vouchers` - Get user's vouchers

---

### 10. **NotificationModel** (Notifications) - To Be Implemented

**Purpose**: User notifications

**Fields**:
```dart
{
  id: String,              // Unique notification ID
  userId: String,          // User ID reference
  title: String,           // Notification title
  message: String,         // Notification message
  type: NotificationType,  // Notification type
  data: Map<String, dynamic>?, // Additional data
  isRead: bool,            // Read status
  createdAt: DateTime
}
```

**NotificationType Enum**:
```dart
enum NotificationType {
  order,           // Order updates
  promotion,       // Promotional offers
  product,         // Product updates
  system          // System notifications
}
```

**API Endpoints**:
- `GET /api/notifications` - Get user notifications
- `PUT /api/notifications/:id/read` - Mark as read
- `DELETE /api/notifications/:id` - Delete notification
- `PUT /api/notifications/read-all` - Mark all as read
- `POST /api/notifications/register` - Register FCM token

---

## 🔄 API Integration Flow

### 1. **User Authentication Flow**

```
┌─────────────┐
│   Sign Up   │
└──────┬──────┘
       │
       ▼
POST /api/auth/register
{
  name: "John Doe",
  email/phone: "john@example.com",
  password: "password123"
}
       │
       ▼
┌──────────────────┐
│ Return JWT Token │
│ Store in Storage │
└──────┬───────────┘
       │
       ▼
┌─────────────────┐
│  Login Success  │
│ Navigate to Home│
└─────────────────┘
```

### 2. **Product Browsing Flow**

```
┌─────────────┐
│  Home Page  │
└──────┬──────┘
       │
       ├─────────────────┐
       │                 │
       ▼                 ▼
GET /api/categories  GET /api/products/featured
GET /api/products/new-arrivals
GET /api/products/best-sellers
       │
       ▼
┌──────────────────┐
│ Cache in SQLite  │
│ Display Products │
└──────┬───────────┘
       │
       ▼
┌──────────────────┐
│ User Taps Product│
└──────┬───────────┘
       │
       ▼
GET /api/products/:id
       │
       ▼
┌──────────────────┐
│ Product Details  │
└──────────────────┘
```

### 3. **Shopping Cart Flow**

```
┌──────────────────┐
│ Add to Cart Btn  │
└──────┬───────────┘
       │
       ▼
POST /api/cart
{
  productId: "123",
  quantity: 1,
  size: "M"
}
       │
       ▼
┌──────────────────┐
│ Update Local DB  │
│ Update UI        │
└──────┬───────────┘
       │
       ▼
┌──────────────────┐
│  View Cart Page  │
└──────┬───────────┘
       │
       ▼
GET /api/cart
       │
       ▼
┌──────────────────┐
│ Populate Products│
│ (join with       │
│  Product data)   │
└──────┬───────────┘
       │
       ▼
┌──────────────────┐
│ Calculate Total  │
│ Apply Discount   │
└──────────────────┘
```

### 4. **Checkout & Order Flow**

```
┌──────────────────┐
│ Checkout Button  │
└──────┬───────────┘
       │
       ▼
GET /api/addresses (select shipping address)
GET /api/vouchers (apply coupon)
       │
       ▼
┌──────────────────┐
│ Review Order     │
│ Calculate Total  │
└──────┬───────────┘
       │
       ▼
POST /api/orders
{
  items: [...],
  shippingAddress: {...},
  paymentMethod: "card",
  total: 299.99
}
       │
       ▼
POST /api/payment/intent
{
  orderId: "order123",
  amount: 299.99
}
       │
       ▼
┌──────────────────┐
│ Process Payment  │
│ (Stripe/Razorpay)│
└──────┬───────────┘
       │
       ▼
POST /api/payment/verify
{
  orderId: "order123",
  paymentId: "pi_xxx"
}
       │
       ▼
┌──────────────────┐
│ Update Order     │
│ Status: Confirmed│
│ Clear Cart       │
└──────┬───────────┘
       │
       ▼
┌──────────────────┐
│ Order Success    │
│ Show Confirmation│
└──────────────────┘
```

Current implementation in the Flutter app:
- `CheckoutScreen` in `lib/features/checkout/checkout_screen.dart` calls `POST /api/orders` via `OrderRepository.createOrder` when the user taps **Pay Now**.
- If a product identifier is present (Buy Now from product details), a single order item is sent in the request body; otherwise, the backend derives items from the user's cart.
- Payment APIs (`/api/payment/intent`, `/api/payment/verify`) are implemented on the backend but are not yet wired into the checkout UI flow; payments are treated as simple `paymentMethod` values on the order.

### 5. **Search Flow**

```
┌──────────────────┐
│ Search Bar Input │
└──────┬───────────┘
       │
       ▼
GET /api/products/search?q=gold+ring
&category=rings
&minPrice=100
&maxPrice=500
&sort=price_asc
       │
       ▼
┌──────────────────┐
│ Filter Results   │
│ Display Products │
└──────────────────┘
```

---

## 🔗 Feature-to-API Mapping

### Currently Implemented Features

| Feature | APIs Used | Data Models | Status |
|---------|-----------|-------------|--------|
| **Authentication** | `/api/auth/register`<br>`/api/auth/login`<br>`/api/auth/profile` | UserModel | ✅ Complete |
| **Profile Management** | `/api/auth/profile`<br>`/api/upload` | UserModel | ✅ Complete |
| **Product Display** | `/api/products`<br>`/api/products/:id`<br>`/api/products/featured` | ProductModel | ✅ Backend Ready<br>⚠️ Frontend Integration Needed |
| **Categories** | `/api/categories`<br>`/api/categories/:id/products` | CategoryModel | ✅ Backend Ready<br>⚠️ Frontend Integration Needed |

### Features Needing Implementation

| Feature | APIs Needed | Data Models Needed | Priority |
|---------|-------------|-------------------|----------|
| **Shopping Cart** | `/api/cart` (CRUD) | CartItemModel | 🔴 High |
| **Wishlist** | `/api/wishlist` (CRUD) | WishlistItemModel | 🟡 Medium |
| **Orders** | `/api/orders` (CRUD)<br>`/api/orders/:id/track` | OrderModel | 🔴 High |
| **Checkout** | `/api/orders`<br>`/api/payment/*` | OrderModel<br>PaymentModel | 🔴 High |
| **Reviews** | `/api/products/:id/reviews` | ReviewModel | 🟡 Medium |
| **Addresses** | `/api/addresses` (CRUD) | AddressModel | 🔴 High |
| **Vouchers** | `/api/vouchers` (CRUD) | VoucherModel | 🟢 Low |
| **Notifications** | `/api/notifications` | NotificationModel | 🟡 Medium |
| **Search** | `/api/search` | (uses ProductModel) | 🟡 Medium |

---

## 📱 Frontend Feature Structure

Based on `/lib/features/`:

```
features/
├── auth/                    ✅ Complete (with backend)
│   ├── models/user_model.dart
│   ├── repositories/auth_repository.dart
│   ├── controllers/auth_controller.dart
│   └── views/auth_view.dart
│
├── home/                    ⚠️ Backend ready, needs integration
│   ├── models/product_model.dart
│   ├── repositories/products_repository.dart
│   ├── controllers/products_controller.dart
│   └── home_screen.dart
│
├── categories/              ⚠️ Backend ready, needs integration
│   ├── models/category_model.dart
│   ├── repositories/categories_repository.dart
│   └── controllers/categories_controller.dart
│
├── profile/                 ✅ Complete (with backend)
│   ├── repositories/profile_repository.dart
│   ├── controllers/profile_controller.dart
│   └── edit_profile_screen.dart
│
├── cart/                    ❌ Backend API needed
│   ├── models/cart_item_model.dart
│   ├── repositories/cart_repository.dart
│   ├── controllers/cart_controller.dart
│   └── cart_screen.dart
│
├── wishlist/                ❌ Backend API needed
│   ├── models/wishlist_item_model.dart
│   ├── repositories/wishlist_repository.dart
│   ├── controllers/wishlist_controller.dart
│   └── wishlist_screen.dart
│
├── product_details/         ⚠️ UI complete, needs backend
│   ├── product_details_screen.dart
│   └── product_showcase_screen.dart
│
├── order/                   ❌ Backend API needed
│   └── order_screen.dart
│
├── checkout/                ⚠️ Uses /api/orders for Pay Now
│   └── checkout_screen.dart
│
├── search/                  ❌ Backend API needed
│   └── search_screen.dart
│
├── notification/            ❌ Backend API needed
│   └── notification_screen.dart
│
├── voucher/                 ❌ Backend API needed
│   └── voucher_screen.dart
│
├── settings/                ⚠️ UI only
│   └── settings_screen.dart
│
├── store/                   ❌ Backend API needed
│   ├── store_screen.dart
│   └── followed_store_screen.dart
│
└── menu/                    ✅ UI navigation
    └── menu_screen.dart
```

---

## 🎯 Implementation Priority Roadmap

### Phase 1: Core Shopping Experience (Weeks 1-2)
**Goal**: Enable complete product browsing to checkout

1. **Frontend Product Integration**
   - Connect ProductsRepository to real API
   - Update HomeScreen to fetch real data
   - Implement product filtering by category
   - Add error handling and loading states

2. **Cart Backend API**
   - Create Cart model in backend
   - Implement Cart CRUD endpoints
   - Add cart sync functionality

3. **Cart Frontend Integration**
   - Update CartRepository to use API
   - Implement cart persistence
   - Add cart-product relationship

4. **Order System**
   - Create Order model in backend
   - Implement Order endpoints
   - Create checkout flow
   - Basic payment integration (Stripe test mode)

### Phase 2: Enhanced Features (Weeks 3-4)
**Goal**: Add wishlist, reviews, and search

1. **Wishlist System**
   - Backend API implementation
   - Frontend integration
   - Sync with backend

2. **Product Reviews**
   - Review model and API
   - Review UI on product details
   - Rating aggregation

3. **Search & Filters**
   - Search API with filters
   - Frontend search implementation
   - Filter UI (price, rating, category)

### Phase 3: Polish & Additional Features (Week 5)
**Goal**: Complete remaining features

1. **Address Management**
   - Address CRUD API
   - Address selection in checkout
   - Default address handling

2. **Vouchers/Coupons**
   - Voucher system API
   - Apply coupon in cart
   - Discount calculation

3. **Notifications**
   - Notification API
   - Push notification setup (FCM)
   - In-app notifications

### Phase 4: Testing & Optimization (Week 6)
**Goal**: Production-ready app

1. **Testing**
   - Unit tests for repositories
   - Integration tests for API flows
   - UI testing

2. **Performance**
   - Image optimization
   - Caching strategy
   - Database indexing

3. **Security**
   - API rate limiting
   - Input validation
   - HTTPS enforcement

---

## 🗄️ Database Schema (MongoDB)

### Collections Overview

```javascript
// users collection
{
  _id: ObjectId,
  name: String,
  email: String,
  phone: String,
  password: String (hashed),
  avatar: String,
  address: String,
  createdAt: Date,
  updatedAt: Date
}

// products collection
{
  _id: ObjectId,
  name: String,
  description: String,
  price: Number,
  originalPrice: Number,
  images: [String],
  category: ObjectId (ref: categories),
  material: String,
  weight: Number,
  sizes: [String],
  stock: Number,
  rating: Number,
  numReviews: Number,
  isFeatured: Boolean,
  isNewArrival: Boolean,
  isBestSeller: Boolean,
  tags: [String],
  soldCount: Number,
  viewCount: Number,
  createdAt: Date,
  updatedAt: Date
}

// categories collection
{
  _id: ObjectId,
  name: String,
  description: String,
  image: String,
  createdAt: Date,
  updatedAt: Date
}

// carts collection
{
  _id: ObjectId,
  userId: ObjectId (ref: users),
  items: [
    {
      product: ObjectId (ref: products),
      quantity: Number,
      size: String,
      addedAt: Date
    }
  ],
  updatedAt: Date
}

// wishlists collection
{
  _id: ObjectId,
  userId: ObjectId (ref: users),
  items: [
    {
      product: ObjectId (ref: products),
      addedAt: Date
    }
  ],
  updatedAt: Date
}

// orders collection
{
  _id: ObjectId,
  userId: ObjectId (ref: users),
  items: [
    {
      product: ObjectId (ref: products),
      quantity: Number,
      size: String,
      price: Number,
      subtotal: Number
    }
  ],
  subtotal: Number,
  tax: Number,
  shippingCost: Number,
  discount: Number,
  total: Number,
  status: String (enum),
  paymentMethod: String,
  paymentStatus: String (enum),
  shippingAddress: {
    name: String,
    phone: String,
    addressLine1: String,
    addressLine2: String,
    city: String,
    state: String,
    postalCode: String,
    country: String
  },
  trackingNumber: String,
  notes: String,
  createdAt: Date,
  updatedAt: Date
}

// reviews collection
{
  _id: ObjectId,
  product: ObjectId (ref: products),
  user: ObjectId (ref: users),
  rating: Number,
  title: String,
  comment: String,
  images: [String],
  isVerifiedPurchase: Boolean,
  helpfulCount: Number,
  createdAt: Date,
  updatedAt: Date
}

// addresses collection
{
  _id: ObjectId,
  userId: ObjectId (ref: users),
  name: String,
  phone: String,
  addressLine1: String,
  addressLine2: String,
  city: String,
  state: String,
  postalCode: String,
  country: String,
  isDefault: Boolean,
  createdAt: Date,
  updatedAt: Date
}

// vouchers collection
{
  _id: ObjectId,
  code: String (unique),
  type: String (enum: percentage, fixed),
  value: Number,
  minPurchase: Number,
  maxDiscount: Number,
  description: String,
  startDate: Date,
  endDate: Date,
  usageLimit: Number,
  usedCount: Number,
  isActive: Boolean,
  createdAt: Date,
  updatedAt: Date
}

// notifications collection
{
  _id: ObjectId,
  userId: ObjectId (ref: users),
  title: String,
  message: String,
  type: String (enum),
  data: Object,
  isRead: Boolean,
  createdAt: Date
}
```

---

## 🔐 API Authentication Flow

### JWT Token Management

```
┌─────────────┐
│  User Login │
└──────┬──────┘
       │
       ▼
┌────────────────────────┐
│ Backend validates      │
│ credentials            │
└──────┬─────────────────┘
       │
       ▼
┌────────────────────────┐
│ Generate JWT token     │
│ {                      │
│   userId: "123",       │
│   exp: timestamp       │
│ }                      │
└──────┬─────────────────┘
       │
       ▼
┌────────────────────────┐
│ Return token to client │
└──────┬─────────────────┘
       │
       ▼
┌────────────────────────┐
│ Store in:              │
│ - Shared Preferences   │
│ - ApiService headers   │
└──────┬─────────────────┘
       │
       ▼
┌────────────────────────┐
│ All subsequent API     │
│ calls include:         │
│ Authorization: Bearer  │
│ <token>                │
└────────────────────────┘
```

### Protected Routes

All APIs except these require authentication:
- `POST /api/auth/register`
- `POST /api/auth/login`
- `GET /api/products` (public browsing)
- `GET /api/products/:id`
- `GET /api/categories`

---

**Updated**: January 2026
**Version**: 2.0.0
