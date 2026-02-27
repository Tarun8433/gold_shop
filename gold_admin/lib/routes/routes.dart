import 'package:get/get.dart';
import 'package:gold_admin/features/auth/views/auth_view.dart';
import '../features/splash/splash_screen.dart';
import '../features/admin/admin_dashboard_screen.dart';
import '../features/admin/admin_products_screen.dart';
import '../features/admin/admin_categories_screen.dart';
import '../features/admin/admin_orders_screen.dart';
import '../features/admin/admin_vouchers_screen.dart';
import '../features/admin/admin_banners_screen.dart';
import '../features/admin/admin_customers_screen.dart';
import 'routes_name.dart';

class Routes {
  static final List<GetPage> routes = [
    GetPage(name: RoutesName.splash, page: () => const SplashScreen()),
    GetPage(name: RoutesName.auth, page: () => const AuthView()),
    GetPage(name: RoutesName.adminDashboard, page: () => const AdminDashboardScreen()),
    GetPage(name: RoutesName.adminProducts, page: () => const AdminProductsScreen()),
    GetPage(name: RoutesName.adminCategories, page: () => const AdminCategoriesScreen()),
    GetPage(name: RoutesName.adminOrders, page: () => const AdminOrdersScreen()),
    GetPage(name: RoutesName.adminVouchers, page: () => const AdminVouchersScreen()),
    GetPage(name: RoutesName.adminBanners, page: () => const AdminBannersScreen()),
    GetPage(name: RoutesName.adminCustomers, page: () => const AdminCustomersScreen()),
  ];
}
