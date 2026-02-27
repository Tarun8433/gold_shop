import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../theme/app_colors.dart';
import 'models/voucher_model.dart';
import 'controllers/admin_controller.dart';

class AdminVouchersScreen extends StatefulWidget {
  const AdminVouchersScreen({super.key});

  @override
  State<AdminVouchersScreen> createState() => _AdminVouchersScreenState();
}

class _AdminVouchersScreenState extends State<AdminVouchersScreen> {
  late AdminController _controller;

  @override
  void initState() {
    super.initState();
    _controller = Get.find<AdminController>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_controller.vouchers.isEmpty) {
        _controller.loadVouchers();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background(context),
      appBar: AppBar(
        backgroundColor: AppColors.background(context),
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppColors.text(context)),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'Manage Vouchers',
          style: TextStyle(
            color: AppColors.text(context),
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, color: AppColors.green(context)),
            onPressed: () => _controller.loadVouchers(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showVoucherForm(context),
        backgroundColor: AppColors.green(context),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Add Voucher', style: TextStyle(color: Colors.white)),
      ),
      body: Obx(() {
        if (_controller.isLoadingVouchers.value) {
          return Center(
            child: CircularProgressIndicator(color: AppColors.green(context)),
          );
        }

        if (_controller.vouchers.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.confirmation_number_outlined,
                  size: 64,
                  color: Colors.grey.shade400,
                ),
                const SizedBox(height: 16),
                Text(
                  'No vouchers yet',
                  style: TextStyle(color: Colors.grey.shade500, fontSize: 16),
                ),
                const SizedBox(height: 8),
                Text(
                  'Create vouchers to offer discounts',
                  style: TextStyle(color: Colors.grey.shade400, fontSize: 14),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          color: AppColors.green(context),
          onRefresh: () => _controller.loadVouchers(),
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
            itemCount: _controller.vouchers.length,
            itemBuilder: (context, index) {
              return _buildVoucherCard(_controller.vouchers[index]);
            },
          ),
        );
      }),
    );
  }

  Widget _buildVoucherCard(VoucherModel voucher) {
    final statusColor = _getStatusColor(voucher);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.light
            ? Colors.white
            : Colors.grey.shade900,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.gold(context).withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          voucher.code,
                          style: TextStyle(
                            color: AppColors.gold(context),
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          voucher.statusText,
                          style: TextStyle(
                            color: statusColor,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton(
                  icon: Icon(Icons.more_vert, color: Colors.grey.shade500),
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      onTap: () => Future.delayed(
                        const Duration(milliseconds: 100),
                        () => _showVoucherForm(context, voucher: voucher),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.edit_outlined, size: 18),
                          SizedBox(width: 8),
                          Text('Edit'),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      onTap: () => _showDeleteDialog(voucher),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.delete_outlined,
                            size: 18,
                            color: Colors.red,
                          ),
                          SizedBox(width: 8),
                          Text('Delete', style: TextStyle(color: Colors.red)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Discount Value
            Text(
              voucher.formattedValue,
              style: TextStyle(
                color: AppColors.green(context),
                fontWeight: FontWeight.bold,
                fontSize: 28,
              ),
            ),
            Text(
              voucher.type == 'percentage'
                  ? 'Percentage Off'
                  : 'Fixed Discount',
              style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
            ),
            const SizedBox(height: 12),

            // Info Row
            Row(
              children: [
                if (voucher.minPurchase != null) ...[
                  _buildInfoChip(
                    Icons.shopping_cart_outlined,
                    'Min: ₹${voucher.minPurchase!.toStringAsFixed(0)}',
                  ),
                  const SizedBox(width: 8),
                ],
                if (voucher.maxDiscount != null) ...[
                  _buildInfoChip(
                    Icons.savings_outlined,
                    'Max: ₹${voucher.maxDiscount!.toStringAsFixed(0)}',
                  ),
                  const SizedBox(width: 8),
                ],
                if (voucher.usageLimit != null) ...[
                  _buildInfoChip(
                    Icons.confirmation_number_outlined,
                    '${voucher.usedCount}/${voucher.usageLimit}',
                  ),
                ],
              ],
            ),
            const SizedBox(height: 12),

            // Date Range
            Row(
              children: [
                Icon(
                  Icons.calendar_today_outlined,
                  size: 14,
                  color: Colors.grey.shade500,
                ),
                const SizedBox(width: 6),
                Text(
                  '${_formatDate(voucher.startDate)} - ${_formatDate(voucher.endDate)}',
                  style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.light
            ? Colors.grey.shade100
            : Colors.grey.shade800,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.grey.shade600),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(VoucherModel voucher) {
    if (!voucher.isActive) return Colors.grey;
    if (voucher.isExpired) return Colors.red;
    if (voucher.isNotStarted) return Colors.orange;
    return Colors.green;
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  void _showDeleteDialog(VoucherModel voucher) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Voucher'),
        content: Text(
          'Are you sure you want to delete voucher "${voucher.code}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await _controller.deleteVoucher(voucher.id);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showVoucherForm(BuildContext context, {VoucherModel? voucher}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) =>
          _VoucherFormSheet(voucher: voucher, controller: _controller),
    );
  }
}

class _VoucherFormSheet extends StatefulWidget {
  final VoucherModel? voucher;
  final AdminController controller;

  const _VoucherFormSheet({this.voucher, required this.controller});

  @override
  State<_VoucherFormSheet> createState() => _VoucherFormSheetState();
}

class _VoucherFormSheetState extends State<_VoucherFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();
  final _valueController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _minPurchaseController = TextEditingController();
  final _maxDiscountController = TextEditingController();
  final _usageLimitController = TextEditingController();

  String _type = 'percentage';
  bool _isActive = true;
  DateTime _startDate = DateTime.now();
  DateTime _endDate = DateTime.now().add(const Duration(days: 30));
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.voucher != null) {
      _codeController.text = widget.voucher!.code;
      _valueController.text = widget.voucher!.value.toString();
      _descriptionController.text = widget.voucher!.description ?? '';
      _minPurchaseController.text =
          widget.voucher!.minPurchase?.toString() ?? '';
      _maxDiscountController.text =
          widget.voucher!.maxDiscount?.toString() ?? '';
      _usageLimitController.text = widget.voucher!.usageLimit?.toString() ?? '';
      _type = widget.voucher!.type;
      _isActive = widget.voucher!.isActive;
      _startDate = widget.voucher!.startDate;
      _endDate = widget.voucher!.endDate;
    }
  }

  @override
  void dispose() {
    _codeController.dispose();
    _valueController.dispose();
    _descriptionController.dispose();
    _minPurchaseController.dispose();
    _maxDiscountController.dispose();
    _usageLimitController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(bool isStart) async {
    final initialDate = isStart ? _startDate : _endDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;
          if (_endDate.isBefore(_startDate)) {
            _endDate = _startDate.add(const Duration(days: 30));
          }
        } else {
          _endDate = picked;
        }
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final voucherData = {
        'code': _codeController.text.trim().toUpperCase(),
        'discountType': _type,
        'discountValue': double.parse(_valueController.text.trim()),
        'description': _descriptionController.text.trim(),
        'minAmount': _minPurchaseController.text.isNotEmpty
            ? double.parse(_minPurchaseController.text.trim())
            : null,
        'maxDiscount': _maxDiscountController.text.isNotEmpty
            ? double.parse(_maxDiscountController.text.trim())
            : null,
        'usageLimit': _usageLimitController.text.isNotEmpty
            ? int.parse(_usageLimitController.text.trim())
            : null,
        'startDate': _startDate.toIso8601String(),
        'endDate': _endDate.toIso8601String(),
        'isActive': _isActive,
      };

      bool success;
      if (widget.voucher != null) {
        success = await widget.controller.updateVoucher(
          widget.voucher!.id,
          voucherData,
        );
      } else {
        success = await widget.controller.createVoucher(voucherData);
      }

      if (success && mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to save voucher: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.voucher != null;
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: BoxDecoration(
        color: AppColors.background(context),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Handle Bar
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // Header
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                Text(
                  isEdit ? 'Edit Voucher' : 'Add Voucher',
                  style: TextStyle(
                    color: AppColors.text(context),
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                TextButton(
                  onPressed: _isLoading ? null : _submit,
                  child: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(
                          isEdit ? 'Update' : 'Create',
                          style: TextStyle(
                            color: AppColors.green(context),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ],
            ),
          ),
          // Form
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                16,
                16,
                16,
                MediaQuery.of(context).viewInsets.bottom + 16,
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Code
                    _buildTextField(
                      controller: _codeController,
                      label: 'Voucher Code',
                      hint: 'e.g., SAVE20',
                      validator: (v) => v!.isEmpty ? 'Code is required' : null,
                    ),
                    const SizedBox(height: 16),

                    // Type
                    Text(
                      'Discount Type',
                      style: TextStyle(
                        color: AppColors.text(context),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: _buildTypeOption('percentage', 'Percentage'),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildTypeOption('fixed', 'Fixed Amount'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Value
                    _buildTextField(
                      controller: _valueController,
                      label: _type == 'percentage'
                          ? 'Discount (%)'
                          : 'Discount Amount (₹)',
                      hint: _type == 'percentage' ? 'e.g., 20' : 'e.g., 50',
                      keyboardType: TextInputType.number,
                      validator: (v) => v!.isEmpty ? 'Value is required' : null,
                    ),
                    const SizedBox(height: 16),

                    // Description
                    _buildTextField(
                      controller: _descriptionController,
                      label: 'Description (Optional)',
                      hint: 'Enter voucher description',
                      maxLines: 2,
                    ),
                    const SizedBox(height: 16),

                    // Min Purchase & Max Discount
                    Row(
                      children: [
                        Expanded(
                          child: _buildTextField(
                            controller: _minPurchaseController,
                            label: 'Min Purchase (₹)',
                            hint: 'Optional',
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildTextField(
                            controller: _maxDiscountController,
                            label: 'Max Discount (₹)',
                            hint: 'Optional',
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Usage Limit
                    _buildTextField(
                      controller: _usageLimitController,
                      label: 'Usage Limit',
                      hint: 'Leave empty for unlimited',
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 16),

                    // Date Range
                    Text(
                      'Validity Period',
                      style: TextStyle(
                        color: AppColors.text(context),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: _buildDatePicker(
                            'Start Date',
                            _startDate,
                            () => _selectDate(true),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildDatePicker(
                            'End Date',
                            _endDate,
                            () => _selectDate(false),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Active Toggle
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Theme.of(context).brightness == Brightness.light
                            ? Colors.grey.shade100
                            : Colors.grey.shade900,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Active',
                            style: TextStyle(color: AppColors.text(context)),
                          ),
                          Switch(
                            value: _isActive,
                            onChanged: (v) => setState(() => _isActive = v),
                            activeTrackColor: AppColors.green(
                              context,
                            ).withValues(alpha: 0.5),
                            activeColor: AppColors.green(context),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTypeOption(String value, String label) {
    final isSelected = _type == value;
    return GestureDetector(
      onTap: () => setState(() => _type = value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.green(context).withValues(alpha: 0.1)
              : Theme.of(context).brightness == Brightness.light
              ? Colors.grey.shade100
              : Colors.grey.shade900,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.green(context) : Colors.transparent,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: isSelected
                  ? AppColors.green(context)
                  : Colors.grey.shade600,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDatePicker(String label, DateTime date, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.light
              ? Colors.grey.shade100
              : Colors.grey.shade900,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(
                  Icons.calendar_today,
                  size: 16,
                  color: AppColors.green(context),
                ),
                const SizedBox(width: 8),
                Text(
                  '${date.day}/${date.month}/${date.year}',
                  style: TextStyle(
                    color: AppColors.text(context),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    int maxLines = 1,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: AppColors.text(context),
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          keyboardType: keyboardType,
          validator: validator,
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: Theme.of(context).brightness == Brightness.light
                ? Colors.grey.shade100
                : Colors.grey.shade900,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.green(context)),
            ),
          ),
        ),
      ],
    );
  }
}
