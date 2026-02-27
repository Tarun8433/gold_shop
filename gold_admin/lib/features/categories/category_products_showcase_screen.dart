import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:get/get.dart';
import '../../theme/app_colors.dart';
import '../../routes/routes_name.dart';
import '../home/models/product_model.dart';
import '../home/controllers/products_controller.dart';

class CategoryProductsShowcaseScreen extends StatefulWidget {
  final String categoryName;
  final String categoryId;

  const CategoryProductsShowcaseScreen({
    super.key,
    required this.categoryName,
    required this.categoryId,
  });

  @override
  State<CategoryProductsShowcaseScreen> createState() =>
      _CategoryProductsShowcaseScreenState();
}

class _CategoryProductsShowcaseScreenState
    extends State<CategoryProductsShowcaseScreen> {
  static const double _blurAmount = 4;

  late PageController _pageController;
  int _currentIndex = 0;
  List<ProductModel> _products = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(
      initialPage: 0,
      viewportFraction: 0.8,
    );
    _loadCategoryProducts();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _loadCategoryProducts() async {
    setState(() => _isLoading = true);

    try {
      final productsController = Get.find<ProductsController>();

      // Filter products by category
      final categoryProducts = productsController.recommendations
          .where((p) => p.category == widget.categoryName)
          .toList();

      // If no products in recommendations, check other lists
      if (categoryProducts.isEmpty) {
        final allProducts = [
          ...productsController.newArrivals,
          ...productsController.bestSellers,
          ...productsController.recommendations,
        ];

        final filtered =
            allProducts.where((p) => p.category == widget.categoryName).toList();

        setState(() {
          _products = filtered;
          _isLoading = false;
        });
      } else {
        setState(() {
          _products = categoryProducts;
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Error loading category products: $e');
      setState(() => _isLoading = false);
    }
  }

  void _navigateToDetails(ProductModel product) {
    Navigator.pushNamed(
      context,
      RoutesName.productDetails,
      arguments: product.toJson(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
     // backgroundColor: Colors.black,
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Colors.white),
            )
          : _products.isEmpty
              ? _buildEmptyState()
              : _buildShowcaseContent(),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.inventory_2_outlined,
            size: 80,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            'No products found',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade300,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'in ${widget.categoryName}',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey.shade400,
            ),
          ),
          const SizedBox(height: 32),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            ),
            child: const Text(
              'Go Back',
              style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShowcaseContent() {
    return SizedBox(
      height: MediaQuery.of(context).size.height,
      child: Stack(
        children: [
          // Parallax Background
          AnimatedBuilder(
            animation: _pageController,
            builder: (context, child) {
              double page = 0;
              if (_pageController.hasClients &&
                  _pageController.position.haveDimensions) {
                page = _pageController.page ?? _currentIndex.toDouble();
              } else {
                page = _currentIndex.toDouble();
              }

              return Stack(
                children: [
                  for (int i = 0; i < _products.length; i++)
                    if ((i - page).abs() <= 1.5)
                      Positioned.fill(
                        child: Transform.translate(
                          offset: Offset(
                            (page - i) * MediaQuery.of(context).size.width,
                            0,
                          ),
                          child: Image.network(
                            _products[i].mainImage,
                            fit: BoxFit.cover,
                            errorBuilder: (c, e, s) =>
                                Container(color: Colors.black),
                          ),
                        ),
                      ),
                ],
              );
            },
          ),

          // Blur/Dark Overlay
          Positioned.fill(
            child: Container(
              color: Colors.black.withValues(alpha: 0),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: _blurAmount, sigmaY: _blurAmount),
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.3),
                        Colors.black.withValues(alpha: 0.8),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Top Bar with Category Name
          Positioned(
            top: MediaQuery.of(context).padding.top + 10,
            left: 0,
            right: 0,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white, size: 30),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          widget.categoryName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '${_products.length} Products',
                          style: TextStyle(
                            color: Colors.grey.shade300,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 48), // Balance for back button
                ],
              ),
            ),
          ),

          // Product Counter Indicator
          Positioned(
            top: MediaQuery.of(context).padding.top + 80,
            right: 20,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
              ),
              child: Text(
                '${_currentIndex + 1} / ${_products.length}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),

          // Carousel
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            height: MediaQuery.of(context).size.height * 0.8,
            child: PageView.builder(
              controller: _pageController,
              itemCount: _products.length,
              onPageChanged: (index) {
                setState(() {
                  _currentIndex = index;
                });
              },
              itemBuilder: (context, index) {
                final product = _products[index];
                return AnimatedBuilder(
                  animation: _pageController,
                  builder: (context, child) {
                    double page = 0;
                    if (_pageController.position.haveDimensions) {
                      page = _pageController.page ?? _currentIndex.toDouble();
                    } else {
                      page = _currentIndex.toDouble();
                    }

                    double value = (page - index).abs();
                    double scale = (1 - (value * 0.2)).clamp(0.6, 1);

                    return Center(
                      child: SizedBox(
                        height:
                            scale * MediaQuery.of(context).size.height * 0.6,
                        width: scale * 400,
                        child: child,
                      ),
                    );
                  },
                  child: GestureDetector(
                    onTap: () => _navigateToDetails(product),
                    onVerticalDragEnd: (details) {
                      if (details.primaryVelocity! < -500) {
                        _navigateToDetails(product);
                      } else if (details.primaryVelocity! > 500) {
                        Navigator.pop(context);
                      }
                    },
                    child: _buildShowcaseCard(product, index),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShowcaseCard(ProductModel product, int index) {
    return AnimatedBuilder(
      animation: _pageController,
      builder: (context, child) {
        double page = 0;
        if (_pageController.hasClients &&
            _pageController.position.haveDimensions) {
          page = _pageController.page ?? _currentIndex.toDouble();
        } else {
          page = _currentIndex.toDouble();
        }

        double parallaxValue = (page - index).clamp(-1.0, 1.0);

        return Stack(
          children: [
            Positioned.fill(
              child: Hero(
                tag: '${product.id}_bg',
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: Theme.of(context).brightness == Brightness.light
                        ? Colors.white
                        : Colors.grey.shade900,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.2),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 2,
                    child: Hero(
                      tag: '${product.id}_image',
                      child: Image.network(
                        product.mainImage,
                        fit: BoxFit.cover,
                        alignment: Alignment(parallaxValue * 0.5, 0),
                        width: double.infinity,
                      ),
                    ),
                  ),
                  Flexible(
                    flex: 1,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Hero(
                            tag: '${product.id}_title',
                            child: Material(
                              color: Colors.transparent,
                              child: Text(
                                product.name,
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.text(context),
                                  decoration: TextDecoration.none,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Hero(
                                tag: '${product.id}_price',
                                child: Material(
                                  color: Colors.transparent,
                                  child: Text(
                                    product.formattedPrice,
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.green(context),
                                      decoration: TextDecoration.none,
                                    ),
                                  ),
                                ),
                              ),
                              if (product.hasDiscount) ...[
                                const SizedBox(width: 8),
                                Text(
                                  product.formattedOriginalPrice,
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey,
                                    decoration: TextDecoration.lineThrough,
                                    fontWeight: FontWeight.normal,
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.star,
                                      color: AppColors.gold(context), size: 16),
                                  const SizedBox(width: 4),
                                  Text(
                                    "${product.rating} (${product.numReviews} reviews)",
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey,
                                      decoration: TextDecoration.none,
                                      fontWeight: FontWeight.normal,
                                    ),
                                  ),
                                ],
                              ),
                              if (!product.isInStock)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.red,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: const Text(
                                    'Out of Stock',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    color: AppColors.green(context).withValues(alpha: 0.1),
                    child: Center(
                      child: Text(
                        "Swipe Up for Details",
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: AppColors.green(context),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
