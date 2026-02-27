import 'package:get/get.dart';
import '../models/wishlist_item_model.dart';
import '../repositories/wishlist_repository.dart';
import '../../home/models/product_model.dart';

class WishlistController extends GetxController {
  final WishlistRepository _repository = WishlistRepository();
  
  final RxList<WishlistItemModel> wishlistItems = <WishlistItemModel>[].obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadWishlist();
  }

  Future<void> loadWishlist() async {
    isLoading.value = true;
    try {
      wishlistItems.value = await _repository.getWishlistItems();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> toggleWishlist(ProductModel product) async {
    final index = wishlistItems.indexWhere((item) => item.productId == product.id);
    
    if (index >= 0) {
      // Remove
      await _repository.removeFromWishlist(wishlistItems[index].productId);
      Get.snackbar('Removed', 'Removed from wishlist');
    } else {
      // Add
      await _repository.addToWishlist(product);
      Get.snackbar('Success', 'Added to wishlist');
    }
    await loadWishlist();
  }

  bool isInWishlist(String productId) {
    return wishlistItems.any((item) => item.productId == productId);
  }
}
