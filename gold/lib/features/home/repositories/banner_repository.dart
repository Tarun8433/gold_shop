import 'package:get/get.dart';
import '../../../core/network/api_constants.dart';
import '../../../core/network/api_service.dart';
import '../models/banner_model.dart';

class BannerRepository {
  final ApiService _apiService = Get.find<ApiService>();

  Future<List<BannerModel>> getBanners() async {
    final response = await _apiService.get(ApiConstants.banners);
    if (response is List) {
      return response
          .whereType<Map<String, dynamic>>()
          .map((json) => BannerModel.fromJson(json))
          .toList();
    }
    return [];
  }
}

