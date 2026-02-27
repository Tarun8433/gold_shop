import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../theme/app_colors.dart';
import 'controllers/checkout_controller.dart';
import '../cart/controllers/cart_controller.dart';
import '../cart/models/cart_item_model.dart';


class CheckoutScreen extends StatefulWidget {
  final bool isCartCheckout;
  final Map<String, dynamic>? product;

  const CheckoutScreen({
    super.key,
    this.isCartCheckout = true,
    this.product,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  late final CheckoutController _controller;
  late final CartController _cartController;
  final TextEditingController _voucherController = TextEditingController();

  // For single product checkout (backward compatibility)
  double get _productPrice {
    if (widget.product == null) return 0.0;
    String priceStr = widget.product!['price']?.toString().replaceAll(RegExp(r'[^\d.]'), '') ?? '0';
    return double.tryParse(priceStr) ?? 0.0;
  }

  @override
  void initState() {
    super.initState();
    _controller = Get.put(CheckoutController());
    try {
      _cartController = Get.find<CartController>();
    } catch (e) {
      print('CartController not found: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background(context),
      extendBodyBehindAppBar: true,
      appBar: _buildAppBar(),
      body: Obx(() => _buildBody()),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Text(
        "Checkout",
        style: TextStyle(
          color: AppColors.text(context),
          fontWeight: FontWeight.bold,
        ),
      ),
      centerTitle: true,
      backgroundColor: Colors.transparent,
      elevation: 0,
      leading: IconButton(
        icon: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.light
                ? Colors.white
                : Colors.grey.shade900,
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.arrow_back, color: AppColors.text(context), size: 20),
        ),
        onPressed: () => Navigator.pop(context),
      ),
    );
  }

  Widget _buildBody() {
    if (_controller.isLoading.value) {
      return const Center(child: CircularProgressIndicator());
    }

    return Stack(
      children: [
        _buildBackgroundDecor(),
        SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 10, 24, 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Cart Items Summary or Single Product
                if (widget.isCartCheckout)
                  _buildCartItemsSummary()
                else if (widget.product != null)
                  _buildProductSummary(widget.product!),

                const SizedBox(height: 24),

                // Shipping Address Section
                _buildShippingAddressSection(),

                const SizedBox(height: 24),

                // Price Breakdown Section
                _buildPriceBreakdownSection(),

                const SizedBox(height: 24),

                // Voucher/Coupon Section
                _buildVoucherSection(),

                const SizedBox(height: 32),

                // Payment Method
                _buildPaymentMethodSection(),

                const SizedBox(height: 32),

                // Payment Plan
                _buildPaymentPlanSection(),

                const SizedBox(height: 24),

                // Dynamic Content (Partial/EMI details)
                _buildDynamicPaymentContent(),

                const SizedBox(height: 44),
              ],
            ),
          ),
        ),

