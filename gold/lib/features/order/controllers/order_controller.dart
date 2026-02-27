import 'package:get/get.dart';
import '../models/order_model.dart';
import '../repositories/order_repository.dart';

class OrderController extends GetxController {
  final OrderRepository _repository = OrderRepository();

  final RxList<OrderModel> orders = <OrderModel>[].obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadOrders();
  }

  Future<void> loadOrders() async {
    isLoading.value = true;
    try {
      orders.value = await _repository.getOrders();
    } finally {
      isLoading.value = false;
    }
  }
}

