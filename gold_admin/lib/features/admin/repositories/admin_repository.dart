import 'dart:io';
import 'package:get/get.dart';
import '../../../core/network/api_constants.dart';
import '../../../core/network/api_service.dart';
import '../../home/models/product_model.dart';
import '../../home/models/banner_model.dart';
import '../../categories/models/category_model.dart';
import '../../order/models/order_model.dart';
import '../models/voucher_model.dart';

class AdminRepository {
  final ApiService _apiService = Get.find<ApiService>();

  // ============== Dashboard Stats ==============
  Future<Map<String, dynamic>> getDashboardStats() async {
    try {
      final response = await _apiService.get('${ApiConstants.baseUrl}/admin/dashboard/stats');
      return response as Map<String, dynamic>;
    } catch (e) {
      print('Get Dashboard Stats Error: $e');
      return {};
    }
  }

  // ============== Products ==============
  Future<List<ProductModel>> getAllProducts({int page = 1, int limit = 50}) async {
    try {
      final url = ApiConstants.getAllProducts(page: page, limit: limit);
      final response = await _apiService.get(url);
      final List<dynamic> productsJson = response['products'] ?? [];
      return productsJson.map((json) => ProductModel.fromJson(json)).toList();
    } catch (e) {
      print('Get All Products Error: $e');
      return [];
    }
  }

  Future<ProductModel?> createProduct(Map<String, dynamic> productData) async {
    try {
      final response = await _apiService.post(
        '${ApiConstants.baseUrl}/products',
        productData,
      );
      return ProductModel.fromJson(response);
    } catch (e) {
      print('Create Product Error: $e');
      rethrow;
    }
  }

  Future<ProductModel?> updateProduct(String id, Map<String, dynamic> productData) async {
    try {
      final response = await _apiService.put(
        ApiConstants.getProductById(id),
        productData,
      );
      return ProductModel.fromJson(response);
    } catch (e) {
      print('Update Product Error: $e');
      rethrow;
    }
  }

  Future<bool> deleteProduct(String id) async {
    try {
      await _apiService.delete(ApiConstants.getProductById(id));
      return true;
    } catch (e) {
      print('Delete Product Error: $e');
      return false;
    }
  }

  Future<String?> uploadImage(File file) async {
    try {
      final response = await _apiService.uploadFile(
        ApiConstants.upload,
        file,
        fieldName: 'image',
      );
      return response['url'] ?? response['imageUrl'];
    } catch (e) {
      print('Upload Image Error: $e');
      return null;
    }
  }

