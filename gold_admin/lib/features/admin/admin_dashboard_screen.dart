import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../theme/app_colors.dart';
import '../../routes/routes_name.dart';
import '../auth/controllers/auth_controller.dart';
import 'controllers/admin_controller.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  late AdminController _controller;

  @override
  void initState() {
    super.initState();
    _controller = Get.put(AdminController());
    _loadData();
  }

  Future<void> _loadData() async {
    await Future.wait([
      _controller.loadProducts(),
      _controller.loadCategories(),
      _controller.loadOrders(),
      _controller.loadVouchers(),
      _controller.loadBanners(),
      _controller.loadCustomers(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background(context),
      appBar: AppBar(
        backgroundColor: AppColors.background(context),
        elevation: 0,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.gold(context).withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.admin_panel_settings,
                color: AppColors.gold(context),
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'Admin Panel',
              style: TextStyle(
                color: AppColors.text(context),
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, color: AppColors.green(context)),
            onPressed: _loadData,
          ),
          IconButton(
            icon: Icon(Icons.logout, color: Colors.red),
            onPressed: () => Get.find<AuthController>().logout(),
          ),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.green(context),
        onRefresh: _loadData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Unified Dashboard Grid
              Text(
                'Dashboard',
                style: TextStyle(
                  color: AppColors.text(context),
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 16),
              Obx(() => _buildUnifiedGrid()),
              const SizedBox(height: 24),

              // Recent Orders
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Recent Orders',
                    style: TextStyle(
                      color: AppColors.text(context),
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  TextButton(
                    onPressed: () => Get.toNamed(RoutesName.adminOrders),
                    child: Text(
                      'View All',
                      style: TextStyle(color: AppColors.green(context)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Obx(() => _buildRecentOrders()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUnifiedGrid() {
    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 1.1,
      children: [
        _DashboardCard(
          title: 'Products',
          value: _controller.totalProducts.toString(),
          subtitle: 'Manage inventory',
          icon: Icons.inventory_2_outlined,
          color: Colors.blue,
          isLoading: _controller.isLoadingProducts.value,
          onTap: () => Get.toNamed(RoutesName.adminProducts),
        ),
        _DashboardCard(
          title: 'Categories',
          value: _controller.totalCategories.toString(),
          subtitle: 'Organize products',
          icon: Icons.category_outlined,
          color: Colors.purple,
          isLoading: _controller.isLoadingCategories.value,
          onTap: () => Get.toNamed(RoutesName.adminCategories),
        ),
        _DashboardCard(
          title: 'Orders',
          value: _controller.totalOrders.toString(),
          subtitle: '${_controller.pendingOrders} pending',
          icon: Icons.shopping_bag_outlined,
          color: Colors.orange,
          isLoading: _controller.isLoadingOrders.value,
          badge: _controller.pendingOrders > 0 ? _controller.pendingOrders.toString() : null,
          onTap: () => Get.toNamed(RoutesName.adminOrders),
        ),
        _DashboardCard(
          title: 'Vouchers',
          value: _controller.totalVouchers.toString(),
          subtitle: '${_controller.activeVouchers} active',
          icon: Icons.confirmation_number_outlined,
          color: Colors.green,
          isLoading: _controller.isLoadingVouchers.value,
          onTap: () => Get.toNamed(RoutesName.adminVouchers),
        ),
        _DashboardCard(
          title: 'Banners',
          value: _controller.totalBanners.toString(),
          subtitle: 'Home promotions',
          icon: Icons.image_outlined,
          color: Colors.pink,
          isLoading: _controller.isLoadingBanners.value,
          onTap: () => Get.toNamed(RoutesName.adminBanners),
        ),
        _DashboardCard(
          title: 'Customers',
          value: _controller.totalCustomers.toString(),
          subtitle: 'Payment settings',
          icon: Icons.people_outlined,
          color: Colors.teal,
          isLoading: _controller.isLoadingCustomers.value,
          onTap: () => Get.toNamed(RoutesName.adminCustomers),
        ),
        _DashboardCard(
          title: 'Revenue',
          value: '₹${_controller.totalRevenue.toStringAsFixed(0)}',
          subtitle: 'From delivered orders',
          icon: Icons.currency_rupee,
          color: AppColors.gold(context),
          isLoading: _controller.isLoadingOrders.value,
          onTap: () => Get.toNamed(RoutesName.adminOrders),
        ),
      ],
    );
  }

  Widget _buildRecentOrders() {
    if (_controller.isLoadingOrders.value) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_controller.orders.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.light
              ? Colors.grey.shade100
              : Colors.grey.shade900,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Center(
          child: Column(
            children: [
              Icon(Icons.inbox_outlined, size: 48, color: Colors.grey.shade400),
              const SizedBox(height: 8),
              Text(
                'No orders yet',
                style: TextStyle(color: Colors.grey.shade500),
              ),
            ],
          ),
        ),
      );
    }

    final recentOrders = _controller.orders.take(5).toList();
    return Column(
      children: recentOrders.map((order) => _buildOrderTile(order)).toList(),
    );
  }

  Widget _buildOrderTile(dynamic order) {
    Color statusColor;
    switch (order.status.toLowerCase()) {
      case 'pending':
        statusColor = Colors.orange;
        break;
      case 'processing':
        statusColor = Colors.blue;
        break;
      case 'shipped':
        statusColor = Colors.purple;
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

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.shopping_bag_outlined,
              color: statusColor,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Order #${order.orderId}',
                  style: TextStyle(
                    color: AppColors.text(context),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${order.items.length} items',
                  style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  order.status.toUpperCase(),
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '₹${order.totalAmount.toStringAsFixed(2)}',
                style: TextStyle(
                  color: AppColors.text(context),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DashboardCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color color;
  final bool isLoading;
  final String? badge;
  final VoidCallback onTap;

  const _DashboardCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
    this.isLoading = false,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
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
          border: Border.all(color: color.withValues(alpha: 0.2), width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Top row: Icon and Badge
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: color, size: 24),
                ),
                if (badge != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      badge!,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                if (badge == null)
                  Icon(
                    Icons.arrow_forward_ios,
                    size: 14,
                    color: Colors.grey.shade400,
                  ),
              ],
            ),
            // Bottom section: Value and Info
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Value
                isLoading
                    ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation(color),
                        ),
                      )
                    : Text(
                        value,
                        style: TextStyle(
                          color: AppColors.text(context),
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                const SizedBox(height: 4),
                // Title
                Text(
                  title,
                  style: TextStyle(
                    color: AppColors.text(context),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                // Subtitle
                Text(
                  subtitle,
                  style: TextStyle(
                    color: Colors.grey.shade500,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
