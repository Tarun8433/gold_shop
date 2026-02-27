import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get/get.dart';
import '../../../core/database/database_helper.dart';
import '../../../core/network/api_constants.dart';
import '../../../core/network/api_service.dart';
import '../models/product_model.dart';
import '../models/review_model.dart';

class ProductsRepository {
  final ApiService _apiService = Get.find<ApiService>();
  final DatabaseHelper _databaseHelper = DatabaseHelper.instance;

  /// Check if device has internet connection
  Future<bool> hasInternetConnection() async {
    final connectivityResult = await Connectivity().checkConnectivity();
    return connectivityResult != ConnectivityResult.none;
  }

  /// Get all products with offline-first approach
  /// 1. Return data from local database immediately
  /// 2. Fetch from API in background if internet available
  /// 3. Update local database with fresh data
  Future<List<ProductModel>> getProducts({
    int page = 1,
    int limit = 10,
    String? category,
    String? sortBy,
  }) async {
    try {
      // First, try to get from local database
      final localProducts = await _getProductsFromLocal(
        category: category,
        limit: limit,
      );

      // Return local data immediately if available
      if (localProducts.isNotEmpty) {
        // Fetch from API in background to update cache
        _fetchAndCacheProducts(
          page: page,
          limit: limit,
          category: category,
          sortBy: sortBy,
        );
        return localProducts;
      }

      // If no local data, fetch from API
      final hasInternet = await hasInternetConnection();
      if (hasInternet) {
        return await _fetchAndCacheProducts(
          page: page,
          limit: limit,
          category: category,
          sortBy: sortBy,
        );
      }

      // No local data and no internet
      return [];
    } catch (e) {
      print('Get Products Error: $e');
      // Return local data as fallback
      return await _getProductsFromLocal(category: category, limit: limit);
    }
  }

  /// Get products from local database
  Future<List<ProductModel>> _getProductsFromLocal({
    String? category,
    int? limit,
  }) async {
    if (category != null) {
      return await _databaseHelper.getProductsByCategory(category, limit: limit);
    }
    return await _databaseHelper.getAllProducts(limit: limit);
  }

  /// Fetch products from API and cache in local database
  Future<List<ProductModel>> _fetchAndCacheProducts({
    int page = 1,
    int limit = 10,
    String? category,
    String? sortBy,
  }) async {
    try {
      // Build URL with query parameters
      final url = ApiConstants.getAllProducts(
        page: page,
        limit: limit,
        category: category,
        sortBy: sortBy,
      );

      // Fetch from API
      final response = await _apiService.get(url);
      final List<dynamic> productsJson = response['products'] ?? [];

      final products = productsJson
          .map((json) => ProductModel.fromJson(json))
          .toList();

      // Cache in local database
      if (products.isNotEmpty) {
        // If it's the first page, refresh all products
        if (page == 1) {
          await _databaseHelper.refreshProducts(products);
        } else {
          await _databaseHelper.insertProducts(products);
        }
      }

      return products;
    } catch (e) {
      print('Fetch and Cache Products Error: $e');
      rethrow;
    }
  }

  /// Get product by ID
  Future<ProductModel?> getProductById(String id) async {
    try {
      // Try local database first
      final localProduct = await _databaseHelper.getProductById(id);

      // Fetch from API in background if internet available
      final hasInternet = await hasInternetConnection();
      if (hasInternet) {
        _fetchAndCacheProductById(id);
      }

      if (localProduct != null) {
        return localProduct;
      }

      // If not in local database and has internet, wait for API response
      if (hasInternet) {
        return await _fetchAndCacheProductById(id);
      }

      return null;
    } catch (e) {
      print('Get Product By ID Error: $e');
      return await _databaseHelper.getProductById(id);
    }
  }

  /// Fetch single product from API and cache
  Future<ProductModel?> _fetchAndCacheProductById(String id) async {
    try {
      final url = ApiConstants.getProductById(id);
      final response = await _apiService.get(url);

      final product = ProductModel.fromJson(response);

      // Cache in local database
      await _databaseHelper.insertProduct(product);

      return product;
    } catch (e) {
      print('Fetch and Cache Product By ID Error: $e');
      rethrow;
    }
  }

