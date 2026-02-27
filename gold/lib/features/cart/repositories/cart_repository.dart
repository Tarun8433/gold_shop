import 'package:get/get.dart';
import '../../../core/network/api_constants.dart';
import '../../../core/network/api_service.dart';
import '../models/cart_item_model.dart';
import '../../home/models/product_model.dart';

class CartRepository {
  final ApiService _apiService = Get.find<ApiService>();

  Future<List<CartItemModel>> getCartItems() async {
    try {
      final response = await _apiService.get(ApiConstants.cart);
      final List<dynamic> itemsJson = response['items'] ?? [];
      return itemsJson.map((json) => CartItemModel.fromJson(json)).toList();
    } catch (e) {
      print('Get Cart Error: $e');
      return [];
    }
  }

  Future<void> addToCart(ProductModel product, int quantity, String? size) async {
    try {
      await _apiService.post(
        ApiConstants.cart,
        {
          'productId': product.id,
          'quantity': quantity,
          'size': size,
        }..removeWhere((key, value) => value == null),
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateQuantity(String itemId, int quantity) async {
    await _apiService.put(
      ApiConstants.cartItem(itemId),
      {
        'quantity': quantity,
      },
    );
  }

  Future<void> removeFromCart(String itemId) async {
    await _apiService.delete(ApiConstants.cartItem(itemId));
  }

  Future<void> clearCart() async {
    await _apiService.delete(ApiConstants.cart);
  }

  Future<bool> checkProductInCart(String productId) async {
    try {
      final response = await _apiService.get(ApiConstants.isProductInCart(productId));
      return response['isInCart'] ?? false;
    } catch (e) {
      print('Check Product In Cart Error: $e');
      return false;
    }
  }

  Future<void> syncCart(List<CartItemModel> items) async {
    final body = {
      'items': items
          .map((item) => {
                'productId': item.productId,
                'quantity': item.quantity,
              })
          .toList(),
    };

    await _apiService.post(ApiConstants.cartSync, body);
  }

  Future<Map<String, dynamic>> applyVoucher(String code) async {
    final response = await _apiService.post(
      ApiConstants.applyVoucher,
      {
        'code': code,
      },
    );
    return response as Map<String, dynamic>;
  }

  Future<List<Map<String, dynamic>>> getAvailableVouchers() async {
    final response = await _apiService.get(ApiConstants.vouchers);

    List<dynamic> vouchersJson = [];
    if (response is List) {
      vouchersJson = response;
    } else if (response is Map<String, dynamic>) {
      if (response['vouchers'] is List) {
        vouchersJson = response['vouchers'] as List<dynamic>;
      } else if (response['items'] is List) {
        vouchersJson = response['items'] as List<dynamic>;
      }
    }

    return vouchersJson
        .whereType<Map<String, dynamic>>()
        .toList();
  }

  Future<Map<String, dynamic>> validateVoucher(String code) async {
    final response =
        await _apiService.get(ApiConstants.voucherByCode(code));
    return response as Map<String, dynamic>;
  }
}
