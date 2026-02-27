import 'package:get/get.dart';
import '../../../core/network/api_constants.dart';
import '../../../core/network/api_service.dart';
import '../models/wishlist_item_model.dart';
import '../../home/models/product_model.dart';

class WishlistRepository {
  final ApiService _apiService = Get.find<ApiService>();

  Future<List<WishlistItemModel>> getWishlistItems() async {
    try {
      final response = await _apiService.get(ApiConstants.wishlist);
      final List<dynamic> itemsJson = response['items'] ?? [];
      return itemsJson.map((json) => WishlistItemModel.fromJson(json)).toList();
    } catch (e) {
      print('Get Wishlist Error: $e');
      return [];
    }
  }

  Future<void> addToWishlist(ProductModel product) async {
    await _apiService.post(
      ApiConstants.wishlist,
      {
        'productId': product.id,
      },
    );
  }

  Future<void> removeFromWishlist(String productId) async {
    await _apiService.delete(ApiConstants.wishlistItem(productId));
  }
}