  // ============== Categories ==============
  Future<List<CategoryModel>> getAllCategories() async {
    try {
      final data = await _apiService.get(ApiConstants.getAllCategories());
      if (data is List) {
        return data.map((e) => CategoryModel.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      print('Get All Categories Error: $e');
      return [];
    }
  }

  Future<CategoryModel?> createCategory(Map<String, dynamic> categoryData) async {
    try {
      final response = await _apiService.post(
        ApiConstants.getAllCategories(),
        categoryData,
      );
      return CategoryModel.fromJson(response);
    } catch (e) {
      print('Create Category Error: $e');
      rethrow;
    }
  }

  Future<CategoryModel?> updateCategory(String id, Map<String, dynamic> categoryData) async {
    try {
      final response = await _apiService.put(
        ApiConstants.getCategoryById(id),
        categoryData,
      );
      return CategoryModel.fromJson(response);
    } catch (e) {
      print('Update Category Error: $e');
      rethrow;
    }
  }

  Future<bool> deleteCategory(String id) async {
    try {
      await _apiService.delete(ApiConstants.getCategoryById(id));
      return true;
    } catch (e) {
      print('Delete Category Error: $e');
      return false;
    }
  }

  // ============== Orders ==============
  Future<List<OrderModel>> getAllOrders({String? status}) async {
    try {
      String url = '${ApiConstants.baseUrl}/admin/orders';
      if (status != null && status.isNotEmpty) {
        url += '?status=$status';
      }
      final response = await _apiService.get(url);
      final List<dynamic> ordersJson = response is List ? response : (response['orders'] ?? []);
      return ordersJson.map((json) => OrderModel.fromJson(json)).toList();
    } catch (e) {
      print('Get All Orders Error: $e');
      // Fallback to user orders endpoint
      try {
        final response = await _apiService.get(ApiConstants.orders);
        final List<dynamic> ordersJson = response as List<dynamic>;
        return ordersJson.map((json) => OrderModel.fromJson(json)).toList();
      } catch (e2) {
        print('Fallback Get Orders Error: $e2');
        return [];
      }
    }
  }

  Future<OrderModel?> updateOrderStatus(String id, String status) async {
    try {
      final response = await _apiService.put(
        '${ApiConstants.baseUrl}/admin/orders/$id/status',
        {'status': status},
      );
      return OrderModel.fromJson(response);
    } catch (e) {
      print('Update Order Status Error: $e');
      rethrow;
    }
  }

  Future<OrderModel?> getOrderById(String id) async {
    try {
      final response = await _apiService.get(ApiConstants.orderById(id));
      return OrderModel.fromJson(response);
    } catch (e) {
      print('Get Order By Id Error: $e');
      return null;
    }
  }

  // ============== Vouchers ==============
  Future<List<VoucherModel>> getAllVouchers() async {
    try {
      final response = await _apiService.get('${ApiConstants.baseUrl}/admin/vouchers');
      final List<dynamic> vouchersJson = response is List ? response : (response['vouchers'] ?? []);
      return vouchersJson.map((json) => VoucherModel.fromJson(json)).toList();
    } catch (e) {
      print('Get All Vouchers Error: $e');
      // Fallback to regular vouchers endpoint
      try {
        final response = await _apiService.get(ApiConstants.vouchers);
        final List<dynamic> vouchersJson = response is List ? response : [];
        return vouchersJson.map((json) => VoucherModel.fromJson(json)).toList();
      } catch (e2) {
        print('Fallback Get Vouchers Error: $e2');
        return [];
      }
    }
  }

  Future<VoucherModel?> createVoucher(Map<String, dynamic> voucherData) async {
    try {
      final response = await _apiService.post(
        '${ApiConstants.baseUrl}/admin/vouchers',
        voucherData,
      );
      return VoucherModel.fromJson(response);
    } catch (e) {
      print('Create Voucher Error: $e');
      rethrow;
    }
  }

  Future<VoucherModel?> updateVoucher(String id, Map<String, dynamic> voucherData) async {
    try {
      final response = await _apiService.put(
        '${ApiConstants.baseUrl}/admin/vouchers/$id',
        voucherData,
      );
      return VoucherModel.fromJson(response);
    } catch (e) {
      print('Update Voucher Error: $e');
      rethrow;
    }
  }

  Future<bool> deleteVoucher(String id) async {
    try {
      await _apiService.delete('${ApiConstants.baseUrl}/admin/vouchers/$id');
      return true;
    } catch (e) {
      print('Delete Voucher Error: $e');
      return false;
    }
  }

  Future<List<BannerModel>> getAllBanners() async {
    try {
      final response = await _apiService.get('${ApiConstants.baseUrl}/admin/banners');
      final List<dynamic> bannersJson = response is List ? response : (response['banners'] ?? []);
      return bannersJson.map((json) => BannerModel.fromJson(json)).toList();
    } catch (e) {
      print('Get All Banners Error: $e');
      return [];
    }
  }

  Future<BannerModel?> createBanner(Map<String, dynamic> bannerData) async {
    try {
      final response = await _apiService.post(
        '${ApiConstants.baseUrl}/admin/banners',
        bannerData,
      );
      return BannerModel.fromJson(response);
    } catch (e) {
      print('Create Banner Error: $e');
      rethrow;
    }
  }

  Future<BannerModel?> updateBanner(String id, Map<String, dynamic> bannerData) async {
    try {
      final response = await _apiService.put(
        '${ApiConstants.baseUrl}/admin/banners/$id',
        bannerData,
      );
      return BannerModel.fromJson(response);
    } catch (e) {
      print('Update Banner Error: $e');
      rethrow;
    }
  }

  Future<bool> deleteBanner(String id) async {
    try {
      await _apiService.delete('${ApiConstants.baseUrl}/admin/banners/$id');
      return true;
    } catch (e) {
      print('Delete Banner Error: $e');
      return false;
    }
  }

  // ============== Billing ==============
  Future<Map<String, dynamic>?> generateBill(String orderId) async {
    try {
      final response = await _apiService.post(
        '${ApiConstants.baseUrl}/admin/orders/$orderId/bill',
        {},
      );
      return response as Map<String, dynamic>;
    } catch (e) {
      print('Generate Bill Error: $e');
      return null;
    }
  }

  // ============== Customers ==============
  Future<Map<String, dynamic>> getAllCustomers({
    int page = 1,
    int limit = 50,
    String? search,
    bool? emiEnabled,
    bool? partialEnabled,
  }) async {
    try {
      String url = '${ApiConstants.baseUrl}/admin/customers?page=$page&limit=$limit';
      if (search != null && search.isNotEmpty) {
        url += '&search=$search';
      }
      if (emiEnabled != null) {
        url += '&emiEnabled=$emiEnabled';
      }
      if (partialEnabled != null) {
        url += '&partialEnabled=$partialEnabled';
      }
      final response = await _apiService.get(url);
      return response as Map<String, dynamic>;
    } catch (e) {
      print('Get All Customers Error: $e');
      return {'customers': [], 'total': 0, 'page': 1, 'pages': 1};
    }
  }

  Future<Map<String, dynamic>?> getCustomerById(String id) async {
    try {
      final response = await _apiService.get('${ApiConstants.baseUrl}/admin/customers/$id');
      return response as Map<String, dynamic>;
    } catch (e) {
      print('Get Customer By Id Error: $e');
      return null;
    }
  }

  Future<Map<String, dynamic>?> updateCustomerPaymentSettings(
    String customerId,
    Map<String, dynamic> settings,
  ) async {
    try {
      final response = await _apiService.put(
        '${ApiConstants.baseUrl}/admin/customers/$customerId/payment-settings',
        settings,
      );
      return response as Map<String, dynamic>;
    } catch (e) {
      print('Update Customer Payment Settings Error: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>?> bulkUpdatePaymentSettings(
    List<String> customerIds,
    Map<String, dynamic> settings,
  ) async {
    try {
      final response = await _apiService.put(
        '${ApiConstants.baseUrl}/admin/customers/bulk-payment-settings',
        {
          'customerIds': customerIds,
          'settings': settings,
        },
      );
      return response as Map<String, dynamic>;
    } catch (e) {
      print('Bulk Update Payment Settings Error: $e');
      rethrow;
    }
  }
}
