import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../routes/routes_name.dart';
import '../../theme/app_colors.dart';
import '../../widgets/promo_slider.dart';
import '../../utils/drawer_main/flutter_zoom_drawer.dart';
import 'controllers/products_controller.dart';
import 'models/product_model.dart';
import '../../core/network/api_constants.dart';
import '../categories/controllers/categories_controller.dart';
import '../cart/controllers/cart_controller.dart';

class HomeScreen extends StatelessWidget {
  final ZoomDrawerController? drawerController;

  const HomeScreen({super.key, this.drawerController});

  @override
  Widget build(BuildContext context) {
    // Initialize ProductsController
    final productsController = Get.put(ProductsController());
    final categoriesController = Get.put(CategoriesController());
    final cartController = Get.put(CartController());

    return Scaffold(
      backgroundColor: AppColors.background(context),
      body: RefreshIndicator(
        onRefresh: () async {
          await Future.wait([
            productsController.refreshAllData(),
            categoriesController.loadCategories(),
          ]);
        },
        child: CustomScrollView(
          slivers: [
            // AppBar
            SliverAppBar(
              backgroundColor: AppColors.background(context),
              elevation: 0,
              pinned: true,
              expandedHeight: 0,
              leading: IconButton(
                icon: Icon(Icons.menu, color: AppColors.text(context)),
                onPressed: () {
                  if (drawerController != null) {
                    drawerController!.toggle?.call();
                  } else {
                    Navigator.pushNamed(context, RoutesName.menu);
                  }
                },
              ),

              title: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Icon(
                      Icons.diamond_outlined,
                      color: AppColors.gold(context),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "GOLD",
                        style: TextStyle(
                          color: AppColors.text(context),
                          fontWeight: FontWeight.bold,
                          letterSpacing: 2,
                        ),
                      ),
                      // Online/Offline indicator
                      Obx(
                        () => Row(
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: Icon(
                                productsController.isOnline.value
                                    ? Icons.cloud_done
                                    : Icons.cloud_off,
                                color: productsController.isOnline.value
                                    ? Colors.green
                                    : Colors.grey,
                                size: 14,
                              ),
                            ),
                            Text(
                              productsController.isOnline.value
                                  ? "Online"
                                  : "Offline",
                              style: TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              centerTitle: true,
              actions: [
                IconButton(
                  icon: Icon(Icons.search, color: AppColors.text(context)),
                  onPressed: () =>
                      Navigator.pushNamed(context, RoutesName.search),
                ),
                Stack(
                  alignment: Alignment.center,
                  children: [
                    IconButton(
                      icon: Icon(
                        Icons.shopping_cart_outlined,
                        color: AppColors.text(context),
                      ),
                      onPressed: () =>
                          Navigator.pushNamed(context, RoutesName.cart),
                    ),
                    Positioned(
                      top: 10,
                      right: 8,
                      child: Obx(() {
                        final count = cartController.itemCount;
                        if (count == 0) {
                          return const SizedBox.shrink();
                        }
                        return Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: AppColors.gold(context),
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            count.toString(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 8,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        );
                      }),
                    ),
                  ],
                ),

                const SizedBox(width: 8),
              ],
              flexibleSpace: FlexibleSpaceBar(
                background: Container(color: Colors.transparent),
              ),
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Obx(() {
                      if (productsController.isLoadingBanners.value) {
                        return SizedBox(
                          height: 180,
                          child: Center(
                            child: CircularProgressIndicator(
                              color: AppColors.gold(context),
                            ),
                          ),
                        );
                      }

                      final banners = productsController.banners;
                      if (banners.isEmpty) {
                        return PromoSlider(
                          images: const [
                            'assets/images/slider1.png',
                            'assets/images/slider1.png',
                            'assets/images/slider1.png',
                          ],
                        );
                      }

                      return PromoSlider(
                        images: banners.map((b) => b.image).toList(),
                        useNetworkImages: true,
                      );
                    }),

                    const SizedBox(height: 24),

                    // Category Section
                    _buildSectionHeader(
                      context,
                      "Categories",
                      () => _showAllCategoriesBottomSheet(
                        context,
                        categoriesController,
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 100,
                      child: Obx(() {
                        if (categoriesController.isLoading.value) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }
                        if (categoriesController.categories.isEmpty) {
                          return const Center(child: Text("No categories"));
                        }
                        return Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            ...categoriesController.categories.take(3).map((
                              category,
                            ) {
                              log("Category image: ${category.image}");
                              return _buildCategoryItem(
                                context,
                                category.name,
                                category.image,
                                productsController,
                              );
                            }),
                            _buildMoreButton(context, categoriesController),
                          ],
                        );
                      }),
                    ),

                    const SizedBox(height: 32),

                    // New Arrivals Section
                    _buildSectionHeader(context, "New Arrivals", () {}),
                    const SizedBox(height: 16),
                    Obx(() {
                      if (productsController.isLoadingNewArrivals.value) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      if (productsController.newArrivals.isEmpty) {
                        return const Center(
                          child: Text('No new arrivals available'),
                        );
                      }

                      return SizedBox(
                        height: 220,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: productsController.newArrivals.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 12),
                          itemBuilder: (context, index) => SizedBox(
                            width: 150,
                            child: _buildProductCard(
                              context,
                              productsController.newArrivals[index],
                              allProducts: productsController.newArrivals,
                              currentIndex: index,
                              heroPrefix: 'newArrivals_${index}_',
                            ),
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),

            // Recommendation Header
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20.0,
                  vertical: 10,
                ),
                child: _buildSectionHeader(context, "Recommendation", () {}),
              ),
            ),

            // Recommendation Grid
            Obx(() {
              if (productsController.isLoadingRecommendations.value) {
                return const SliverToBoxAdapter(
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.all(20.0),
                      child: CircularProgressIndicator(),
                    ),
                  ),
                );
              }

              if (productsController.recommendations.isEmpty) {
                return const SliverToBoxAdapter(
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.all(20.0),
                      child: Text('No recommendations available'),
                    ),
                  ),
                );
              }

              return SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.7,
                    mainAxisExtent: 240,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => _buildProductCard(
                      context,
                      productsController.recommendations[index],
                      allProducts: productsController.recommendations,
                      currentIndex: index,
                      heroPrefix: 'recommendations_${index}_',
                    ),
                    childCount: productsController.recommendations.length,
                  ),
                ),
              );
            }),

            // Exclusive Collections Section
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    const SizedBox(height: 10),
                    _buildSectionHeader(
                      context,
                      "Exclusive Collections",
                      () {},
                    ),
                    const SizedBox(height: 16),
                    _buildCollectionBanner(context),
                  ],
                ),
              ),
            ),

            // Best Sellers Section
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    _buildSectionHeader(context, "Best Sellers", () {}),
                    const SizedBox(height: 16),
                    Obx(() {
                      if (productsController.isLoadingBestSellers.value) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      if (productsController.bestSellers.isEmpty) {
                        return const Center(
                          child: Text('No best sellers available'),
                        );
                      }

                      return SizedBox(
                        height: 220,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: productsController.bestSellers.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 12),
                          itemBuilder: (context, index) => SizedBox(
                            width: 150,
                            child: _buildProductCard(
                              context,
                              productsController.bestSellers[index],
                              allProducts: productsController.bestSellers,
                              currentIndex: index,
                              heroPrefix: 'bestSellers_${index}_',
                            ),
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),

            // Footer Message
            SliverToBoxAdapter(child: _buildFooter(context)),

            const SliverToBoxAdapter(child: SizedBox(height: 40)),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(
    BuildContext context,
    String title,
    VoidCallback onSeeAll,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppColors.text(context),
            letterSpacing: 0.5,
          ),
        ),
        GestureDetector(
          onTap: onSeeAll,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.green(context).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              "See all",
              style: TextStyle(
                color: AppColors.green(context),
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCollectionBanner(BuildContext context) {
    return Container(
      height: 200,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        image: const DecorationImage(
          image: NetworkImage("https://picsum.photos/600/300?grayscale"),
          fit: BoxFit.cover,
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [Colors.black.withValues(alpha: 0.7), Colors.transparent],
          ),
        ),
        padding: const EdgeInsets.all(20),
        alignment: Alignment.bottomLeft,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Wedding Collection",
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Up to 40% off on all bridal sets",
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.9),
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(40),
      child: Column(
        children: [
          Icon(
            Icons.diamond_outlined,
            size: 40,
            color: AppColors.gold(context),
          ),
          const SizedBox(height: 16),
          Text(
            "\"Crafting moments of brilliance, one gem at a time. Experience the timeless elegance of our handcrafted jewelry, designed to make you shine.\"",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              fontStyle: FontStyle.italic,
              color: Colors.grey.shade600,
              height: 1.5,
              fontFamily:
                  'Playfair Display', // Assuming a serif font, or fallback to default
            ),
          ),
          const SizedBox(height: 16),
          Container(height: 1, width: 50, color: AppColors.gold(context)),
        ],
      ),
    );
  }

  Widget _buildCategoryItem(
    BuildContext context,
    String title,
    String? imagePath,
    ProductsController controller,
  ) {
    final imageUrl = imagePath != null && imagePath.isNotEmpty
        ? (imagePath.startsWith('http')
              ? imagePath
              : '${ApiConstants.imageBaseUrl}$imagePath')
        : 'https://picsum.photos/50';

    return GestureDetector(
      onTap: () {
        // Navigate to category products showcase
        Navigator.pushNamed(
          context,
          RoutesName.categoryProductsShowcase,
          arguments: {
            'categoryName': title,
            'categoryId': title, // Using name as ID for now
          },
        );
      },
      child: SizedBox(
        width: 80,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.white,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.white20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: CircleAvatar(
                radius: 25,
                backgroundColor: Colors.transparent,
                backgroundImage: NetworkImage(imageUrl),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColors.text(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMoreButton(
    BuildContext context,
    CategoriesController controller,
  ) {
    return GestureDetector(
      onTap: () => _showAllCategoriesBottomSheet(context, controller),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: AppColors.gold(context).withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: CircleAvatar(
              radius: 25,
              backgroundColor: Colors.transparent,
              child: Icon(Icons.arrow_forward, color: AppColors.gold(context)),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "More",
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.text(context),
            ),
          ),
        ],
      ),
    );
  }

  void _showAllCategoriesBottomSheet(
    BuildContext context,
    CategoriesController controller,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: BoxDecoration(
          color: AppColors.background(context),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "All Categories",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.text(context),
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.close, color: AppColors.text(context)),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }
                return GridView.builder(
                  padding: const EdgeInsets.all(20),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    mainAxisSpacing: 20,
                    crossAxisSpacing: 10,
                    childAspectRatio: 0.8,
                  ),
                  itemCount: controller.categories.length,
                  itemBuilder: (context, index) {
                    final category = controller.categories[index];
                    return _buildCategoryItem(
                      context,
                      category.name,
                      category.image,
                      Get.find<ProductsController>(),
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductCard(
    BuildContext context,
    ProductModel product, {
    List<ProductModel>? allProducts,
    int? currentIndex,
    String? heroPrefix,
  }) {
    final effectivePrefix = heroPrefix ?? '';
    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(
          context,
          RoutesName.productShowcase,
          arguments: {
            'products': allProducts ?? [product],
            'index': currentIndex ?? 0,
            'heroPrefix': effectivePrefix,
          },
        );
      },
      child: Stack(
        children: [
          Positioned.fill(
            child: Hero(
              tag: '$effectivePrefix${product.id}_bg',
              child: Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).brightness == Brightness.light
                      ? Colors.white
                      : Colors.grey.shade900,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  children: [
                    Hero(
                      tag: '$effectivePrefix${product.id}_image',
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(20),
                          ),
                          image: DecorationImage(
                            image: NetworkImage(product.mainImage),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 10,
                      right: 10,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.8),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.favorite_border,
                          size: 18,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                        color: AppColors.text(context),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          product.formattedPrice,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: AppColors.green(context),
                          ),
                        ),
                        Row(
                          children: [
                            Icon(
                              Icons.star,
                              color: AppColors.gold(context),
                              size: 12,
                            ),
                            const SizedBox(width: 2),
                            Text(
                              product.rating.toStringAsFixed(1),
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    if (product.makingCharges > 0)
                      Text(
                        'Making: ₹${product.makingCharges.toStringAsFixed(2)}${product.makingChargesPercent != null ? ' (${product.makingChargesPercent!.toStringAsFixed(0)}%)' : ''}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: Colors.grey.shade600,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
