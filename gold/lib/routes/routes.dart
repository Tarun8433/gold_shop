import 'package:get/get.dart';
import 'package:gold/features/auth/views/auth_view.dart';
import '../features/splash/splash_screen.dart';
import '../features/menu/menu_screen.dart';
import '../features/main_wrapper/main_wrapper_screen.dart';
import '../features/product_details/product_details_screen.dart';
import '../features/cart/cart_screen.dart';
import '../features/search/search_screen.dart';
import '../features/notification/notification_screen.dart';
import '../features/order/order_screen.dart';
import '../features/wishlist/wishlist_screen.dart';
import '../features/store/store_screen.dart';
import '../features/voucher/voucher_screen.dart';
import '../features/store/followed_store_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/profile/edit_profile_screen.dart';
import '../features/product_details/product_showcase_screen.dart';
import '../features/checkout/checkout_screen.dart';
import '../features/home/models/product_model.dart';
import '../features/categories/category_products_showcase_screen.dart';
import 'routes_name.dart';

class Routes {
  static final List<GetPage> routes = [
    GetPage(name: RoutesName.splash, page: () => const SplashScreen()),
    GetPage(name: RoutesName.auth, page: () => const AuthView()),
    GetPage(name: RoutesName.home, page: () => const MainWrapperScreen()),
    GetPage(name: RoutesName.menu, page: () => const MenuScreen()),
    GetPage(
      name: RoutesName.productDetails,
      page: () {
        final args = Get.arguments;
        if (args is Map<String, dynamic>) {
          final heroPrefix = args['heroPrefix'] as String? ?? '';
          final productData = Map<String, dynamic>.from(args);
          productData.remove('heroPrefix'); // Remove heroPrefix from product data
          return ProductDetailsScreen(
            product: productData,
            heroPrefix: heroPrefix,
          );
        }
        return const ProductDetailsScreen(product: {});
      },
    ),
    GetPage(
      name: RoutesName.productShowcase,
      page: () {
        final args = Get.arguments;
        if (args is Map<String, dynamic>) {
          final products = args['products'] as List;
          final productModels = products.map((p) => p as ProductModel).toList();
          return ProductShowcaseScreen(
            products: productModels,
            initialIndex: args['index'] as int,
            heroPrefix: args['heroPrefix'] as String? ?? '',
          );
        }
        return const ProductShowcaseScreen(products: [], initialIndex: 0);
      },
    ),
    GetPage(name: RoutesName.cart, page: () => const CartScreen()),
    GetPage(name: RoutesName.search, page: () => const SearchScreen()),
    GetPage(name: RoutesName.notification, page: () => const NotificationScreen()),
    GetPage(name: RoutesName.order, page: () => const OrderScreen()),
    GetPage(name: RoutesName.wishlist, page: () => const WishlistScreen()),
    GetPage(name: RoutesName.store, page: () => const StoreScreen()),
    GetPage(name: RoutesName.voucher, page: () => const VoucherScreen()),
    GetPage(name: RoutesName.followedStore, page: () => const FollowedStoreScreen()),
    GetPage(name: RoutesName.settings, page: () => const SettingsScreen()),
    GetPage(name: RoutesName.editProfile, page: () => const EditProfileScreen()),
    GetPage(
      name: RoutesName.checkout,
      page: () {
        final args = Get.arguments;
        // For backward compatibility with single product checkout
        if (args is Map<String, dynamic> && args.containsKey('product')) {
          return CheckoutScreen(
            isCartCheckout: false,
            product: args['product'],
          );
        }
        // Default: cart checkout
        return const CheckoutScreen(isCartCheckout: true);
      },
    ),
    GetPage(
      name: RoutesName.categoryProductsShowcase,
      page: () {
        final args = Get.arguments;
        if (args is Map<String, dynamic>) {
          return CategoryProductsShowcaseScreen(
            categoryName: args['categoryName'] as String,
            categoryId: args['categoryId'] as String,
          );
        }
        return const CategoryProductsShowcaseScreen(
          categoryName: 'Category',
          categoryId: '',
        );
      },
    ),
  ];
}
