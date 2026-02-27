import 'package:get/get.dart';
import '../repositories/checkout_repository.dart';
import '../../profile/repositories/profile_repository.dart';
import '../../cart/controllers/cart_controller.dart';
import '../../order/repositories/order_repository.dart';
import '../models/emi_plan_model.dart';
import '../../profile/models/address_model.dart';
import '../../order/models/order_model.dart';

class CheckoutController extends GetxController {
  final CheckoutRepository _checkoutRepository = CheckoutRepository();
  late final ProfileRepository _profileRepository;
  final OrderRepository _orderRepository = OrderRepository();
  late final CartController _cartController;

  // Observable state
  final RxList<AddressModel> addresses = <AddressModel>[].obs;
  final Rxn<AddressModel> selectedAddress = Rxn<AddressModel>();
  final RxList<EMIPlanModel> emiPlans = <EMIPlanModel>[].obs;
  final Rxn<EMIPlanModel> selectedEmiPlan = Rxn<EMIPlanModel>();
  final RxBool isLoading = false.obs;
  final RxBool isProcessing = false.obs;

  // Payment state
  final RxString selectedPaymentMode = 'online'.obs; // 'online', 'cash'
  final RxString selectedPaymentType = 'full'.obs; // 'full', 'partial', 'emi'
  final RxDouble partialAmount = 0.0.obs;

  // Pricing breakdown
  final RxDouble makingCharges = 0.0.obs;
  final RxDouble gst = 0.0.obs;
  final RxDouble shippingCharges = 0.0.obs;
  final RxDouble discount = 0.0.obs;
  final RxString appliedVoucherCode = ''.obs;
  final RxDouble subtotalValue = 0.0.obs;
  final RxDouble grandTotalValue = 0.0.obs;
  final RxBool isPriceBreakdownLoading = false.obs;

  // Cart total (computed from CartController)
  double get cartTotal {
    try {
      _cartController = Get.find<CartController>();
      return _cartController.totalAmount;
    } catch (e) {
      return 0.0;
    }
  }

  double get subtotal => subtotalValue.value;

  double get totalMakingCharges => makingCharges.value;

  double get totalGST => gst.value;

  double get totalShipping => shippingCharges.value;

  double get grandTotal => grandTotalValue.value;

  @override
  void onInit() {
    super.onInit();
    _initializeControllers();
    loadAddresses();
    loadPriceBreakdown();
  }

  void _initializeControllers() {
    // Initialize CartController
    try {
      _cartController = Get.find<CartController>();
    } catch (e) {
      print('CartController not found: $e');
    }

    // Initialize ProfileRepository
    try {
      _profileRepository = Get.find<ProfileRepository>();
    } catch (e) {
      print('ProfileRepository not found, creating new instance: $e');
      _profileRepository = ProfileRepository();
      Get.put(_profileRepository);
    }
  }

