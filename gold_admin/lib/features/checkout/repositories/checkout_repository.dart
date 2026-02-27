import 'package:get/get.dart';
import '../../../core/network/api_constants.dart';
import '../../../core/network/api_service.dart';
import '../models/emi_plan_model.dart';

class CheckoutRepository {
  final ApiService _apiService = Get.find<ApiService>();

  /// Get EMI plans based on cart amount
  Future<List<EMIPlanModel>> getEMIPlans(double amount) async {
    try {
      final response = await _apiService.get(ApiConstants.getEMIPlans(amount));
      final List<dynamic> plansJson = response['plans'] ?? [];
      return plansJson.map((json) => EMIPlanModel.fromJson(json)).toList();
    } catch (e) {
      print('Get EMI Plans Error: $e');
      return [];
    }
  }

  /// Validate cart items are in stock before checkout
  Future<bool> validateCartForCheckout() async {
    try {
      final response = await _apiService.post(
        ApiConstants.validateCartCheckout,
        {},
      );
      return response['valid'] ?? false;
    } catch (e) {
      print('Validate Cart Error: $e');
      return false;
    }
  }

  Future<Map<String, dynamic>?> getCheckoutPriceBreakdown() async {
    try {
      final response = await _apiService.get(
        ApiConstants.cartCheckoutBreakdown,
      );
      return response as Map<String, dynamic>?;
    } catch (e) {
      print('Checkout Price Breakdown Error: $e');
      return null;
    }
  }

  /// Seed EMI plans in database (for development/setup)
  Future<bool> seedEMIPlans() async {
    try {
      await _apiService.post(ApiConstants.seedEMIPlans, {});
      return true;
    } catch (e) {
      print('Seed EMI Plans Error: $e');
      return false;
    }
  }
}
