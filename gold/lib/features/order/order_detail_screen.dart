import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import 'models/order_model.dart';

class OrderDetailScreen extends StatelessWidget {
  final OrderModel order;

  const OrderDetailScreen({
    super.key,
    required this.order,
  });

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
          'Order ${order.orderId}',
          style: TextStyle(
            color: AppColors.text(context),
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSummaryCard(context),
            const SizedBox(height: 16),
            _buildItemsSection(context),
            if (order.shippingAddress != null) ...[
              const SizedBox(height: 16),
              _buildShippingSection(context),
            ],
            const SizedBox(height: 16),
            _buildPaymentSection(context),
            if (order.tracking != null) ...[
              const SizedBox(height: 16),
              _buildTrackingSection(context),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: AppColors.text(context),
      ),
    );
  }

  Widget _buildCardContainer(BuildContext context, Widget child) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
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
      child: child,
    );
  }

  Widget _buildSummaryCard(BuildContext context) {
    Color statusColor;
    switch (order.status) {
      case 'pending':
      case 'processing':
        statusColor = Colors.orange;
        break;
      case 'shipped':
        statusColor = Colors.blue;
        break;
      case 'delivered':
        statusColor = Colors.green;
        break;
      case 'cancelled':
        statusColor = Colors.red;
        break;
      default:
        statusColor = Colors.grey;
    }

    final created = order.createdAt.toLocal().toString().split('.').first;

    return _buildCardContainer(
      context,
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Order ID',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      order.orderId,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.text(context),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  order.status,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Placed on',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    created,
                    style: TextStyle(
                      color: AppColors.text(context),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Total Amount',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '₹${order.totalAmount.toStringAsFixed(2)}',
                    style: TextStyle(
                      color: AppColors.text(context),
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildItemsSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(context, 'Items'),
        const SizedBox(height: 8),
        _buildCardContainer(
          context,
          Column(
            children: order.items.map((item) {
              return Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          image: DecorationImage(
                            image: item.image != null
                                ? NetworkImage(item.image!)
                                : const NetworkImage('https://picsum.photos/200'),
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
                              'Qty: ${item.quantity}',
                              style: TextStyle(
                                color: AppColors.text(context),
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            if (item.size != null && item.size!.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text(
                                  'Size: ${item.size}',
                                  style: TextStyle(
                                    color: Colors.grey.shade600,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            if (item.makingCharges != null &&
                                item.makingCharges! > 0)
                              Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text(
                                  'Making Charges: ₹${item.makingCharges!.toStringAsFixed(2)}',
                                  style: TextStyle(
                                    color: Colors.grey.shade600,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      Text(
                        '₹${item.price.toStringAsFixed(2)}',
                        style: TextStyle(
                          color: AppColors.text(context),
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  if (item != order.items.last) ...[
                    const SizedBox(height: 12),
                    Divider(
                      height: 1,
                      color: Colors.grey.shade300,
                    ),
                    const SizedBox(height: 12),
                  ],
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildShippingSection(BuildContext context) {
    final address = order.shippingAddress ?? {};
    final fullName = address['fullName']?.toString();
    final phone = address['phone']?.toString();
    final line1 = address['addressLine1']?.toString();
    final line2 = address['addressLine2']?.toString();
    final city = address['city']?.toString();
    final state = address['state']?.toString();
    final postalCode = address['postalCode']?.toString();
    final country = address['country']?.toString();

    final List<String> addressLines = [];
    if (line1 != null && line1.isNotEmpty) {
      addressLines.add(line1);
    }
    if (line2 != null && line2.isNotEmpty) {
      addressLines.add(line2);
    }

    final List<String> cityStatePostal = [];
    if (city != null && city.isNotEmpty) {
      cityStatePostal.add(city);
    }
    if (state != null && state.isNotEmpty) {
      cityStatePostal.add(state);
    }
    if (postalCode != null && postalCode.isNotEmpty) {
      cityStatePostal.add(postalCode);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(context, 'Shipping Address'),
        const SizedBox(height: 8),
        _buildCardContainer(
          context,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (fullName != null && fullName.isNotEmpty)
                Text(
                  fullName,
                  style: TextStyle(
                    color: AppColors.text(context),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              if (phone != null && phone.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  phone,
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 13,
                  ),
                ),
              ],
              if (addressLines.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  addressLines.join(', '),
                  style: TextStyle(
                    color: AppColors.text(context),
                    fontSize: 13,
                  ),
                ),
              ],
              if (cityStatePostal.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  cityStatePostal.join(', '),
                  style: TextStyle(
                    color: AppColors.text(context),
                    fontSize: 13,
                  ),
                ),
              ],
              if (country != null && country.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  country,
                  style: TextStyle(
                    color: AppColors.text(context),
                    fontSize: 13,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentSection(BuildContext context) {
    final payment = order.payment;
    final method = order.paymentMethod ?? payment.method;
    final isEmi = payment.type == 'emi' && payment.emiPlan != null;
    final isPartial = payment.type == 'partial';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(context, 'Payment'),
        const SizedBox(height: 8),
        _buildCardContainer(
          context,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildPaymentRow(context, 'Method', method.toUpperCase()),
              const SizedBox(height: 8),
              _buildPaymentRow(
                context,
                'Payment Type',
                _getPaymentTypeLabel(payment.type),
                valueColor: isEmi
                    ? Colors.blue
                    : isPartial
                        ? Colors.orange
                        : null,
              ),
              const SizedBox(height: 8),
              _buildPaymentRow(
                context,
                'Payment Status',
                payment.status.toUpperCase(),
                valueColor: _getPaymentStatusColor(payment.status),
              ),
              const SizedBox(height: 8),
              _buildPaymentRow(
                context,
                'Total Order Amount',
                '₹${order.totalAmount.toStringAsFixed(2)}',
              ),
              const SizedBox(height: 8),
              _buildPaymentRow(
                context,
                'Amount Paid',
                '₹${payment.amountPaid.toStringAsFixed(2)}',
                valueColor: Colors.green,
              ),
              if (payment.amountToPay > 0) ...[
                const SizedBox(height: 8),
                _buildPaymentRow(
                  context,
                  'Amount Due',
                  '₹${payment.amountToPay.toStringAsFixed(2)}',
                  valueColor: Colors.red,
                ),
              ],
            ],
          ),
        ),
        // EMI Details Section
        if (isEmi) ...[
          const SizedBox(height: 16),
          _buildEmiDetailsSection(context),
        ],
        // Partial Payment Details Section
        if (isPartial) ...[
          const SizedBox(height: 16),
          _buildPartialPaymentSection(context),
        ],
      ],
    );
  }

  Widget _buildPaymentRow(
    BuildContext context,
    String label,
    String value, {
    Color? valueColor,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.grey.shade600,
            fontSize: 13,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: valueColor ?? AppColors.text(context),
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  String _getPaymentTypeLabel(String type) {
    switch (type) {
      case 'emi':
        return 'EMI';
      case 'partial':
        return 'PARTIAL PAYMENT';
      case 'full':
        return 'FULL PAYMENT';
      default:
        return type.toUpperCase();
    }
  }

  Color _getPaymentStatusColor(String status) {
    switch (status) {
      case 'completed':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'failed':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Widget _buildEmiDetailsSection(BuildContext context) {
    final emiPlan = order.payment.emiPlan!;
    final totalMonths = emiPlan.months ?? 0;
    final installmentsPaid = emiPlan.installmentsPaid;
    final installmentsRemaining = totalMonths - installmentsPaid;
    final monthlyAmount = emiPlan.monthlyInstallment ?? 0;
    final totalEmiAmount = emiPlan.totalAmount ?? order.totalAmount;
    final totalPaid = monthlyAmount * installmentsPaid;
    final totalRemaining = totalEmiAmount - totalPaid;

    // Calculate next payment date (assuming monthly payments from order date)
    final nextPaymentDate = order.createdAt.add(
      Duration(days: 30 * (installmentsPaid + 1)),
    );
    final isOverdue = DateTime.now().isAfter(nextPaymentDate) && installmentsRemaining > 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(context, 'EMI Details'),
        const SizedBox(height: 8),
        _buildCardContainer(
          context,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // EMI Progress Indicator
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'EMI Progress',
                          style: TextStyle(
                            color: AppColors.text(context),
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          '$installmentsPaid / $totalMonths',
                          style: const TextStyle(
                            color: Colors.blue,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: totalMonths > 0 ? installmentsPaid / totalMonths : 0,
                        backgroundColor: Colors.grey.shade300,
                        valueColor: const AlwaysStoppedAnimation<Color>(Colors.blue),
                        minHeight: 8,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // EMI Details Grid
              Row(
                children: [
                  Expanded(
                    child: _buildEmiInfoCard(
                      context,
                      'Tenure',
                      '$totalMonths Months',
                      Icons.calendar_month,
                      Colors.purple,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildEmiInfoCard(
                      context,
                      'Monthly EMI',
                      '₹${monthlyAmount.toStringAsFixed(2)}',
                      Icons.payments,
                      Colors.blue,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildEmiInfoCard(
                      context,
                      'EMIs Paid',
                      '$installmentsPaid',
                      Icons.check_circle,
                      Colors.green,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildEmiInfoCard(
                      context,
                      'EMIs Remaining',
                      '$installmentsRemaining',
                      Icons.pending,
                      Colors.orange,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Financial Summary
              Divider(color: Colors.grey.shade300),
              const SizedBox(height: 12),
              _buildPaymentRow(
                context,
                'Interest Rate',
                '${emiPlan.interestRate?.toStringAsFixed(1) ?? '0'}%',
              ),
              const SizedBox(height: 8),
              _buildPaymentRow(
                context,
                'Total EMI Amount',
                '₹${totalEmiAmount.toStringAsFixed(2)}',
              ),
              const SizedBox(height: 8),
              _buildPaymentRow(
                context,
                'Total Paid',
                '₹${totalPaid.toStringAsFixed(2)}',
                valueColor: Colors.green,
              ),
              const SizedBox(height: 8),
              _buildPaymentRow(
                context,
                'Total Remaining',
                '₹${totalRemaining.toStringAsFixed(2)}',
                valueColor: totalRemaining > 0 ? Colors.red : Colors.green,
              ),
              if (installmentsRemaining > 0) ...[
                const SizedBox(height: 16),
                // Next Payment Info
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isOverdue
                        ? Colors.red.withValues(alpha: 0.1)
                        : Colors.green.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isOverdue ? Colors.red : Colors.green,
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isOverdue ? Icons.warning : Icons.schedule,
                        color: isOverdue ? Colors.red : Colors.green,
                        size: 24,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isOverdue ? 'Payment Overdue!' : 'Next Payment Due',
                              style: TextStyle(
                                color: isOverdue ? Colors.red : Colors.green,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${nextPaymentDate.day}/${nextPaymentDate.month}/${nextPaymentDate.year}',
                              style: TextStyle(
                                color: AppColors.text(context),
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '₹${monthlyAmount.toStringAsFixed(2)}',
                        style: TextStyle(
                          color: isOverdue ? Colors.red : Colors.green,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEmiInfoCard(
    BuildContext context,
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 11,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              color: AppColors.text(context),
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPartialPaymentSection(BuildContext context) {
    final payment = order.payment;
    final partialAmount = payment.partialAmount ?? 0;
    final remainingAmount = payment.remainingAmount ?? (order.totalAmount - payment.amountPaid);
    final percentagePaid = order.totalAmount > 0
        ? (payment.amountPaid / order.totalAmount * 100)
        : 0;

    // Calculate due date (30 days from order for remaining payment)
    final dueDate = order.createdAt.add(const Duration(days: 30));
    final isOverdue = DateTime.now().isAfter(dueDate) && remainingAmount > 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(context, 'Partial Payment Details'),
        const SizedBox(height: 8),
        _buildCardContainer(
          context,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Payment Progress
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Payment Progress',
                          style: TextStyle(
                            color: AppColors.text(context),
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          '${percentagePaid.toStringAsFixed(0)}%',
                          style: const TextStyle(
                            color: Colors.orange,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: percentagePaid / 100,
                        backgroundColor: Colors.grey.shade300,
                        valueColor: const AlwaysStoppedAnimation<Color>(Colors.orange),
                        minHeight: 8,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // Amount Details
              Row(
                children: [
                  Expanded(
                    child: _buildEmiInfoCard(
                      context,
                      'Initial Payment',
                      '₹${partialAmount.toStringAsFixed(2)}',
                      Icons.payment,
                      Colors.green,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildEmiInfoCard(
                      context,
                      'Amount Paid',
                      '₹${payment.amountPaid.toStringAsFixed(2)}',
                      Icons.check_circle,
                      Colors.green,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildEmiInfoCard(
                      context,
                      'Remaining',
                      '₹${remainingAmount.toStringAsFixed(2)}',
                      Icons.pending_actions,
                      remainingAmount > 0 ? Colors.red : Colors.green,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildEmiInfoCard(
                      context,
                      'Total Amount',
                      '₹${order.totalAmount.toStringAsFixed(2)}',
                      Icons.account_balance_wallet,
                      Colors.blue,
                    ),
                  ),
                ],
              ),
              if (remainingAmount > 0) ...[
                const SizedBox(height: 16),
                // Payment Due Info
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isOverdue
                        ? Colors.red.withValues(alpha: 0.1)
                        : Colors.blue.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isOverdue ? Colors.red : Colors.blue,
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isOverdue ? Icons.warning : Icons.info,
                        color: isOverdue ? Colors.red : Colors.blue,
                        size: 24,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isOverdue ? 'Payment Overdue!' : 'Remaining Payment Due',
                              style: TextStyle(
                                color: isOverdue ? Colors.red : Colors.blue,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Due by ${dueDate.day}/${dueDate.month}/${dueDate.year}',
                              style: TextStyle(
                                color: AppColors.text(context),
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '₹${remainingAmount.toStringAsFixed(2)}',
                        style: TextStyle(
                          color: isOverdue ? Colors.red : Colors.blue,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ] else ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.green.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.check_circle, color: Colors.green, size: 24),
                      const SizedBox(width: 8),
                      Text(
                        'Payment Completed!',
                        style: TextStyle(
                          color: Colors.green.shade700,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTrackingSection(BuildContext context) {
    final tracking = order.tracking;
    if (tracking == null) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(context, 'Tracking'),
        const SizedBox(height: 8),
        _buildCardContainer(
          context,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (tracking.carrier != null && tracking.carrier!.isNotEmpty)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Carrier',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      tracking.carrier!,
                      style: TextStyle(
                        color: AppColors.text(context),
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              if (tracking.trackingNumber != null &&
                  tracking.trackingNumber!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Tracking Number',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      tracking.trackingNumber!,
                      style: TextStyle(
                        color: AppColors.text(context),
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
              if (tracking.history.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  'History',
                  style: TextStyle(
                    color: AppColors.text(context),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Column(
                  children: tracking.history.map((entry) {
                    final dateText = entry.date != null
                        ? entry.date!.toLocal().toString().split('.').first
                        : '';
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            margin: const EdgeInsets.only(top: 5, right: 8),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.green(context),
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (entry.status != null &&
                                    entry.status!.isNotEmpty)
                                  Text(
                                    entry.status!,
                                    style: TextStyle(
                                      color: AppColors.text(context),
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                if (entry.location != null &&
                                    entry.location!.isNotEmpty) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    entry.location!,
                                    style: TextStyle(
                                      color: Colors.grey.shade600,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                                if (dateText.isNotEmpty) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    dateText,
                                    style: TextStyle(
                                      color: Colors.grey.shade500,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
