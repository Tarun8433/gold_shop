import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../theme/app_colors.dart';
import '../../core/network/api_constants.dart';
import '../../core/network/api_service.dart';

class VoucherScreen extends StatefulWidget {
  const VoucherScreen({super.key});

  @override
  State<VoucherScreen> createState() => _VoucherScreenState();
}

class _VoucherScreenState extends State<VoucherScreen> {
  final ApiService _apiService = Get.find<ApiService>();
  List<Map<String, dynamic>> vouchers = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadVouchers();
  }

  Future<void> _loadVouchers() async {
    setState(() {
      _isLoading = true;
    });
    try {
      final response = await _apiService.get(ApiConstants.myVouchers);

      List<dynamic> items = [];
      if (response is List) {
        items = response;
      } else if (response is Map<String, dynamic>) {
        if (response['vouchers'] is List) {
          items = response['vouchers'] as List<dynamic>;
        } else if (response['items'] is List) {
          items = response['items'] as List<dynamic>;
        }
      }

      vouchers = items
          .whereType<Map<String, dynamic>>()
          .toList();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background(context),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            backgroundColor: AppColors.background(context),
            floating: true,
            pinned: true,
            elevation: 0,
            leading: IconButton(
              icon: Icon(Icons.arrow_back, color: AppColors.text(context)),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(
              "My Vouchers",
              style: TextStyle(
                color: AppColors.text(context),
                fontWeight: FontWeight.bold,
              ),
            ),
            centerTitle: true,
          ),
          if (_isLoading)
            const SliverFillRemaining(
              child: Center(
                child: CircularProgressIndicator(),
              ),
            )
          else if (vouchers.isEmpty)
            SliverFillRemaining(
              child: Center(
                child: Text(
                  "No vouchers available",
                  style: TextStyle(
                    color: AppColors.text(context),
                  ),
                ),
              ),
            )
          else
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  return _buildVoucherItem(
                    context,
                    vouchers[index],
                  );
                },
                childCount: vouchers.length,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildVoucherItem(
    BuildContext context,
    Map<String, dynamic> voucher,
  ) {
    final discountType = voucher['discountType'] ?? 'percentage';
    final discountValue = (voucher['discountValue'] ?? 0).toDouble();
    final code = voucher['code'] ?? '';
    final description = voucher['description'] ?? 'Special Discount';
    final endDateString = voucher['endDate'] as String?;
    String validUntil = 'No expiry';
    if (endDateString != null && endDateString.isNotEmpty) {
      try {
        final endDate = DateTime.parse(endDateString);
        validUntil =
            'Valid until ${endDate.day}/${endDate.month}/${endDate.year}';
      } catch (_) {
        validUntil = 'Valid until $endDateString';
      }
    }
    String discountLabel;
    if (discountType == 'fixed') {
      discountLabel = '₹${discountValue.toStringAsFixed(0)} OFF';
    } else {
      discountLabel = '${discountValue.toStringAsFixed(0)}% OFF';
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      height: 120,
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.light
            ? Colors.white
            : Colors.grey.shade900,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 100,
            decoration: BoxDecoration(
              color: AppColors.green(context).withValues(alpha: 0.1),
              borderRadius: const BorderRadius.horizontal(left: Radius.circular(16)),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.local_offer,
                  color: AppColors.green(context),
                  size: 32,
                ),
                const SizedBox(height: 8),
                Text(
                  discountLabel,
                  style: TextStyle(
                    color: AppColors.green(context),
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    description,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: AppColors.text(context),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    validUntil,
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      code,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
