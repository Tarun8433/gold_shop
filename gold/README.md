# 🏆 Gold - Premium Jewelry E-Commerce App

<p align="center">
  <strong>A beautiful and feature-rich mobile application for buying premium jewelry online</strong>
</p>

<p align="center">
  <a href="#features">Features</a> •
  <a href="#tech-stack">Tech Stack</a> •
  <a href="#installation">Installation</a> •
  <a href="#api-documentation">API Docs</a> •
  <a href="#contributing">Contributing</a>
</p>

---

## 📖 About

Gold is a cross-platform mobile application built with Flutter that provides a seamless shopping experience for premium jewelry. The app features a modern UI, smooth animations, and comprehensive e-commerce functionality including product browsing, cart management, secure checkout, and order tracking.

## ✨ Features

### 🔐 User Management
- Email & Phone authentication
- Profile management with avatar upload
- Secure JWT-based authentication
- Camera & gallery permissions handling

### 🛍️ Shopping Experience
- Beautiful home screen with categorized products
- Product browsing with hero animations
- Advanced search and filtering
- Product details with size selection
- Shopping cart with quantity management
- Wishlist functionality
- Product reviews and ratings

### 💳 Orders & Payments
- Secure checkout process
- Multiple payment method support
- Order history and tracking
- Voucher/coupon system

### 🎨 UI/UX
- Modern, clean interface
- Dark mode support
- Smooth animations and transitions
- Responsive design
- Custom drawer navigation

### 🔔 Notifications
- Push notifications
- Order status updates
- Promotional offers

## 🚀 Tech Stack

### Frontend (Mobile App)
| Technology | Purpose |
|------------|---------|
| **Flutter 3.38.4** | Cross-platform mobile framework |
| **Dart** | Programming language |
| **GetX** | State management & routing |
| **Shared Preferences** | Local data storage |
| **photo_manager** | Gallery access |
| **camera** | Camera integration |
| **permission_handler** | Runtime permissions |
| **http** | API communication |

### Backend (API Server)
| Technology | Purpose |
|------------|---------|
| **Node.js** | Runtime environment |
| **Express.js** | Web framework |
| **MongoDB** | Database |
| **Mongoose** | ODM |
| **JWT** | Authentication |
| **Multer** | File uploads |
| **Zod** | Request validation |
| **bcrypt** | Password hashing |

## 📋 Prerequisites

