import 'dart:developer';
import 'dart:io';
import 'package:get/get.dart';
import '../../home/models/product_model.dart';
import '../../home/models/banner_model.dart';
import '../../categories/models/category_model.dart';
import '../../order/models/order_model.dart';
import '../models/voucher_model.dart';
import '../repositories/admin_repository.dart';

class AdminController extends GetxController {
  final AdminRepository _repository = AdminRepository();

  // Dashboard Stats
  final RxMap<String, dynamic> dashboardStats = <String, dynamic>{}.obs;
  final RxBool isLoadingStats = false.obs;

  // Products
  final RxList<ProductModel> products = <ProductModel>[].obs;
  final RxBool isLoadingProducts = false.obs;

  // Categories
  final RxList<CategoryModel> categories = <CategoryModel>[].obs;
  final RxBool isLoadingCategories = false.obs;

  // Orders
  final RxList<OrderModel> orders = <OrderModel>[].obs;
  final RxBool isLoadingOrders = false.obs;
  final RxString selectedOrderStatus = ''.obs;

  // Vouchers
  final RxList<VoucherModel> vouchers = <VoucherModel>[].obs;
  final RxBool isLoadingVouchers = false.obs;

  final RxList<BannerModel> banners = <BannerModel>[].obs;
  final RxBool isLoadingBanners = false.obs;

  // Customers
  final RxList<Map<String, dynamic>> customers = <Map<String, dynamic>>[].obs;
  final RxBool isLoadingCustomers = false.obs;
  final RxInt customersTotal = 0.obs;
  final RxInt customersPage = 1.obs;
  final RxInt customersPages = 1.obs;
  final RxSet<String> selectedCustomerIds = <String>{}.obs;

