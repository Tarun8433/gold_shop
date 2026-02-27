import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get/get.dart';
import '../../../core/database/database_helper.dart';
import '../../../core/network/api_constants.dart';
import '../../../core/network/api_service.dart';
import '../models/category_model.dart';

class CategoriesRepository {
  final ApiService _apiService = Get.find<ApiService>();
  final DatabaseHelper _databaseHelper = DatabaseHelper.instance;

  Future<List<CategoryModel>> getCategories() async {
    try {
      // Try local DB first
      final localData = await _databaseHelper.getAllCategories();
      if (localData.isNotEmpty) {
        _fetchAndCacheCategories(); // Background update
        return localData.map((e) => CategoryModel.fromJson(e)).toList();
      }

      // Fetch from API
      return await _fetchAndCacheCategories();
    } catch (e) {
      print('Get Categories Error: $e');
      // Fallback to local
      final localData = await _databaseHelper.getAllCategories();
      return localData.map((e) => CategoryModel.fromJson(e)).toList();
    }
  }

  Future<List<CategoryModel>> _fetchAndCacheCategories() async {
    try {
      final connectivityResult = await Connectivity().checkConnectivity();
      if (connectivityResult == ConnectivityResult.none) {
        return [];
      }

      final data = await _apiService.get(ApiConstants.getAllCategories());

      // ApiService returns the decoded data directly (List<dynamic>)
      if (data is List) {
        final categories = data.map((e) => CategoryModel.fromJson(e)).toList();

        // Cache to local DB
        await _databaseHelper.insertCategories(categories.map((e) => e.toMap()).toList());

        return categories;
      }
      return [];
    } catch (e) {
      print('Fetch Categories Error: $e');
      return [];
    }
  }
}
