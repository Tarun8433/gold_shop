import 'dart:developer';

import 'package:get/get.dart';
import '../../../core/network/api_constants.dart';
import '../../../core/network/api_service.dart';
import '../models/order_model.dart';

class OrderRepository {
  final ApiService _apiService = Get.find<ApiService>();

  Future<List<OrderModel>> getOrders() async {
    try {
      final response = await _apiService.get(ApiConstants.orders);
      final List<dynamic> ordersJson = response as List<dynamic>;
      return ordersJson
          .map((json) => OrderModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Get Orders Error: $e');
      return [];
    }
  }

  Future<OrderModel?> getOrderById(String id) async {
    try {
      final response = await _apiService.get(ApiConstants.orderById(id));
      return OrderModel.fromJson(response as Map<String, dynamic>);
    } catch (e) {
      print('Get Order By Id Error: $e');
      return null;
    }
  }

  Future<OrderModel?> createOrder({
    List<OrderItemModel>? items,
    Map<String, dynamic>? shippingAddress,
    String? paymentMethod,
    String? paymentType,
    double? partialAmount,
    String? emiPlanId,
    String? voucherCode,
  }) async {
    try {
      final Map<String, dynamic> body = {};

      if (items != null && items.isNotEmpty) {
        body['items'] = items
            .map((item) => {
                  'product': item.productId,
                  'quantity': item.quantity,
                  'price': item.price,
                  'size': item.size,
                })
            .toList();
      }

      if (shippingAddress != null && shippingAddress.isNotEmpty) {
        body['shippingAddress'] = shippingAddress;
      }

      if (paymentMethod != null && paymentMethod.isNotEmpty) {
        body['paymentMethod'] = paymentMethod;
      }

      if (paymentType != null && paymentType.isNotEmpty) {
        body['paymentType'] = paymentType;
      }

      if (partialAmount != null) {
        body['partialAmount'] = partialAmount;
      }

      if (emiPlanId != null && emiPlanId.isNotEmpty) {
        body['emiPlanId'] = emiPlanId;
      }

      if (voucherCode != null && voucherCode.isNotEmpty) {
        body['voucherCode'] = voucherCode;
      }

      final response = await _apiService.post(ApiConstants.orders, body);
      log('Create Order Response: $response');
      final responseMap = response as Map<String, dynamic>;
      // Handle new response format with success/message/order structure
      if (responseMap.containsKey('order')) {
        return OrderModel.fromJson(responseMap['order'] as Map<String, dynamic>);
      }
      return OrderModel.fromJson(responseMap);
    } catch (e) {
      print('Create Order Error: $e');
      rethrow;
    }
  }

  Future<OrderModel?> cancelOrder(String id) async {
    try {
      final response =
          await _apiService.put(ApiConstants.cancelOrder(id), {});
      return OrderModel.fromJson(response as Map<String, dynamic>);
    } catch (e) {
      print('Cancel Order Error: $e');
      return null;
    }
  }

  Future<Map<String, dynamic>?> trackOrder(String id) async {
    try {
      final response =
          await _apiService.get(ApiConstants.trackOrder(id));
      return response as Map<String, dynamic>;
    } catch (e) {
      print('Track Order Error: $e');
      return null;
    }
  }
}