  Future<void> loadAddresses() async {
    isLoading.value = true;
    try {
      addresses.value = await _profileRepository.getAddresses();
      // Auto-select default address
      final defaultAddress = addresses.firstWhereOrNull(
        (addr) => addr.isDefault,
      );
      if (defaultAddress != null) {
        selectedAddress.value = defaultAddress;
      } else if (addresses.isNotEmpty) {
        selectedAddress.value = addresses.first;
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to load addresses: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadEMIPlans() async {
    if (grandTotalValue.value < 1000) {
      Get.snackbar(
        'Info',
        'EMI is available for amounts above ₹1000',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    try {
      final fetchedPlans =
          await _checkoutRepository.getEMIPlans(grandTotalValue.value);
      if (fetchedPlans.isNotEmpty) {
        emiPlans.value = fetchedPlans;
        selectedEmiPlan.value = emiPlans.first;
      } else {
        emiPlans.value = _buildDummyEmiPlans(grandTotalValue.value);
        if (emiPlans.isNotEmpty) {
          selectedEmiPlan.value = emiPlans.first;
        }
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to load EMI plans: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
      emiPlans.value = _buildDummyEmiPlans(grandTotalValue.value);
      if (emiPlans.isNotEmpty) {
        selectedEmiPlan.value = emiPlans.first;
      }
    }
  }

  List<EMIPlanModel> _buildDummyEmiPlans(double amount) {
    if (amount <= 0) {
      return [];
    }
    final List<int> monthsList = [3, 6, 9, 12, 15, 18, 24];
    final Map<int, double> interestByMonths = {
      3: 12.0,
      6: 13.0,
      9: 14.0,
      12: 15.0,
      15: 16.0,
      18: 17.0,
      24: 18.0,
    };

    return monthsList.map((m) {
      final rate = interestByMonths[m] ?? 15.0;
      final totalWithInterest = amount * (1 + rate / 100);
      final monthlyInstallment = totalWithInterest / m;
      final processingFee = amount * 0.01;

      return EMIPlanModel(
        id: 'dummy_$m',
        months: m,
        interestRate: rate,
        monthlyInstallment: monthlyInstallment,
        totalAmount: totalWithInterest,
        processingFee: processingFee,
      );
    }).toList();
  }

  void selectAddress(AddressModel address) {
    selectedAddress.value = address;
  }

  void selectPaymentMode(String mode) {
    selectedPaymentMode.value = mode;
    // EMI is now available for both online and cash modes
  }

  void selectPaymentType(String type) {
    selectedPaymentType.value = type;
    if (type == 'partial') {
      final cartTotalValue = cartTotal;
      final baseTotal =
          cartTotalValue > 0 ? cartTotalValue : grandTotalValue.value;
      if (baseTotal > 0) {
        final min = baseTotal * 0.1;
        final max = baseTotal * 0.9;
        final defaultPartial = baseTotal * 0.2;
        final clamped = defaultPartial.clamp(min, max);
        partialAmount.value = clamped.toDouble();
      }
    }
    if (type == 'emi' && emiPlans.isEmpty) {
      loadEMIPlans();
    }
  }

  void selectEmiPlan(EMIPlanModel plan) {
    selectedEmiPlan.value = plan;
  }

  void updatePartialAmount(double amount) {
    partialAmount.value = amount;
  }

  double getTotalToPay() {
    if (selectedPaymentType.value == 'full') {
      return grandTotalValue.value;
    } else if (selectedPaymentType.value == 'partial') {
      return partialAmount.value;
    } else if (selectedPaymentType.value == 'emi' &&
        selectedEmiPlan.value != null) {
      return selectedEmiPlan.value!.monthlyInstallment;
    }
    return grandTotalValue.value;
  }

  // Add new address
  Future<void> addAddress({
    required String name,
    required String phone,
    required String addressLine1,
    String? addressLine2,
    required String city,
    required String state,
    required String postalCode,
    required String country,
    String? label,
    bool isDefault = false,
  }) async {
    try {
      isLoading.value = true;

      AddressModel address = AddressModel(
        id: '',
        fullName: name,
        phone: phone,
        addressLine1: addressLine1,
        addressLine2: addressLine2,
        city: city,
        state: state,
        postalCode: postalCode,
        country: country,
        label: label,
        isDefault: isDefault,
      );
      final newAddress = await _profileRepository.addAddress(address);

      if (newAddress != null) {
        await loadAddresses();
        Get.snackbar(
          'Success',
          'Address added successfully',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to add address: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Apply voucher/coupon
  Future<void> applyVoucher(String code) async {
    if (code.isEmpty) {
      Get.snackbar(
        'Error',
        'Please enter a voucher code',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    try {
      // Call voucher API (you'll need to implement this in your repository)
      // For now, applying a mock 10% discount
      final discountAmount = subtotalValue.value * 0.10;
      discount.value = discountAmount;
      appliedVoucherCode.value = code;

      Get.snackbar(
        'Success',
        'Voucher applied! You saved ₹${discountAmount.toStringAsFixed(2)}',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Invalid voucher code',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> loadPriceBreakdown() async {
    try {
      isPriceBreakdownLoading.value = true;
      final response = await _checkoutRepository.getCheckoutPriceBreakdown();
      if (response == null) {
        return;
      }
      subtotalValue.value = (response['subtotal'] ?? 0).toDouble();
      makingCharges.value = (response['makingCharges'] ?? 0).toDouble();
      gst.value = (response['gst'] ?? 0).toDouble();
      shippingCharges.value = (response['shipping'] ?? 0).toDouble();
      final discountAmount = (response['discount'] ?? 0).toDouble();
      discount.value = discountAmount;
      appliedVoucherCode.value =
          discountAmount > 0 ? (response['voucherCode'] ?? '') : '';
      grandTotalValue.value = (response['total'] ?? 0).toDouble();
      if (grandTotalValue.value > 0 && partialAmount.value == 0) {
        partialAmount.value = grandTotalValue.value * 0.2;
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to load price breakdown: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isPriceBreakdownLoading.value = false;
    }
  }

  // Remove voucher
  void removeVoucher() {
    discount.value = 0.0;
    appliedVoucherCode.value = '';
    Get.snackbar(
      'Info',
      'Voucher removed',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  Future<bool> validateAndCheckout() async {
    // Validation
    if (selectedAddress.value == null) {
      Get.snackbar(
        'Error',
        'Please select a shipping address',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }

    if (selectedPaymentType.value == 'partial' &&
        partialAmount.value < cartTotal * 0.1) {
      Get.snackbar(
        'Error',
        'Partial payment must be at least 10% of total',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }

    if (selectedPaymentType.value == 'partial' &&
        partialAmount.value > cartTotal * 0.9) {
      Get.snackbar(
        'Error',
        'Partial payment cannot exceed 90% of total',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }

    if (selectedPaymentType.value == 'emi' && selectedEmiPlan.value == null) {
      Get.snackbar(
        'Error',
        'Please select an EMI plan',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }

    // Validate cart
    final isValid = await _checkoutRepository.validateCartForCheckout();
    if (!isValid) {
      Get.snackbar(
        'Error',
        'Some items in your cart are no longer available',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }

    return true;
  }

  Future<void> placeOrder() async {
    if (isProcessing.value) return;

    final isValid = await validateAndCheckout();
    if (!isValid) return;

    isProcessing.value = true;

    try {
      // Convert cart items to order items
      final orderItems = _cartController.cartItems.map((cartItem) {
        return OrderItemModel(
          productId: cartItem.productId,
          quantity: cartItem.quantity,
          price: cartItem.product?.price ?? 0,
          size: cartItem.size,
        );
      }).toList();

      // Create order
      final order = await _orderRepository.createOrder(
        items: orderItems,
        shippingAddress: selectedAddress.value!.toJson(),
        paymentMethod: selectedPaymentMode.value,
        paymentType: selectedPaymentType.value,
        partialAmount: selectedPaymentType.value == 'partial'
            ? partialAmount.value
            : null,
        emiPlanId: selectedPaymentType.value == 'emi'
            ? selectedEmiPlan.value?.id
            : null,
      );

      if (order != null) {
        // Clear cart
        await _cartController.clearCart();

        Get.snackbar(
          'Success',
          'Order placed successfully!',
          snackPosition: SnackPosition.BOTTOM,
          duration: const Duration(seconds: 3),
        );

        // Navigate back to previous screen
        Get.back();
      } else {
        Get.snackbar(
          'Error',
          'Failed to place order. Please try again.',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      Get.snackbar('Error', e.toString(), snackPosition: SnackPosition.BOTTOM);
    } finally {
      isProcessing.value = false;
    }
  }

  @override
  void onClose() {
    // Clean up resources
    super.onClose();
  }
}
