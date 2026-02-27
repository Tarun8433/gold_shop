import 'package:get/get.dart';
import '../models/category_model.dart';
import '../repositories/categories_repository.dart';

class CategoriesController extends GetxController {
  final CategoriesRepository _repository = CategoriesRepository();
  
  final RxList<CategoryModel> categories = <CategoryModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadCategories();
  }

  Future<void> loadCategories() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      
      final result = await _repository.getCategories();
      categories.value = result;
    } catch (e) {
      errorMessage.value = 'Failed to load categories';
      print('Load Categories Error: $e');
    } finally {
      isLoading.value = false;
    }
  }
}