  // General
  final RxBool isUploading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadDashboardStats();
  }

  // ============== Dashboard ==============
  Future<void> loadDashboardStats() async {
    isLoadingStats.value = true;
    try {
      final stats = await _repository.getDashboardStats();
      dashboardStats.value = stats;
    } catch (e) {
      Get.snackbar('Error', 'Failed to load dashboard stats');
    } finally {
      isLoadingStats.value = false;
    }
  }

  // ============== Products ==============
  Future<void> loadProducts() async {
    isLoadingProducts.value = true;
    try {
      final result = await _repository.getAllProducts(limit: 100);
      products.value = result;
    } catch (e) {
      Get.snackbar('Error', 'Failed to load products');
    } finally {
      isLoadingProducts.value = false;
    }
  }

  Future<String?> uploadImage(File file) async {
    isUploading.value = true;
    try {
      final url = await _repository.uploadImage(file);
      return url;
    } catch (e) {
      Get.snackbar('Error', 'Failed to upload image');
      return null;
    } finally {
      isUploading.value = false;
    }
  }

  Future<bool> createProduct(Map<String, dynamic> productData) async {
    try {
      final product = await _repository.createProduct(productData);
      if (product != null) {
        products.insert(0, product);
        Get.snackbar('Success', 'Product created successfully');
        return true;
      }
      return false;
    } catch (e) {
      Get.snackbar('Error', 'Failed to create product: $e');
      return false;
    }
  }

  Future<bool> updateProduct(String id, Map<String, dynamic> productData) async {
    try {
      final product = await _repository.updateProduct(id, productData);
      if (product != null) {
        final index = products.indexWhere((p) => p.id == id);
        if (index != -1) {
          products[index] = product;
        }
        Get.snackbar('Success', 'Product updated successfully');
        return true;
      }
      return false;
    } catch (e) {
      Get.snackbar('Error', 'Failed to update product: $e');
      return false;
    }
  }

  Future<bool> deleteProduct(String id) async {
    try {
      final success = await _repository.deleteProduct(id);
      if (success) {
        products.removeWhere((p) => p.id == id);
        Get.snackbar('Success', 'Product deleted successfully');
        return true;
      }
      Get.snackbar('Error', 'Failed to delete product');
      return false;
    } catch (e) {
      Get.snackbar('Error', 'Failed to delete product: $e');
      return false;
    }
  }

  // ============== Categories ==============
  Future<void> loadCategories() async {
    isLoadingCategories.value = true;
    try {
      final result = await _repository.getAllCategories();
      log("Categories: $result");
      categories.value = result;
    } catch (e) {
      Get.snackbar('Error', 'Failed to load categories');
    } finally {
      isLoadingCategories.value = false;
    }
  }

  Future<bool> createCategory(Map<String, dynamic> categoryData) async {
    try {
      final category = await _repository.createCategory(categoryData);
      if (category != null) {
        categories.insert(0, category);
        Get.snackbar('Success', 'Category created successfully');
        return true;
      }
      return false;
    } catch (e) {
      Get.snackbar('Error', 'Failed to create category: $e');
      return false;
    }
  }

  Future<bool> updateCategory(String id, Map<String, dynamic> categoryData) async {
    try {
      final category = await _repository.updateCategory(id, categoryData);
      if (category != null) {
        final index = categories.indexWhere((c) => c.id == id);
        if (index != -1) {
          categories[index] = category;
        }
        Get.snackbar('Success', 'Category updated successfully');
        return true;
      }
      return false;
    } catch (e) {
      Get.snackbar('Error', 'Failed to update category: $e');
      return false;
    }
  }

  Future<bool> deleteCategory(String id) async {
    try {
      final success = await _repository.deleteCategory(id);
      if (success) {
        categories.removeWhere((c) => c.id == id);
        Get.snackbar('Success', 'Category deleted successfully');
        return true;
      }
      Get.snackbar('Error', 'Failed to delete category');
      return false;
    } catch (e) {
      Get.snackbar('Error', 'Failed to delete category: $e');
      return false;
    }
  }

  // ============== Orders ==============
  Future<void> loadOrders({String? status}) async {
    isLoadingOrders.value = true;
    selectedOrderStatus.value = status ?? '';
    try {
      final result = await _repository.getAllOrders(status: status);
      orders.value = result;
    } catch (e) {
      Get.snackbar('Error', 'Failed to load orders');
    } finally {
      isLoadingOrders.value = false;
    }
  }

  Future<bool> updateOrderStatus(String id, String status) async {
    try {
      final order = await _repository.updateOrderStatus(id, status);
      if (order != null) {
        final index = orders.indexWhere((o) => o.id == id);
        if (index != -1) {
          orders[index] = order;
        }
        Get.snackbar('Success', 'Order status updated successfully');
        return true;
      }
      return false;
    } catch (e) {
      Get.snackbar('Error', 'Failed to update order status: $e');
      return false;
    }
  }

  Future<Map<String, dynamic>?> generateBill(String orderId) async {
    try {
      final bill = await _repository.generateBill(orderId);
      if (bill != null) {
        Get.snackbar('Success', 'Bill generated successfully');
        return bill;
      }
      Get.snackbar('Error', 'Failed to generate bill');
      return null;
    } catch (e) {
      Get.snackbar('Error', 'Failed to generate bill: $e');
      return null;
    }
  }

  // ============== Vouchers ==============
  Future<void> loadVouchers() async {
    isLoadingVouchers.value = true;
    try {
      final result = await _repository.getAllVouchers();
      vouchers.value = result;
    } catch (e) {
      Get.snackbar('Error', 'Failed to load vouchers');
    } finally {
      isLoadingVouchers.value = false;
    }
  }

  Future<bool> createVoucher(Map<String, dynamic> voucherData) async {
    try {
      final voucher = await _repository.createVoucher(voucherData);
      if (voucher != null) {
        vouchers.insert(0, voucher);
        Get.snackbar('Success', 'Voucher created successfully');
        return true;
      }
      return false;
    } catch (e) {
      Get.snackbar('Error', 'Failed to create voucher: $e');
      return false;
    }
  }

  Future<bool> updateVoucher(String id, Map<String, dynamic> voucherData) async {
    try {
      final voucher = await _repository.updateVoucher(id, voucherData);
      if (voucher != null) {
        final index = vouchers.indexWhere((v) => v.id == id);
        if (index != -1) {
          vouchers[index] = voucher;
        }
        Get.snackbar('Success', 'Voucher updated successfully');
        return true;
      }
      return false;
    } catch (e) {
      Get.snackbar('Error', 'Failed to update voucher: $e');
      return false;
    }
  }

  Future<bool> deleteVoucher(String id) async {
    try {
      final success = await _repository.deleteVoucher(id);
      if (success) {
        vouchers.removeWhere((v) => v.id == id);
        Get.snackbar('Success', 'Voucher deleted successfully');
        return true;
      }
      Get.snackbar('Error', 'Failed to delete voucher');
      return false;
    } catch (e) {
      Get.snackbar('Error', 'Failed to delete voucher: $e');
      return false;
    }
  }

  Future<void> loadBanners() async {
    isLoadingBanners.value = true;
    try {
      final result = await _repository.getAllBanners();
      banners.value = result;
    } catch (e) {
      Get.snackbar('Error', 'Failed to load banners');
    } finally {
      isLoadingBanners.value = false;
    }
  }

  Future<bool> createBanner(Map<String, dynamic> bannerData) async {
    try {
      final banner = await _repository.createBanner(bannerData);
      if (banner != null) {
        banners.insert(0, banner);
        Get.snackbar('Success', 'Banner created successfully');
        return true;
      }
      return false;
    } catch (e) {
      Get.snackbar('Error', 'Failed to create banner: $e');
      return false;
    }
  }

  Future<bool> updateBanner(String id, Map<String, dynamic> bannerData) async {
    try {
      final banner = await _repository.updateBanner(id, bannerData);
      if (banner != null) {
        final index = banners.indexWhere((b) => b.id == id);
        if (index != -1) {
          banners[index] = banner;
        }
        Get.snackbar('Success', 'Banner updated successfully');
        return true;
      }
      return false;
    } catch (e) {
      Get.snackbar('Error', 'Failed to update banner: $e');
      return false;
    }
  }

  Future<bool> deleteBanner(String id) async {
    try {
      final success = await _repository.deleteBanner(id);
      if (success) {
        banners.removeWhere((b) => b.id == id);
        Get.snackbar('Success', 'Banner deleted successfully');
        return true;
      }
      Get.snackbar('Error', 'Failed to delete banner');
      return false;
    } catch (e) {
      Get.snackbar('Error', 'Failed to delete banner: $e');
      return false;
    }
  }

  // ============== Customers ==============
  Future<void> loadCustomers({
    int page = 1,
    String? search,
    bool? emiEnabled,
    bool? partialEnabled,
  }) async {
    isLoadingCustomers.value = true;
    try {
      final result = await _repository.getAllCustomers(
        page: page,
        search: search,
        emiEnabled: emiEnabled,
        partialEnabled: partialEnabled,
      );
      customers.value = List<Map<String, dynamic>>.from(result['customers'] ?? []);
      customersTotal.value = result['total'] ?? 0;
      customersPage.value = result['page'] ?? 1;
      customersPages.value = result['pages'] ?? 1;
    } catch (e) {
      Get.snackbar('Error', 'Failed to load customers');
    } finally {
      isLoadingCustomers.value = false;
    }
  }

  Future<Map<String, dynamic>?> getCustomerDetails(String customerId) async {
    try {
      return await _repository.getCustomerById(customerId);
    } catch (e) {
      Get.snackbar('Error', 'Failed to load customer details');
      return null;
    }
  }

  Future<bool> updateCustomerPaymentSettings(
    String customerId,
    Map<String, dynamic> settings,
  ) async {
    try {
      final result = await _repository.updateCustomerPaymentSettings(customerId, settings);
      if (result != null) {
        // Update local customer in list
        final index = customers.indexWhere((c) => c['_id'] == customerId);
        if (index != -1) {
          customers[index]['paymentSettings'] = result['customer']['paymentSettings'];
          customers.refresh();
        }
        Get.snackbar('Success', 'Payment settings updated successfully');
        return true;
      }
      return false;
    } catch (e) {
      Get.snackbar('Error', 'Failed to update payment settings: $e');
      return false;
    }
  }

  Future<bool> bulkUpdatePaymentSettings(Map<String, dynamic> settings) async {
    if (selectedCustomerIds.isEmpty) {
      Get.snackbar('Error', 'No customers selected');
      return false;
    }
    try {
      final result = await _repository.bulkUpdatePaymentSettings(
        selectedCustomerIds.toList(),
        settings,
      );
      if (result != null) {
        Get.snackbar('Success', 'Payment settings updated for ${result['modifiedCount']} customers');
        selectedCustomerIds.clear();
        await loadCustomers();
        return true;
      }
      return false;
    } catch (e) {
      Get.snackbar('Error', 'Failed to update payment settings: $e');
      return false;
    }
  }

  void toggleCustomerSelection(String customerId) {
    if (selectedCustomerIds.contains(customerId)) {
      selectedCustomerIds.remove(customerId);
    } else {
      selectedCustomerIds.add(customerId);
    }
  }

  void selectAllCustomers() {
    selectedCustomerIds.addAll(customers.map((c) => c['_id'] as String));
  }

  void clearCustomerSelection() {
    selectedCustomerIds.clear();
  }

  // ============== Helpers ==============
  int get totalProducts => products.length;
  int get totalCategories => categories.length;
  int get totalOrders => orders.length;
  int get totalVouchers => vouchers.length;
  int get totalBanners => banners.length;
  int get totalCustomers => customersTotal.value;

  int get pendingOrders => orders.where((o) => o.status == 'pending').length;
  int get processingOrders => orders.where((o) => o.status == 'processing').length;
  int get shippedOrders => orders.where((o) => o.status == 'shipped').length;
  int get deliveredOrders => orders.where((o) => o.status == 'delivered').length;

  int get activeVouchers => vouchers.where((v) => v.isValid).length;
  int get expiredVouchers => vouchers.where((v) => v.isExpired).length;

  int get emiEnabledCustomers => customers.where((c) {
    final settings = c['paymentSettings'] as Map<String, dynamic>?;
    return settings?['emiEnabled'] == true;
  }).length;

  int get partialPaymentEnabledCustomers => customers.where((c) {
    final settings = c['paymentSettings'] as Map<String, dynamic>?;
    return settings?['partialPaymentEnabled'] == true;
  }).length;

  double get totalRevenue {
    return orders
        .where((o) => o.status == 'delivered')
        .fold(0.0, (sum, order) => sum + order.totalAmount);
  }
}