### For Mobile App Development:
- [Flutter SDK](https://flutter.dev/docs/get-started/install) (3.38.4 or higher)
- [Dart SDK](https://dart.dev/get-dart)
- [Xcode](https://developer.apple.com/xcode/) (for iOS development on macOS)
- [Android Studio](https://developer.android.com/studio) (for Android development)
- iOS Simulator or Physical iOS Device
- Android Emulator or Physical Android Device

### For Backend Development:
- [Node.js](https://nodejs.org/) (v18+ recommended)
- [MongoDB](https://www.mongodb.com/try/download/community) (running locally or cloud instance)
- npm or [yarn](https://yarnpkg.com/)

## 🛠️ Installation

### Backend Setup

1. **Clone the repository**
   ```bash
   git clone https://github.com/yourusername/gold-app.git
   cd gold-app/backend
   ```

2. **Install dependencies**
   ```bash
   npm install
   ```

3. **Configure environment variables**

   Create a `.env` file in the backend directory:
   ```env
   PORT=5001
   MONGO_URI=mongodb://localhost:27017/gold_jewelry
   JWT_SECRET=your_super_secret_jwt_key_change_this
   NODE_ENV=development
   SESSION_SECRET=your_session_secret_key_change_this
   ```

4. **Start MongoDB**
   ```bash
   # macOS with Homebrew
   brew services start mongodb-community

   # Linux
   sudo systemctl start mongod

   # Or run mongod directly
   mongod --dbpath /path/to/your/data/directory
   ```

5. **Run the development server**
   ```bash
   npm run dev
   ```

   Server will start on `http://localhost:5001`

### Mobile App Setup

1. **Navigate to the app directory**
   ```bash
   cd ../gold
   ```

2. **Install Flutter dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure API endpoint**

   Open `lib/core/network/api_constants.dart` and update the IP address:
   ```dart
   static const String localNetworkIp = '192.168.x.x'; // Your computer's local IP
   ```

   To find your IP address:
   ```bash
   # macOS/Linux
   ifconfig | grep "inet " | grep -v 127.0.0.1

   # Windows
   ipconfig
   ```

4. **Install iOS dependencies** (iOS only)
   ```bash
   cd ios
   pod install
   cd ..
   ```

5. **Run the app**
   ```bash
   # List available devices
   flutter devices

   # Run on specific device
   flutter run -d <device-id>

   # Or simply
   flutter run
   ```

## 📱 Running on Physical Device

### iOS Device:
1. Connect your iPhone via USB
2. Trust the computer on your iPhone
3. Open Xcode workspace:
   ```bash
   open ios/Runner.xcworkspace
   ```
4. In Xcode:
   - Select your iPhone as the target device
   - Go to **Signing & Capabilities** tab
   - Select your development team
   - Ensure "Automatically manage signing" is checked
5. Make sure iPhone and Mac are on the **same WiFi network**
6. Run:
   ```bash
   flutter run
   ```

### Android Device:
1. Enable **Developer Options** on your Android device:
   - Go to Settings → About Phone
   - Tap "Build Number" 7 times
2. Enable **USB Debugging** in Developer Options
3. Connect device via USB
4. Authorize the computer on your device
5. Make sure device and computer are on the **same WiFi network**
6. Run:
   ```bash
   flutter run
   ```

## 🌐 Network Configuration

When testing on physical devices, ensure:
1. Both device and computer are connected to the **same WiFi network**
2. Your computer's firewall allows connections on port 5001
3. The `localNetworkIp` in `api_constants.dart` matches your computer's IP
4. MongoDB is running and accessible

To test the connection:
```bash
# On your mobile device's browser, visit:
http://YOUR_IP_ADDRESS:5001
# You should see "API Running"
```

## 🎨 App Structure

```
lib/
├── core/                       # Core functionality
│   ├── network/               # API services and constants
│   ├── storage/               # Local storage management
│   └── utils/                 # Utility functions
├── features/                   # Feature modules
│   ├── auth/                  # Authentication
│   ├── home/                  # Home screen
│   ├── profile/               # User profile
│   ├── cart/                  # Shopping cart
│   ├── product_details/       # Product details
│   └── ...                    # Other features
├── routes/                     # App routing
├── theme/                      # App theming
├── utils/                      # Shared utilities
├── widgets/                    # Reusable widgets
└── main.dart                   # App entry point
```

## 🔑 API Documentation

### Base URL
```
Development: http://YOUR_IP:5001/api
Production: https://api.yourdomain.com/api
```

### Authentication Endpoints

#### Register User
```http
POST /api/auth/register
Content-Type: application/json

{
  "name": "John Doe",
  "email": "john@example.com",
  "phone": "+1234567890",
  "password": "password123"
}
```

#### Login
```http
POST /api/auth/login
Content-Type: application/json

{
  "email": "john@example.com",
  "password": "password123"
}
```

#### Get Profile
```http
GET /api/auth/profile
Authorization: Bearer <token>
```

#### Update Profile
```http
PUT /api/auth/profile
Authorization: Bearer <token>
Content-Type: application/json

{
  "name": "John Updated",
  "email": "john.new@example.com",
  "address": "123 Main St",
  "avatar": "/uploads/avatar.jpg"
}
```

## 🐛 Troubleshooting

### Common Issues

#### "Cannot connect to server"
- Ensure backend is running on correct port
- Check if device and computer are on same network
- Verify firewall settings
- Check IP address in `api_constants.dart`

#### "Command CodeSign failed with a nonzero exit code"
- Open Xcode and configure signing
- Remove revoked certificates from Keychain
- Clean DerivedData: `rm -rf ~/Library/Developer/Xcode/DerivedData`

#### "Permission denied" errors
- Check Info.plist has required permission descriptions
- Request permissions at runtime
- Use the AppPermissionHandler class

## 📦 Building for Production

### iOS
```bash
flutter clean
flutter pub get
flutter build ios --release
```

### Android
```bash
flutter clean
flutter pub get
flutter build apk --release
# Or for Play Store:
flutter build appbundle --release
```

## 🤝 Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## 📝 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 👥 Authors

- **Tarun Shani** - *Initial work* - [tarunshani00000@gmail.com](mailto:tarunshani00000@gmail.com)

## 🙏 Acknowledgments

- Flutter team for the amazing framework
- GetX for simplifying state management
- All open-source contributors

## 📞 Support

For support, email tarunshani00000@gmail.com or create an issue on GitHub.

---

<p align="center">
  Made with ❤️ and Flutter
</p>
