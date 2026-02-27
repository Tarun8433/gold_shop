import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../routes/routes_name.dart';
import '../models/cart_item_model.dart';
import '../repositories/cart_repository.dart';
import '../../home/models/product_model.dart';

class CartController extends GetxController {
  final CartRepository _repository = CartRepository();
  
  final RxList<CartItemModel> cartItems = <CartItemModel>[].obs;
  final RxBool isLoading = false.obs;
  
  double get totalAmount => cartItems.fold(
    0, 
    (sum, item) => sum + ((item.product?.price ?? 0) * item.quantity)
  );

  int get itemCount => cartItems.length;

  bool isInCart(ProductModel product, {String? size}) {
    return cartItems.any((item) =>
        item.productId == product.id &&
        (size == null || item.size == size));
  }

  Future<bool> checkProductInCart(String productId) async {
    return await _repository.checkProductInCart(productId);
  }

  @override
  void onInit() {
    super.onInit();
    loadCart();
  }

  Future<void> loadCart() async {
    isLoading.value = true;
    try {
      cartItems.value = await _repository.getCartItems();
    } catch (e) {
      print("Load cart error: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> addToCart(ProductModel product, {int quantity = 1, String? size}) async {
    try {
      final index = cartItems.indexWhere((item) => 
        item.productId == product.id && item.size == size
      );

      if (index >= 0) {
        final item = cartItems[index];
        await updateQuantity(item.id, item.quantity + quantity);
      } else {
        await _repository.addToCart(product, quantity, size);
        await loadCart();
        Get.snackbar('Success', 'Added to cart');
      }
    } catch (e) {
      _handleError(e);
    }
  }

  Future<void> updateQuantity(String itemId, int quantity) async {
    try {
      if (quantity <= 0) {
        await removeFromCart(itemId);
        return;
      }
      await _repository.updateQuantity(itemId, quantity);
      await loadCart();
    } catch (e) {
      _handleError(e);
    }
  }

  Future<void> removeFromCart(String itemId) async {
    try {
      await _repository.removeFromCart(itemId);
      await loadCart();
    } catch (e) {
      _handleError(e);
    }
  }

  Future<void> clearCart() async {
    try {
      await _repository.clearCart();
      cartItems.clear();
    } catch (e) {
      _handleError(e);
    }
  }

  void _handleError(dynamic e) {
    print("Cart error: $e");
    final message = e.toString().replaceAll('Exception: ', '');
    
    if (message.contains('Not authorized, no token') ||
        message.contains('Not authorized, token failed') ||
        message.contains('Unauthorized')) {
      
      Get.snackbar(
        'Login required',
        'Please login to continue',
        mainButton: TextButton(
          onPressed: () => Get.toNamed(RoutesName.auth),
          child: const Text('LOGIN', style: TextStyle(color: Colors.white)),
        ),
        onTap: (_) => Get.toNamed(RoutesName.auth),
        duration: const Duration(seconds: 4),
      );
    } else {
      Get.snackbar('Error', message);
    }
  }
}
