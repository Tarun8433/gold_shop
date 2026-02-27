import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/product_model.dart';
import '../models/banner_model.dart';
import '../repositories/products_repository.dart';
import '../repositories/banner_repository.dart';

class ProductsController extends GetxController {
  final ProductsRepository _repository = ProductsRepository();
  final BannerRepository _bannerRepository = BannerRepository();

  ProductsRepository get repository => _repository;

  // Observable lists
  final RxList<ProductModel> allProducts = <ProductModel>[].obs;
  final RxList<ProductModel> featuredProducts = <ProductModel>[].obs;
  final RxList<ProductModel> newArrivals = <ProductModel>[].obs;
  final RxList<ProductModel> bestSellers = <ProductModel>[].obs;
  final RxList<ProductModel> recommendations = <ProductModel>[].obs;
  final RxList<BannerModel> banners = <BannerModel>[].obs;

  // Loading states
  final RxBool isLoadingProducts = false.obs;
  final RxBool isLoadingFeatured = false.obs;
  final RxBool isLoadingNewArrivals = false.obs;
  final RxBool isLoadingBestSellers = false.obs;
  final RxBool isLoadingRecommendations = false.obs;
  final RxBool isRefreshing = false.obs;
  final RxBool isLoadingBanners = false.obs;

  // Internet connection status
  final RxBool isOnline = true.obs;

  // Error messages
  final RxString errorMessage = ''.obs;

  // Selected category filter
  final RxString selectedCategory = ''.obs;

  @override
  void onInit() {
    super.onInit();
    _initConnectivityListener();
    loadAllData();
  }

  /// Initialize connectivity listener
  void _initConnectivityListener() {
    Connectivity().onConnectivityChanged.listen((ConnectivityResult result) {
      isOnline.value = result != ConnectivityResult.none;

      if (isOnline.value) {
        // When connection is restored, refresh data in background
        refreshAllData(showLoading: false);
      }
    });
  }

  /// Load all data (called on init)
  Future<void> loadAllData() async {
    await Future.wait([
      loadProducts(),
      loadFeaturedProducts(),
      loadNewArrivals(),
      loadBestSellers(),
      loadRecommendations(),
      loadBanners(),
    ]);
  }

  /// Load all products
  Future<void> loadProducts({String? category}) async {
    try {
      isLoadingProducts.value = true;
      errorMessage.value = '';

      if (category != null) {
        selectedCategory.value = category;
      }

      final products = await _repository.getProducts(
        category: selectedCategory.value.isEmpty ? null : selectedCategory.value,
      );

      allProducts.value = products;
    } catch (e) {
      print('Load Products Error: $e');
      errorMessage.value = 'Failed to load products';
      _showErrorSnackbar('Failed to load products');
    } finally {
      isLoadingProducts.value = false;
    }
  }

  /// Load featured products
  Future<void> loadFeaturedProducts() async {
    try {
      isLoadingFeatured.value = true;

      final products = await _repository.getFeaturedProducts(limit: 10);
      featuredProducts.value = products;
    } catch (e) {
      print('Load Featured Products Error: $e');
    } finally {
      isLoadingFeatured.value = false;
    }
  }

  /// Load new arrivals
  Future<void> loadNewArrivals() async {
    try {
      isLoadingNewArrivals.value = true;

      final products = await _repository.getNewArrivals(limit: 10);
      newArrivals.value = products;
    } catch (e) {
      print('Load New Arrivals Error: $e');
    } finally {
      isLoadingNewArrivals.value = false;
    }
  }

  /// Load best sellers
  Future<void> loadBestSellers() async {
    try {
      isLoadingBestSellers.value = true;

      final products = await _repository.getBestSellers(limit: 10);
      bestSellers.value = products;
    } catch (e) {
      print('Load Best Sellers Error: $e');
    } finally {
      isLoadingBestSellers.value = false;
    }
  }

  /// Load recommendations
  Future<void> loadRecommendations() async {
    try {
      isLoadingRecommendations.value = true;

      final products = await _repository.getRecommendations(limit: 10);
      recommendations.value = products;
    } catch (e) {
      print('Load Recommendations Error: $e');
    } finally {
      isLoadingRecommendations.value = false;
    }
  }

