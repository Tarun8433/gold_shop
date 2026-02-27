import 'dart:io';
import 'package:flutter/foundation.dart';

class ApiConstants {
  // IMPORTANT: Change this to your computer's local network IP address
  // To find your IP: Open Terminal and run: ifconfig | grep "inet " | grep -v 127.0.0.1
  // For Mac: Usually starts with 192.168.x.x or 10.0.x.x
  static const String localNetworkIp =  '72.61.245.11';
  static const String serverPort = '5001';

  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:$serverPort/api';
    } else if (Platform.isAndroid) {
      // For Android emulator, use 10.0.2.2
      // For real Android device on same network, use localNetworkIp
      return 'http://$localNetworkIp:$serverPort/api';
    } else {
      // For iOS device on same network
      return 'http://$localNetworkIp:$serverPort/api';
    }
  }

  static String get imageBaseUrl {
    if (kIsWeb) {
      return 'http://localhost:$serverPort';
    } else if (Platform.isAndroid) {
      return 'http://$localNetworkIp:$serverPort';
    } else {
      return 'http://$localNetworkIp:$serverPort';
    }
  }

  // Auth
  static String get login => '$baseUrl/auth/login';
  static String get register => '$baseUrl/auth/register';
  static String get profile => '$baseUrl/auth/profile';
  static String get upload => '$baseUrl/upload';

  // Products
  static String getAllProducts({int page = 1, int limit = 10, String? category, String? sortBy}) {
    String url = '$baseUrl/products?page=$page&limit=$limit';
    if (category != null) url += '&category=$category';
    if (sortBy != null) url += '&sortBy=$sortBy';
    return url;
  }
  
  static String getProductById(String id) => '$baseUrl/products/$id';
  
  static String searchProducts(String query) => '$baseUrl/products/search?q=$query';
  
  static String getFeaturedProducts({int limit = 10}) => '$baseUrl/products/featured?limit=$limit';
  
  static String getNewArrivals({int limit = 10}) => '$baseUrl/products/new-arrivals?limit=$limit';
  
  static String getBestSellers({int limit = 10}) => '$baseUrl/products/best-sellers?limit=$limit';
  
  static String getRecommendations({int limit = 10}) => '$baseUrl/products/recommendations?limit=$limit';

  // Categories
  static String getAllCategories() => '$baseUrl/categories';
  static String getCategoryById(String id) => '$baseUrl/categories/$id';
  static String getCategoryProducts(String id) => '$baseUrl/categories/$id/products';

  // Cart
  static String get cart => '$baseUrl/cart';
  static String cartItem(String itemId) => '$baseUrl/cart/$itemId';
  static String get cartSync => '$baseUrl/cart/sync';
  static String isProductInCart(String productId) => '$baseUrl/cart/status/$productId';
  static String get validateCartCheckout => '$baseUrl/cart/validate-checkout';
  static String get cartCheckoutBreakdown => '$baseUrl/cart/checkout-breakdown';

  // Wishlist
  static String get wishlist => '$baseUrl/wishlist';
  static String wishlistItem(String productId) => '$baseUrl/wishlist/$productId';

  // Orders
  static String get orders => '$baseUrl/orders';
  static String orderById(String id) => '$baseUrl/orders/$id';
  static String cancelOrder(String id) => '$baseUrl/orders/$id/cancel';
  static String trackOrder(String id) => '$baseUrl/orders/$id/track';

  // Reviews
  static String productReviews(String productId) =>
      '$baseUrl/products/$productId/reviews';
  static String reviewById(String id) => '$baseUrl/reviews/$id';
  static String markReviewHelpful(String id) => '$baseUrl/reviews/$id/helpful';

  // Addresses
  static String get addresses => '$baseUrl/addresses';
  static String addressById(String id) => '$baseUrl/addresses/$id';
  static String defaultAddress(String id) => '$baseUrl/addresses/$id/default';

  // Notifications
  static String get notifications => '$baseUrl/notifications';
  static String notificationById(String id) => '$baseUrl/notifications/$id';
  static String get notificationsReadAll => '$baseUrl/notifications/read-all';
  static String get registerNotificationToken => '$baseUrl/notifications/register';

  // Payment
  static String get paymentIntent => '$baseUrl/payment/intent';
  static String get paymentVerify => '$baseUrl/payment/verify';
  static String get paymentMethods => '$baseUrl/payment/methods';
  static String paymentMethodById(String id) => '$baseUrl/payment/methods/$id';
  static String getEMIPlans(double amount) => '$baseUrl/payment/emi-plans?amount=$amount';
  static String get seedEMIPlans => '$baseUrl/payment/emi-plans/seed';

  // Banners
  static String get banners => '$baseUrl/banners';

  // Vouchers
  static String get vouchers => '$baseUrl/vouchers';
  static String get applyVoucher => '$baseUrl/vouchers/apply';
  static String voucherByCode(String code) => '$baseUrl/vouchers/$code';
  static String get myVouchers => '$baseUrl/vouchers/my-vouchers';

  // ============== Admin Endpoints ==============

  // Admin Dashboard
  static String get adminDashboardStats => '$baseUrl/admin/dashboard/stats';

  // Admin Products (CRUD)
  static String get adminProducts => '$baseUrl/admin/products';
  static String adminProductById(String id) => '$baseUrl/admin/products/$id';

  // Admin Categories (CRUD)
  static String get adminCategories => '$baseUrl/admin/categories';
  static String adminCategoryById(String id) => '$baseUrl/admin/categories/$id';

  // Admin Orders
  static String adminOrders({String? status}) {
    String url = '$baseUrl/admin/orders';
    if (status != null && status.isNotEmpty) url += '?status=$status';
    return url;
  }
  static String adminOrderById(String id) => '$baseUrl/admin/orders/$id';
  static String adminUpdateOrderStatus(String id) => '$baseUrl/admin/orders/$id/status';
  static String adminGenerateBill(String id) => '$baseUrl/admin/orders/$id/bill';

  // Admin Vouchers (CRUD)
  static String get adminVouchers => '$baseUrl/admin/vouchers';
  static String adminVoucherById(String id) => '$baseUrl/admin/vouchers/$id';
}
