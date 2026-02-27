import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../theme/app_colors.dart';
import 'controllers/admin_controller.dart';

class AdminCustomersScreen extends StatefulWidget {
  const AdminCustomersScreen({super.key});

  @override
  State<AdminCustomersScreen> createState() => _AdminCustomersScreenState();
}

class _AdminCustomersScreenState extends State<AdminCustomersScreen> {
  late AdminController _controller;
  final TextEditingController _searchController = TextEditingController();
  String? _filterEmi;
  String? _filterPartial;

  @override
  void initState() {
    super.initState();
    _controller = Get.find<AdminController>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _loadCustomers();
    });
  }

  Future<void> _loadCustomers() async {
    await _controller.loadCustomers(
      search: _searchController.text.isEmpty ? null : _searchController.text,
      emiEnabled: _filterEmi == 'enabled' ? true : (_filterEmi == 'disabled' ? false : null),
      partialEnabled: _filterPartial == 'enabled' ? true : (_filterPartial == 'disabled' ? false : null),
    );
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
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Customer Management',
          style: TextStyle(
            color: AppColors.text(context),
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          Obx(() {
            if (_controller.selectedCustomerIds.isNotEmpty) {
              return TextButton.icon(
                onPressed: _showBulkActionDialog,
                icon: const Icon(Icons.edit, color: Colors.blue),
                label: Text(
                  '${_controller.selectedCustomerIds.length} selected',
                  style: const TextStyle(color: Colors.blue),
                ),
              );
            }
            return const SizedBox.shrink();
          }),
          IconButton(
            icon: Icon(Icons.refresh, color: AppColors.green(context)),
            onPressed: _loadCustomers,
          ),
        ],
      ),
      body: Column(
        children: [
          _buildSearchAndFilters(),
          _buildStatsRow(),
          Expanded(child: _buildCustomerList()),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilters() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Search bar
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search by name, email, or phone...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        _loadCustomers();
                      },
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              filled: true,
              fillColor: Theme.of(context).brightness == Brightness.light
                  ? Colors.grey.shade100
                  : Colors.grey.shade800,
            ),
            onSubmitted: (_) => _loadCustomers(),
          ),
          const SizedBox(height: 12),
          // Filters
          Row(
            children: [
              Expanded(
                child: _buildFilterDropdown(
                  'EMI Status',
                  _filterEmi,
                  (value) {
                    setState(() => _filterEmi = value);
                    _loadCustomers();
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildFilterDropdown(
                  'Partial Payment',
                  _filterPartial,
                  (value) {
                    setState(() => _filterPartial = value);
                    _loadCustomers();
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterDropdown(String label, String? value, Function(String?) onChanged) {
    return DropdownButtonFormField<String>(
      value: value,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      items: const [
        DropdownMenuItem(value: null, child: Text('All')),
        DropdownMenuItem(value: 'enabled', child: Text('Enabled')),
        DropdownMenuItem(value: 'disabled', child: Text('Disabled')),
      ],
      onChanged: onChanged,
    );
  }

  Widget _buildStatsRow() {
    return Obx(() => Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          _buildStatChip(
            'Total',
            _controller.customersTotal.value.toString(),
            Colors.blue,
          ),
          const SizedBox(width: 8),
          _buildStatChip(
            'EMI Enabled',
            _controller.emiEnabledCustomers.toString(),
            Colors.green,
          ),
          const SizedBox(width: 8),
          _buildStatChip(
            'Partial Enabled',
            _controller.partialPaymentEnabledCustomers.toString(),
            Colors.orange,
          ),
        ],
      ),
    ));
  }

  Widget _buildStatChip(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomerList() {
    return Obx(() {
      if (_controller.isLoadingCustomers.value) {
        return const Center(child: CircularProgressIndicator());
      }

      if (_controller.customers.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.people_outline, size: 64, color: Colors.grey.shade400),
              const SizedBox(height: 16),
              Text(
                'No customers found',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
              ),
            ],
          ),
        );
      }

      return RefreshIndicator(
        onRefresh: _loadCustomers,
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: _controller.customers.length,
          itemBuilder: (context, index) {
            final customer = _controller.customers[index];
            return _buildCustomerCard(customer);
          },
        ),
      );
    });
  }

  Widget _buildCustomerCard(Map<String, dynamic> customer) {
    final customerId = customer['_id'] as String;
    final name = customer['name'] as String? ?? 'Unknown';
    final email = customer['email'] as String? ?? '';
    final phone = customer['phone'] as String? ?? '';
    final orderCount = customer['orderCount'] as int? ?? 0;
    final totalSpent = (customer['totalSpent'] as num?)?.toDouble() ?? 0;
    final paymentSettings = customer['paymentSettings'] as Map<String, dynamic>? ?? {};
    final emiEnabled = paymentSettings['emiEnabled'] == true;
    final partialEnabled = paymentSettings['partialPaymentEnabled'] == true;
    final trustScore = (paymentSettings['trustScore'] as num?)?.toInt() ?? 0;

    return Obx(() {
      final isSelected = _controller.selectedCustomerIds.contains(customerId);

      return Card(
        margin: const EdgeInsets.only(bottom: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: isSelected
              ? const BorderSide(color: Colors.blue, width: 2)
              : BorderSide.none,
        ),
        child: InkWell(
          onTap: () => _showCustomerSettingsDialog(customer),
          onLongPress: () => _controller.toggleCustomerSelection(customerId),
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    // Selection checkbox
                    GestureDetector(
                      onTap: () => _controller.toggleCustomerSelection(customerId),
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected ? Colors.blue : Colors.grey.shade400,
                            width: 2,
                          ),
                          color: isSelected ? Colors.blue : Colors.transparent,
                        ),
                        child: isSelected
                            ? const Icon(Icons.check, size: 16, color: Colors.white)
                            : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Avatar
                    CircleAvatar(
                      backgroundColor: AppColors.gold(context).withValues(alpha: 0.2),
                      child: Text(
                        name.isNotEmpty ? name[0].toUpperCase() : '?',
                        style: TextStyle(
                          color: AppColors.gold(context),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Name and contact
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: AppColors.text(context),
                            ),
                          ),
                          if (email.isNotEmpty)
                            Text(
                              email,
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 13,
                              ),
                            ),
                          if (phone.isNotEmpty)
                            Text(
                              phone,
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 13,
                              ),
                            ),
                        ],
                      ),
                    ),
                    // Trust Score
                    if (trustScore > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: _getTrustScoreColor(trustScore).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.star,
                              size: 14,
                              color: _getTrustScoreColor(trustScore),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '$trustScore',
                              style: TextStyle(
                                color: _getTrustScoreColor(trustScore),
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                // Stats row
                Row(
                  children: [
                    _buildCustomerStat(Icons.shopping_bag, '$orderCount orders'),
                    const SizedBox(width: 16),
                    _buildCustomerStat(Icons.currency_rupee, totalSpent.toStringAsFixed(0)),
                  ],
                ),
                const SizedBox(height: 12),
                // Payment options row
                Row(
                  children: [
                    _buildPaymentChip('EMI', emiEnabled, Colors.blue),
                    const SizedBox(width: 8),
                    _buildPaymentChip('Partial', partialEnabled, Colors.orange),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: () => _showCustomerSettingsDialog(customer),
                      icon: const Icon(Icons.settings, size: 18),
                      label: const Text('Settings'),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.green(context),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _buildCustomerStat(IconData icon, String value) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: Colors.grey.shade600),
        const SizedBox(width: 4),
        Text(
          value,
          style: TextStyle(
            color: Colors.grey.shade600,
            fontSize: 13,
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentChip(String label, bool enabled, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: enabled ? color.withValues(alpha: 0.1) : Colors.grey.shade200,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: enabled ? color : Colors.grey.shade400,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            enabled ? Icons.check_circle : Icons.cancel,
            size: 14,
            color: enabled ? color : Colors.grey.shade600,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: enabled ? color : Colors.grey.shade600,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Color _getTrustScoreColor(int score) {
    if (score >= 80) return Colors.green;
    if (score >= 50) return Colors.orange;
    return Colors.red;
  }

  void _showCustomerSettingsDialog(Map<String, dynamic> customer) {
    final customerId = customer['_id'] as String;
    final name = customer['name'] as String? ?? 'Unknown';
    final paymentSettings = Map<String, dynamic>.from(
      customer['paymentSettings'] as Map<String, dynamic>? ?? {},
    );

    final emiEnabled = RxBool(paymentSettings['emiEnabled'] == true);
    final partialEnabled = RxBool(paymentSettings['partialPaymentEnabled'] == true);
    final canConvertPartialToEmi = RxBool(paymentSettings['canConvertPartialToEmi'] == true);
    final allowedTenures = RxList<int>(
      List<int>.from(paymentSettings['allowedEmiTenures'] ?? []),
    );
    final minPartialPercent = RxDouble(
      (paymentSettings['minPartialPaymentPercent'] as num?)?.toDouble() ?? 10,
    );
    final maxPartialPercent = RxDouble(
      (paymentSettings['maxPartialPaymentPercent'] as num?)?.toDouble() ?? 90,
    );
    final trustScore = RxInt(
      (paymentSettings['trustScore'] as num?)?.toInt() ?? 0,
    );
    final creditLimit = RxDouble(
      (paymentSettings['creditLimit'] as num?)?.toDouble() ?? 0,
    );
    final notesController = TextEditingController(
      text: paymentSettings['notes'] as String? ?? '',
    );

    final availableTenures = [3, 6, 9, 12, 15, 18, 24];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Payment Settings - $name'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // EMI Settings
              const Text(
                'EMI Options',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 8),
              Obx(() => SwitchListTile(
                title: const Text('Enable EMI'),
                subtitle: const Text('Allow customer to pay in installments'),
                value: emiEnabled.value,
                onChanged: (value) => emiEnabled.value = value,
                activeColor: Colors.blue,
              )),
              Obx(() {
                if (!emiEnabled.value) return const SizedBox.shrink();
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: Text('Allowed Tenures (months):'),
                    ),
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Wrap(
                        spacing: 8,
                        children: availableTenures.map((tenure) {
                          return Obx(() => FilterChip(
                            label: Text('$tenure'),
                            selected: allowedTenures.contains(tenure),
                            onSelected: (selected) {
                              if (selected) {
                                allowedTenures.add(tenure);
                              } else {
                                allowedTenures.remove(tenure);
                              }
                            },
                            selectedColor: Colors.blue.withValues(alpha: 0.2),
                          ));
                        }).toList(),
                      ),
                    ),
                  ],
                );
              }),
              const Divider(height: 24),

              // Partial Payment Settings
              const Text(
                'Partial Payment Options',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 8),
              Obx(() => SwitchListTile(
                title: const Text('Enable Partial Payment'),
                subtitle: const Text('Allow customer to pay in parts'),
                value: partialEnabled.value,
                onChanged: (value) => partialEnabled.value = value,
                activeColor: Colors.orange,
              )),
              Obx(() {
                if (!partialEnabled.value) return const SizedBox.shrink();
                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Min: ${minPartialPercent.value.toInt()}%'),
                                Slider(
                                  value: minPartialPercent.value,
                                  min: 1,
                                  max: 50,
                                  divisions: 49,
                                  onChanged: (value) => minPartialPercent.value = value,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Max: ${maxPartialPercent.value.toInt()}%'),
                                Slider(
                                  value: maxPartialPercent.value,
                                  min: 50,
                                  max: 99,
                                  divisions: 49,
                                  onChanged: (value) => maxPartialPercent.value = value,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    SwitchListTile(
                      title: const Text('Convert to EMI'),
                      subtitle: const Text('Allow converting partial to EMI'),
                      value: canConvertPartialToEmi.value,
                      onChanged: (value) => canConvertPartialToEmi.value = value,
                      activeColor: Colors.purple,
                    ),
                  ],
                );
              }),
              const Divider(height: 24),

              // Trust & Credit Settings
              const Text(
                'Trust & Credit',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Obx(() => Row(
                      children: [
                        const Text('Trust Score: '),
                        Text(
                          '${trustScore.value}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: _getTrustScoreColor(trustScore.value),
                          ),
                        ),
                      ],
                    )),
                    Obx(() => Slider(
                      value: trustScore.value.toDouble(),
                      min: 0,
                      max: 100,
                      divisions: 100,
                      onChanged: (value) => trustScore.value = value.toInt(),
                    )),
                    const SizedBox(height: 8),
                    TextField(
                      decoration: const InputDecoration(
                        labelText: 'Credit Limit',
                        prefixText: '₹ ',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                      controller: TextEditingController(
                        text: creditLimit.value > 0 ? creditLimit.value.toStringAsFixed(0) : '',
                      ),
                      onChanged: (value) {
                        creditLimit.value = double.tryParse(value) ?? 0;
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Notes
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  controller: notesController,
                  decoration: const InputDecoration(
                    labelText: 'Admin Notes',
                    border: OutlineInputBorder(),
                    hintText: 'Internal notes about this customer...',
                  ),
                  maxLines: 3,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final settings = {
                'emiEnabled': emiEnabled.value,
                'partialPaymentEnabled': partialEnabled.value,
                'allowedEmiTenures': allowedTenures.toList(),
                'minPartialPaymentPercent': minPartialPercent.value.toInt(),
                'maxPartialPaymentPercent': maxPartialPercent.value.toInt(),
                'canConvertPartialToEmi': canConvertPartialToEmi.value,
                'trustScore': trustScore.value,
                'creditLimit': creditLimit.value,
                'notes': notesController.text,
              };
              Navigator.pop(context);
              await _controller.updateCustomerPaymentSettings(customerId, settings);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.green(context),
            ),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showBulkActionDialog() {
    final emiEnabled = RxnBool(null);
    final partialEnabled = RxnBool(null);
    final allowedTenures = RxList<int>([]);
    final availableTenures = [3, 6, 9, 12, 15, 18, 24];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Bulk Update (${_controller.selectedCustomerIds.length} customers)'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Select settings to apply to all selected customers:'),
              const SizedBox(height: 16),

              // EMI
              const Text('EMI Option:', style: TextStyle(fontWeight: FontWeight.bold)),
              Obx(() => Row(
                children: [
                  ChoiceChip(
                    label: const Text('No change'),
                    selected: emiEnabled.value == null,
                    onSelected: (_) => emiEnabled.value = null,
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('Enable'),
                    selected: emiEnabled.value == true,
                    onSelected: (_) => emiEnabled.value = true,
                    selectedColor: Colors.green.withValues(alpha: 0.3),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('Disable'),
                    selected: emiEnabled.value == false,
                    onSelected: (_) => emiEnabled.value = false,
                    selectedColor: Colors.red.withValues(alpha: 0.3),
                  ),
                ],
              )),

              Obx(() {
                if (emiEnabled.value != true) return const SizedBox.shrink();
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),
                    const Text('Allowed Tenures:'),
                    Wrap(
                      spacing: 8,
                      children: availableTenures.map((tenure) {
                        return Obx(() => FilterChip(
                          label: Text('$tenure'),
                          selected: allowedTenures.contains(tenure),
                          onSelected: (selected) {
                            if (selected) {
                              allowedTenures.add(tenure);
                            } else {
                              allowedTenures.remove(tenure);
                            }
                          },
                        ));
                      }).toList(),
                    ),
                  ],
                );
              }),

              const SizedBox(height: 16),

              // Partial Payment
              const Text('Partial Payment:', style: TextStyle(fontWeight: FontWeight.bold)),
              Obx(() => Row(
                children: [
                  ChoiceChip(
                    label: const Text('No change'),
                    selected: partialEnabled.value == null,
                    onSelected: (_) => partialEnabled.value = null,
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('Enable'),
                    selected: partialEnabled.value == true,
                    onSelected: (_) => partialEnabled.value = true,
                    selectedColor: Colors.green.withValues(alpha: 0.3),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('Disable'),
                    selected: partialEnabled.value == false,
                    onSelected: (_) => partialEnabled.value = false,
                    selectedColor: Colors.red.withValues(alpha: 0.3),
                  ),
                ],
              )),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              _controller.clearCustomerSelection();
              Navigator.pop(context);
            },
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final settings = <String, dynamic>{};
              if (emiEnabled.value != null) {
                settings['emiEnabled'] = emiEnabled.value;
                if (emiEnabled.value == true && allowedTenures.isNotEmpty) {
                  settings['allowedEmiTenures'] = allowedTenures.toList();
                }
              }
              if (partialEnabled.value != null) {
                settings['partialPaymentEnabled'] = partialEnabled.value;
              }

              if (settings.isEmpty) {
                Get.snackbar('Error', 'Please select at least one setting to change');
                return;
              }

              Navigator.pop(context);
              await _controller.bulkUpdatePaymentSettings(settings);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.green(context),
            ),
            child: const Text('Apply'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}