  /// Get featured products
  Future<List<ProductModel>> getFeaturedProducts({int limit = 10}) async {
    try {
      // Try local database first
      final localProducts = await _databaseHelper.getFeaturedProducts(limit: limit);

      // Fetch from API in background
      final hasInternet = await hasInternetConnection();
      if (hasInternet) {
        _fetchAndCacheFeaturedProducts(limit: limit);
      }

      if (localProducts.isNotEmpty) {
        return localProducts;
      }

      // If no local data and has internet, wait for API response
      if (hasInternet) {
        return await _fetchAndCacheFeaturedProducts(limit: limit);
      }

      return [];
    } catch (e) {
      print('Get Featured Products Error: $e');
      return await _databaseHelper.getFeaturedProducts(limit: limit);
    }
  }

  Future<List<ProductModel>> _fetchAndCacheFeaturedProducts({int limit = 10}) async {
    try {
      final url = ApiConstants.getFeaturedProducts(limit: limit);
      final response = await _apiService.get(url);

      final List<dynamic> productsJson = response is List ? response : [];
      final products = productsJson
          .map((json) => ProductModel.fromJson(json))
          .toList();

      // Cache in local database
      if (products.isNotEmpty) {
        await _databaseHelper.insertProducts(products);
      }

      return products;
    } catch (e) {
      print('Fetch Featured Products Error: $e');
      rethrow;
    }
  }

  /// Get new arrivals
  Future<List<ProductModel>> getNewArrivals({int limit = 10}) async {
    try {
      final localProducts = await _databaseHelper.getNewArrivals(limit: limit);

      final hasInternet = await hasInternetConnection();
      if (hasInternet) {
        _fetchAndCacheNewArrivals(limit: limit);
      }

      if (localProducts.isNotEmpty) {
        return localProducts;
      }

      if (hasInternet) {
        return await _fetchAndCacheNewArrivals(limit: limit);
      }

      return [];
    } catch (e) {
      print('Get New Arrivals Error: $e');
      return await _databaseHelper.getNewArrivals(limit: limit);
    }
  }

  Future<List<ProductModel>> _fetchAndCacheNewArrivals({int limit = 10}) async {
    try {
      final url = ApiConstants.getNewArrivals(limit: limit);
      final response = await _apiService.get(url);

      final List<dynamic> productsJson = response is List ? response : [];
      final products = productsJson
          .map((json) => ProductModel.fromJson(json))
          .toList();

      if (products.isNotEmpty) {
        await _databaseHelper.insertProducts(products);
      }

      return products;
    } catch (e) {
      print('Fetch New Arrivals Error: $e');
      rethrow;
    }
  }

  /// Get best sellers
  Future<List<ProductModel>> getBestSellers({int limit = 10}) async {
    try {
      final localProducts = await _databaseHelper.getBestSellers(limit: limit);

      final hasInternet = await hasInternetConnection();
      if (hasInternet) {
        _fetchAndCacheBestSellers(limit: limit);
      }

      if (localProducts.isNotEmpty) {
        return localProducts;
      }

      if (hasInternet) {
        return await _fetchAndCacheBestSellers(limit: limit);
      }

      return [];
    } catch (e) {
      print('Get Best Sellers Error: $e');
      return await _databaseHelper.getBestSellers(limit: limit);
    }
  }

  Future<List<ProductModel>> _fetchAndCacheBestSellers({int limit = 10}) async {
    try {
      final url = '${ApiConstants.baseUrl}/products/best-sellers?limit=$limit';
      final response = await _apiService.get(url);

      final List<dynamic> productsJson = response is List ? response : [];
      final products = productsJson
          .map((json) => ProductModel.fromJson(json))
          .toList();

      if (products.isNotEmpty) {
        await _databaseHelper.insertProducts(products);
      }

      return products;
    } catch (e) {
      print('Fetch Best Sellers Error: $e');
      rethrow;
    }
  }