        // Bottom Bar
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: _buildBottomBar(),
        ),
      ],
    );
  }

  Widget _buildBackgroundDecor() {
    return Positioned(
      top: -100,
      right: -100,
      child: Container(
        width: 300,
        height: 300,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.gold(context).withValues(alpha: 0.1),
        ),
      ),
    );
  }

  // NEW: Cart items summary widget
  Widget _buildCartItemsSummary() {
    return Obx(() {
      final items = _cartController.cartItems;

      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.light
              ? Colors.white
              : Colors.grey.shade900,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Order Summary",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.text(context),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.green(context).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    "${items.length} items",
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.green(context),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...items.take(3).map((item) => _buildCartItemRow(item)),
            if (items.length > 3)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  "+${items.length - 3} more items",
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
              ),
          ],
        ),
      );
    });
  }

  Widget _buildCartItemRow(CartItemModel item) {
    final product = item.product;
    final imageUrl = product?.mainImage ?? 'https://picsum.photos/200';
    final title = product?.name ?? 'Product';
    final price = product?.price ?? 0;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              image: DecorationImage(
                image: NetworkImage(imageUrl),
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.text(context),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  "Qty: ${item.quantity}${item.size != null ? ' • Size: ${item.size}' : ''}",
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade500,
                  ),
                ),
              ],
            ),
          ),
          Text(
            "₹${(price * item.quantity).toStringAsFixed(2)}",
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppColors.green(context),
            ),
          ),
        ],
      ),
    );
  }

  // For backward compatibility: Single product summary
  Widget _buildProductSummary(Map<String, dynamic> product) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.light
            ? Colors.white
            : Colors.grey.shade900,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Hero(
            tag: product['_id'] ?? product['id'] ?? 'product',
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                image: DecorationImage(
                  image: NetworkImage(product['image'] ?? 'https://picsum.photos/200'),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product['title'] ?? 'Product',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.text(context),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Text(
                  "₹${_productPrice.toStringAsFixed(2)}",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.green(context),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // NEW: Shipping address section
  Widget _buildShippingAddressSection() {
    return Obx(() {
      final addresses = _controller.addresses;
      final selectedAddress = _controller.selectedAddress.value;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Shipping Address",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.text(context),
                  letterSpacing: 0.5,
                ),
              ),
              TextButton.icon(
                onPressed: _showAddAddressBottomSheet,
                icon: const Icon(Icons.add, size: 18),
                label: const Text("Add"),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.green(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (addresses.isEmpty)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Theme.of(context).brightness == Brightness.light
                    ? Colors.grey.shade100
                    : Colors.grey.shade900,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  Icon(Icons.location_off, size: 48, color: Colors.grey.shade400),
                  const SizedBox(height: 12),
                  Text(
                    "No addresses found",
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: () {
                      Get.snackbar(
                        'Info',
                        'Navigate to add address screen',
                        snackPosition: SnackPosition.BOTTOM,
                      );
                    },
                    child: const Text("Add Address"),
                  ),
                ],
              ),
            )
          else
            Container(
              constraints: const BoxConstraints(maxHeight: 200),
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: addresses.length,
                itemBuilder: (context, index) {
                  final address = addresses[index];
                  final isSelected = selectedAddress?.id == address.id;

                  return GestureDetector(
                    onTap: () => _controller.selectAddress(address),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.green(context).withValues(alpha: 0.1)
                            : (Theme.of(context).brightness == Brightness.light
                                ? Colors.white
                                : Colors.grey.shade900),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.green(context)
                              : Colors.grey.withValues(alpha: 0.2),
                          width: 2,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            isSelected
                                ? Icons.radio_button_checked
                                : Icons.radio_button_unchecked,
                            color: isSelected ? AppColors.green(context) : Colors.grey,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (address.label != null || address.isDefault)
                                  Row(
                                    children: [
                                      if (address.label != null)
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 8, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: AppColors.gold(context)
                                                .withValues(alpha: 0.2),
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            address.label!,
                                            style: TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                              color: AppColors.gold(context),
                                            ),
                                          ),
                                        ),
                                      if (address.isDefault)
                                        Padding(
                                          padding: const EdgeInsets.only(left: 6),
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 8, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: AppColors.green(context)
                                                  .withValues(alpha: 0.2),
                                              borderRadius: BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              "Default",
                                              style: TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.bold,
                                                color: AppColors.green(context),
                                              ),
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                const SizedBox(height: 6),
                                Text(
                                  address.fullName ?? "No name",
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.text(context),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  "${address.addressLine1}, ${address.city}, ${address.state} ${address.postalCode}",
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade600,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                if (address.phone != null)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Text(
                                      address.phone!,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey.shade500,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      );
    });
  }

  Widget _buildPaymentMethodSection() {
    return Obx(() => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Payment Method",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.text(context),
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildOptionCard(
                    title: "Pay Online",
                    icon: Icons.credit_card,
                    value: "online",
                    groupValue: _controller.selectedPaymentMode.value,
                    onChanged: (val) => _controller.selectPaymentMode(val!),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildOptionCard(
                    title: "Cash",
                    icon: Icons.money,
                    value: "cash",
                    groupValue: _controller.selectedPaymentMode.value,
                    onChanged: (val) => _controller.selectPaymentMode(val!),
                  ),
                ),
              ],
            ),
          ],
        ));
  }

  Widget _buildPaymentPlanSection() {
    return  Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Payment Plan",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.text(context),
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(
                color: Theme.of(context).brightness == Brightness.light
                    ? Colors.grey.shade50
                    : Colors.grey.shade900,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.grey.withValues(alpha: 0.1)),
              ),
              child: Column(
                children: [
                  _buildPaymentTypeOption(
                    title: "Full Payment",
                    subtitle: "Pay complete amount",
                    value: "full",
                    icon: Icons.check_circle_outline,
                  ),
                  
                  Column(children: [Divider(
                      height: 1,
                      indent: 20,
                      endIndent: 20,
                      color: const Color.fromRGBO(158, 158, 158, 1).withValues(alpha: 0.1)),
                  _buildPaymentTypeOption(
                    title: "Partial Payment",
                    subtitle: "Book with a token amount",
                    value: "partial",
                    icon: Icons.pie_chart_outline,
                  ),],),
                  Divider(
                      height: 1,
                      indent: 20,
                      endIndent: 20,
                      color: Colors.grey.withValues(alpha: 0.1)),
                  _buildPaymentTypeOption(
                    title: "EMI",
                    subtitle: "Easy installments",
                    value: "emi",
                    icon: Icons.calendar_today_outlined,
                  ),
                ],
              ),
            ),
          ],
        );
  }

  Widget _buildDynamicPaymentContent() {
    return Obx(() {
      return AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: Column(
          key: ValueKey(
              '${_controller.selectedPaymentType.value}-${_controller.selectedPaymentMode.value}'),
          children: [
            if (_controller.selectedPaymentType.value == 'partial')
              _buildPartialPaymentSection(),
            if (_controller.selectedPaymentType.value == 'emi')
              _buildEmiSection(),
          ],
        ),
      );
    });
  }

  Widget _buildPartialPaymentSection() {
    return Obx(() {
      final cartTotalValue = _controller.cartTotal;
      final total = cartTotalValue > 0 ? cartTotalValue : _controller.grandTotal;
      final partial = _controller.partialAmount.value;

      if (total <= 0) {
        return const SizedBox.shrink();
      }

      return Container(
        margin: const EdgeInsets.only(top: 8),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.gold(context).withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.gold(context).withValues(alpha: 0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Adjust Amount",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.text(context),
                    fontSize: 16,
                  ),
                ),
                Text(
                  "${((partial / total) * 100).toStringAsFixed(0)}%",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.gold(context),
                    fontSize: 16,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: AppColors.gold(context),
                inactiveTrackColor: AppColors.gold(context).withValues(alpha: 0.2),
                thumbColor: AppColors.gold(context),
                overlayColor: AppColors.gold(context).withValues(alpha: 0.1),
                trackHeight: 6,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
              ),
              child: Slider(
                value: partial,
                min: total * 0.1,
                max: total * 0.9,
                onChanged: (val) => _controller.updatePartialAmount(val),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Pay Now",
                        style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                    Text(
                      "₹${partial.toStringAsFixed(2)}",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: AppColors.text(context),
                      ),
                    ),
                  ],
                ),
                Container(
                    width: 1, height: 30, color: Colors.grey.withValues(alpha: 0.3)),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text("Remaining",
                        style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                    Text(
                      "₹${(total - partial).toStringAsFixed(2)}",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      );
    });
  }

  Widget _buildEmiSection() {
    return Obx(() {
      final plans = _controller.emiPlans;
      final selectedPlan = _controller.selectedEmiPlan.value;

      if (plans.isEmpty) {
        return Container(
          margin: const EdgeInsets.only(top: 8),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.light
                ? Colors.grey.shade100
                : Colors.grey.shade900,
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Center(
            child: CircularProgressIndicator(),
          ),
        );
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          SizedBox(
            height: 140,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              itemCount: plans.length,
              itemBuilder: (context, index) {
                final plan = plans[index];
                final isSelected = selectedPlan?.id == plan.id;

                return GestureDetector(
                  onTap: () => _controller.selectEmiPlan(plan),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 160,
                    margin: const EdgeInsets.only(right: 16),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: isSelected
                          ? LinearGradient(
                              colors: [
                                AppColors.green(context),
                                AppColors.green(context).withValues(alpha: 0.8)
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            )
                          : null,
                      color: isSelected
                          ? null
                          : (Theme.of(context).brightness == Brightness.light
                              ? Colors.white
                              : Colors.grey.shade900),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                  color: AppColors.green(context)
                                      .withValues(alpha: 0.3),
                                  blurRadius: 15,
                                  offset: const Offset(0, 8))
                            ]
                          : [
                              BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.05),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4))
                            ],
                      border: isSelected
                          ? null
                          : Border.all(color: Colors.grey.withValues(alpha: 0.2)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "${plan.months}mo",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                                color: isSelected ? Colors.white : AppColors.text(context),
                              ),
                            ),
                            if (isSelected)
                              const Icon(Icons.check_circle,
                                  color: Colors.white, size: 18),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "₹${plan.monthlyInstallment.toStringAsFixed(0)}/mo",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 20,
                                color: isSelected ? Colors.white : AppColors.text(context),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "@ ${plan.interestRate}% p.a.",
                              style: TextStyle(
                                fontSize: 12,
                                color: isSelected ? Colors.white70 : Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      );
    });
  }

  Widget _buildBottomBar() {
    return Obx(() {
      final totalToPay = _controller.getTotalToPay();
      final isProcessing = _controller.isProcessing.value;

      return Container(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 40),
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.light
              ? Colors.white
              : Colors.grey.shade900,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Total Payable",
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "₹${totalToPay.toStringAsFixed(2)}",
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppColors.text(context),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                flex: 1,
                child: ElevatedButton(
                  onPressed: isProcessing ? null : () => _controller.placeOrder(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.green(context),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    elevation: 8,
                    shadowColor: AppColors.green(context).withValues(alpha: 0.4),
                  ),
                  child: isProcessing
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "Pay Now",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(Icons.arrow_forward_rounded,
                                color: Colors.white, size: 20),
                          ],
                        ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildOptionCard({
    required String title,
    required IconData icon,
    required String value,
    required String groupValue,
    required ValueChanged<String?> onChanged,
  }) {
    final isSelected = value == groupValue;

    return GestureDetector(
      onTap: () => onChanged(value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.green(context).withValues(alpha: 0.1)
              : (Theme.of(context).brightness == Brightness.light
                  ? Colors.white
                  : Colors.grey.shade900),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? AppColors.green(context)
                : Colors.grey.withValues(alpha: 0.2),
            width: 2,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.green(context).withValues(alpha: 0.2),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  )
                ]
              : [],
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 32,
              color: isSelected ? AppColors.green(context) : Colors.grey,
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(
                fontSize: 14,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? AppColors.green(context) : AppColors.text(context),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentTypeOption({
    required String title,
    required String subtitle,
    required String value,
    required IconData icon,
  }) {
    return Obx(() {
      final isSelected = _controller.selectedPaymentType.value == value;

      return GestureDetector(
        onTap: () => _controller.selectPaymentType(value),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
          color: Colors.transparent,
          child: Row(
            children: [
              Icon(
                isSelected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                color: isSelected ? AppColors.green(context) : Colors.grey,
              ),
              const SizedBox(width: 16),
              Icon(icon,
                  color: isSelected ? AppColors.green(context) : Colors.grey, size: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                        color: AppColors.text(context),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  // Price Breakdown Section
  Widget _buildPriceBreakdownSection() {
    return Obx(() {
      if (_controller.isPriceBreakdownLoading.value) {
        return Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(
              AppColors.gold(context),
            ),
          ),
        );
      }

      final subtotal = _controller.subtotal;
      final makingCharges = _controller.totalMakingCharges;
      final gst = _controller.totalGST;
      final shipping = _controller.totalShipping;
      final discount = _controller.discount.value;
      final grandTotal = _controller.grandTotal;

      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.light
              ? Colors.white
              : Colors.grey.shade900,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Price Breakdown",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.text(context),
              ),
            ),
            const SizedBox(height: 16),
            _buildPriceRow("Subtotal", subtotal),
            const SizedBox(height: 12),
            _buildPriceRow("Making Charges", makingCharges),
            const SizedBox(height: 12),
            _buildPriceRow("GST (18%)", gst),
            const SizedBox(height: 12),
            _buildPriceRow(
              "Shipping",
              shipping,
              valueColor: shipping == 0 ? AppColors.green(context) : null,
              valueText: shipping == 0 ? "Free" : null,
            ),
            if (discount > 0) ...[
              const SizedBox(height: 12),
              _buildPriceRow(
                "Discount",
                -discount,
                valueColor: AppColors.green(context),
              ),
            ],
            const SizedBox(height: 16),
            Divider(color: Colors.grey.withValues(alpha: 0.2)),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Grand Total",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.text(context),
                  ),
                ),
                Text(
                  "₹${grandTotal.toStringAsFixed(2)}",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.green(context),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }

  Widget _buildPriceRow(
    String label,
    double value, {
    Color? valueColor,
    String? valueText,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey.shade600,
          ),
        ),
        Text(
          valueText ?? "₹${value.toStringAsFixed(2)}",
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: valueColor ?? AppColors.text(context),
          ),
        ),
      ],
    );
  }

  // Voucher/Coupon Section
  Widget _buildVoucherSection() {
    return Obx(() {
      final appliedCode = _controller.appliedVoucherCode.value;
      final hasAppliedVoucher = appliedCode.isNotEmpty;

      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.light
              ? Colors.white
              : Colors.grey.shade900,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Voucher / Coupon",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.text(context),
              ),
            ),
            const SizedBox(height: 16),
            if (hasAppliedVoucher) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.green(context).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.green(context).withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.check_circle,
                      color: AppColors.green(context),
                      size: 24,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            appliedCode.toUpperCase(),
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.text(context),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "You saved ₹${_controller.discount.value.toStringAsFixed(2)}",
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.green(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: _controller.removeVoucher,
                      icon: Icon(
                        Icons.close,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            ] else ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Theme.of(context).brightness == Brightness.light
                      ? Colors.grey.shade100
                      : Colors.grey.shade800,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.discount_outlined,
                      color: Colors.grey.shade600,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: _voucherController,
                        decoration: InputDecoration(
                          hintText: "Enter voucher code",
                          hintStyle: TextStyle(color: Colors.grey.shade500),
                          border: InputBorder.none,
                        ),
                        textCapitalization: TextCapitalization.characters,
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        if (_voucherController.text.isNotEmpty) {
                          _controller.applyVoucher(_voucherController.text);
                        }
                      },
                      child: Text(
                        "Apply",
                        style: TextStyle(
                          color: AppColors.green(context),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      );
    });
  }

  // Add Address Bottom Sheet
  void _showAddAddressBottomSheet() {
    final fullNameController = TextEditingController();
    final phoneController = TextEditingController();
    final addressLine1Controller = TextEditingController();
    final addressLine2Controller = TextEditingController();
    final cityController = TextEditingController();
    final stateController = TextEditingController();
    final postalCodeController = TextEditingController();
    final countryController = TextEditingController(text: "USA");
    final labelController = TextEditingController();
    final isDefaultNotifier = ValueNotifier<bool>(false);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.85,
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.light
              ? Colors.white
              : Colors.grey.shade900,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Add New Address",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.text(context),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.close, color: AppColors.text(context)),
                  ),
                ],
              ),
            ),
            Divider(color: Colors.grey.withValues(alpha: 0.2)),

            // Form
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    _buildTextField(fullNameController, "Full Name", Icons.person_outline),
                    const SizedBox(height: 16),
                    _buildTextField(phoneController, "Phone Number", Icons.phone_outlined,
                        keyboardType: TextInputType.phone),
                    const SizedBox(height: 16),
                    _buildTextField(
                        addressLine1Controller, "Address Line 1", Icons.location_on_outlined),
                    const SizedBox(height: 16),
                    _buildTextField(
                        addressLine2Controller, "Address Line 2 (Optional)", Icons.location_on_outlined),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _buildTextField(cityController, "City", Icons.location_city),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildTextField(stateController, "State", Icons.map_outlined),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _buildTextField(
                              postalCodeController, "Postal Code", Icons.local_post_office_outlined,
                              keyboardType: TextInputType.number),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildTextField(countryController, "Country", Icons.public),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(labelController, "Label (e.g., Home, Work)", Icons.label_outline),
                    const SizedBox(height: 20),
                    ValueListenableBuilder<bool>(
                      valueListenable: isDefaultNotifier,
                      builder: (context, isDefault, _) {
                        return Container(
                          decoration: BoxDecoration(
                            color: Theme.of(context).brightness == Brightness.light
                                ? Colors.grey.shade100
                                : Colors.grey.shade800,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: CheckboxListTile(
                            value: isDefault,
                            onChanged: (val) => isDefaultNotifier.value = val ?? false,
                            title: Text(
                              "Set as default address",
                              style: TextStyle(color: AppColors.text(context)),
                            ),
                            activeColor: AppColors.green(context),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: () async {
                          // Validate required fields
                          if (fullNameController.text.isEmpty ||
                              phoneController.text.isEmpty ||
                              addressLine1Controller.text.isEmpty ||
                              cityController.text.isEmpty ||
                              stateController.text.isEmpty ||
                              postalCodeController.text.isEmpty ||
                              countryController.text.isEmpty) {
                            Get.snackbar(
                              'Error',
                              'Please fill all required fields',
                              snackPosition: SnackPosition.BOTTOM,
                            );
                            return;
                          }

                          await _controller.addAddress(
                           name: fullNameController.text,
                            phone: phoneController.text,
                            addressLine1: addressLine1Controller.text,
                            addressLine2: addressLine2Controller.text.isEmpty
                                ? null
                                : addressLine2Controller.text,
                            city: cityController.text,
                            state: stateController.text,
                            postalCode: postalCodeController.text,
                            country: countryController.text,
                            label: labelController.text.isEmpty ? null : labelController.text,
                            isDefault: isDefaultNotifier.value,
                          );

                          Navigator.pop(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.green(context),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          elevation: 0,
                        ),
                        child: const Text(
                          "Save Address",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    IconData icon, {
    TextInputType? keyboardType,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppColors.green(context)),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.3)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.3)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: AppColors.green(context), width: 2),
        ),
        filled: true,
        fillColor: Theme.of(context).brightness == Brightness.light
            ? Colors.grey.shade50
            : Colors.grey.shade800,
      ),
    );
  }
}