  Future<void> loadBanners() async {
    try {
      isLoadingBanners.value = true;
      final result = await _bannerRepository.getBanners();
      banners.value = result;
    } catch (e) {
      print('Load Banners Error: $e');
    } finally {
      isLoadingBanners.value = false;
    }
  }

  /// Refresh all data (pull-to-refresh)
  Future<void> refreshAllData({bool showLoading = true}) async {
    try {
      if (showLoading) {
        isRefreshing.value = true;
      }

      final hasInternet = await _repository.hasInternetConnection();
      if (!hasInternet) {
        if (showLoading) {
          _showInfoSnackbar('No internet connection. Showing cached data.');
        }
        return;
      }

      // Force refresh from API
      await Future.wait([
        _repository.forceRefreshProducts(),
        _refreshFeaturedProducts(),
        _refreshNewArrivals(),
        _refreshBestSellers(),
        _refreshRecommendations(),
        _refreshBanners(),
      ]);

      // Reload all data
      await loadAllData();

      if (showLoading) {
        _showSuccessSnackbar('Data refreshed successfully');
      }
    } catch (e) {
      print('Refresh All Data Error: $e');
      if (showLoading) {
        _showErrorSnackbar('Failed to refresh data');
      }
    } finally {
      if (showLoading) {
        isRefreshing.value = false;
      }
    }
  }

  Future<void> _refreshFeaturedProducts() async {
    try {
      await _repository.getFeaturedProducts(limit: 10);
    } catch (e) {
      print('Refresh Featured Error: $e');
    }
  }

  Future<void> _refreshNewArrivals() async {
    try {
      await _repository.getNewArrivals(limit: 10);
    } catch (e) {
      print('Refresh New Arrivals Error: $e');
    }
  }

  Future<void> _refreshBestSellers() async {
    try {
      await _repository.getBestSellers(limit: 10);
    } catch (e) {
      print('Refresh Best Sellers Error: $e');
    }
  }

  Future<void> _refreshRecommendations() async {
    try {
      await _repository.getRecommendations(limit: 10);
    } catch (e) {
      print('Refresh Recommendations Error: $e');
    }
  }

  Future<void> _refreshBanners() async {
    try {
      final result = await _bannerRepository.getBanners();
      banners.assignAll(result);
    } catch (e) {
      print('Refresh Banners Error: $e');
    }
  }

  /// Search products
  Future<List<ProductModel>> searchProducts(String query) async {
    try {
      if (query.isEmpty) {
        return [];
      }

      return await _repository.searchProducts(query);
    } catch (e) {
      print('Search Products Error: $e');
      _showErrorSnackbar('Failed to search products');
      return [];
    }
  }

  /// Filter products by category
  void filterByCategory(String category) {
    selectedCategory.value = category;
    loadProducts(category: category);
  }

  /// Clear category filter
  void clearCategoryFilter() {
    selectedCategory.value = '';
    loadProducts();
  }

  /// Get product by ID
  Future<ProductModel?> getProductById(String id) async {
    try {
      return await _repository.getProductById(id);
    } catch (e) {
      print('Get Product By ID Error: $e');
      _showErrorSnackbar('Failed to load product details');
      return null;
    }
  }

  /// Clear cache
  Future<void> clearCache() async {
    try {
      await _repository.clearCache();
      allProducts.clear();
      featuredProducts.clear();
      newArrivals.clear();
      bestSellers.clear();
      recommendations.clear();

      _showSuccessSnackbar('Cache cleared successfully');

      // Reload data
      await loadAllData();
    } catch (e) {
      print('Clear Cache Error: $e');
      _showErrorSnackbar('Failed to clear cache');
    }
  }

  // Snackbar helpers
  void _showSuccessSnackbar(String message) {
    Get.snackbar(
      'Success',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green.withValues(alpha: 0.8),
      colorText: Colors.white,
      duration: const Duration(seconds: 2),
    );
  }

  void _showErrorSnackbar(String message) {
    Get.snackbar(
      'Error',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red.withValues(alpha: 0.8),
      colorText: Colors.white,
      duration: const Duration(seconds: 3),
    );
  }

  void _showInfoSnackbar(String message) {
    Get.snackbar(
      'Info',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.blue.withValues(alpha: 0.8),
      colorText: Colors.white,
      duration: const Duration(seconds: 2),
    );
  }

  @override
  void onClose() {
    // Clean up if needed
    super.onClose();
  }
}