  /// Get recommendations
  Future<List<ProductModel>> getRecommendations({int limit = 10}) async {
    try {
      final localProducts = await _databaseHelper.getRecommendations(limit: limit);

      final hasInternet = await hasInternetConnection();
      if (hasInternet) {
        _fetchAndCacheRecommendations(limit: limit);
      }

      if (localProducts.isNotEmpty) {
        return localProducts;
      }

      if (hasInternet) {
        return await _fetchAndCacheRecommendations(limit: limit);
      }

      return [];
    } catch (e) {
      print('Get Recommendations Error: $e');
      return await _databaseHelper.getRecommendations(limit: limit);
    }
  }

  Future<List<ProductModel>> _fetchAndCacheRecommendations({int limit = 10}) async {
    try {
      final url = ApiConstants.getRecommendations(limit: limit);
      final response = await _apiService.get(url);

      final List<dynamic> productsJson = response is List ? response : [];
      final products = productsJson
          .map((json) => ProductModel.fromJson(json))
          .toList();

      if (products.isNotEmpty) {
        await _databaseHelper.insertProducts(products);
      }

      return products;
    } catch (e) {
      print('Fetch Recommendations Error: $e');
      rethrow;
    }
  }

  /// Search products
  Future<List<ProductModel>> searchProducts(String query) async {
    try {
      final hasInternet = await hasInternetConnection();

      if (hasInternet) {
        // Search from API
        final url = ApiConstants.searchProducts(query);
        final response = await _apiService.get(url);

        final List<dynamic> productsJson = response['products'] ?? [];
        final products = productsJson
            .map((json) => ProductModel.fromJson(json))
            .toList();

        // Cache search results
        if (products.isNotEmpty) {
          await _databaseHelper.insertProducts(products);
        }

        return products;
      } else {
        // Search from local database when offline
        return await _databaseHelper.searchProducts(query);
      }
    } catch (e) {
      print('Search Products Error: $e');
      // Fallback to local search
      return await _databaseHelper.searchProducts(query);
    }
  }

  /// Force refresh products from API
  Future<List<ProductModel>> forceRefreshProducts() async {
    try {
      final hasInternet = await hasInternetConnection();

      if (!hasInternet) {
        throw Exception('No internet connection');
      }

      return await _fetchAndCacheProducts(page: 1, limit: 50);
    } catch (e) {
      print('Force Refresh Products Error: $e');
      rethrow;
    }
  }

  /// Clear local cache
  Future<void> clearCache() async {
    await _databaseHelper.deleteAllProducts();
  }

  /// Reviews APIs
  Future<List<ReviewModel>> getProductReviews(String productId) async {
    try {
      final url = ApiConstants.productReviews(productId);
      final response = await _apiService.get(url);
      final List<dynamic> reviewsJson = response as List<dynamic>;
      return reviewsJson
          .map((json) => ReviewModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Get Product Reviews Error: $e');
      return [];
    }
  }

  Future<List<ReviewModel>> addProductReview({
    required String productId,
    required int rating,
    required String comment,
  }) async {
    final url = ApiConstants.productReviews(productId);
    final body = {
      'rating': rating,
      'comment': comment,
    };
    final response = await _apiService.post(url, body);
    final List<dynamic> reviewsJson = response as List<dynamic>;
    return reviewsJson
        .map((json) => ReviewModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<ReviewModel> updateReview({
    required String reviewId,
    int? rating,
    String? comment,
  }) async {
    final url = ApiConstants.reviewById(reviewId);
    final Map<String, dynamic> body = {};
    if (rating != null) body['rating'] = rating;
    if (comment != null) body['comment'] = comment;

    final response = await _apiService.put(url, body);
    return ReviewModel.fromJson(response as Map<String, dynamic>);
  }

  Future<void> deleteReview(String reviewId) async {
    final url = ApiConstants.reviewById(reviewId);
    await _apiService.delete(url);
  }

  Future<ReviewModel> markReviewHelpful(String reviewId) async {
    final url = ApiConstants.markReviewHelpful(reviewId);
    final response = await _apiService.post(url, {});
    return ReviewModel.fromJson(response as Map<String, dynamic>);
  }
}
