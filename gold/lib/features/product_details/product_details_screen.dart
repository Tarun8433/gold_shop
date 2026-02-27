import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:gold/widgets/elevated_circuler_btn.dart';
import '../../theme/app_colors.dart';
import '../../routes/routes_name.dart';
import '../../core/network/api_constants.dart';
import '../home/models/product_model.dart';
import '../home/models/review_model.dart';
import '../home/controllers/products_controller.dart';
import '../cart/controllers/cart_controller.dart';

class ProductDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> product;
  final String heroPrefix;

  const ProductDetailsScreen({
    super.key,
    required this.product,
    this.heroPrefix = '',
  });

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  int _selectedSizeIndex = 0;
  int _currentImageIndex = 0;
  late ProductModel _product;
  List<ProductModel> _similarProducts = [];
  bool _isLoadingSimilar = false;
  final CartController _cartController = Get.put(CartController());
  final RxBool _isInCart = false.obs;
  final RxList<ReviewModel> _reviews = <ReviewModel>[].obs;
  final RxBool _isLoadingReviews = false.obs;
  final PageController _imagePageController = PageController();

  // Simulated state for "Bought from here" - Set to true to see "Write a Review" button
  final bool _hasPurchased = false;

  @override
  void initState() {
    super.initState();
    _product = ProductModel.fromJson(widget.product);
    _loadSimilarProducts();
    _checkCartStatus();
    _loadReviews();
  }

  @override
  void dispose() {
    _imagePageController.dispose();
    super.dispose();
  }

  String _resolveImageUrl(String image) {
    if (image.startsWith('http')) return image;
    return '${ApiConstants.imageBaseUrl}$image';
  }

  void _checkCartStatus() async {
    // Backend check
    try {
      final status = await _cartController.checkProductInCart(_product.id);
      _isInCart.value = status;
    } catch (e) {
      print("Failed to check cart status: $e");
    }
  }

  void _loadReviews() async {
    final productsController = Get.find<ProductsController>();
    _isLoadingReviews.value = true;
    try {
      final reviews = await productsController.repository.getProductReviews(
        _product.id,
      );
      _reviews.assignAll(reviews);
    } catch (e) {
      print('Load Reviews Error: $e');
    } finally {
      _isLoadingReviews.value = false;
    }
  }

  void _loadSimilarProducts() async {
    setState(() => _isLoadingSimilar = true);
    final productsController = Get.find<ProductsController>();

    // Get products from the same category
    final similar = productsController.recommendations
        .where((p) => p.category == _product.category && p.id != _product.id)
        .take(5)
        .toList();

    setState(() {
      _similarProducts = similar;
      _isLoadingSimilar = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final prefix = widget.heroPrefix;
    return Scaffold(
      body: GestureDetector(
        onVerticalDragEnd: (details) {
          if (details.primaryVelocity! > 500) {
            Navigator.pop(context);
          }
        },
        child: Stack(
          children: [
            // Background Image (Top Half)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: MediaQuery.of(context).size.height * 0.5,
              child: Hero(
                tag: '$prefix${_product.id}_image',
                child: Material(
                  type: MaterialType.transparency,
                  child: Stack(
                    children: [
                      SizedBox(
                        height: Get.height * 0.5,
                        child: PageView.builder(
                          controller: _imagePageController,
                          onPageChanged: (index) {
                            setState(() {
                              _currentImageIndex = index;
                            });
                          },
                          itemCount: _product.images.length,
                          itemBuilder: (context, index) {
                            final imageUrl = _resolveImageUrl(
                              _product.images[index],
                            );
                            return ClipRRect(
                              borderRadius: BorderRadius.circular(20),
                              child: Image.network(
                                imageUrl,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    color: Colors.grey.shade300,
                                    child: const Icon(
                                      Icons.image_not_supported,
                                      size: 60,
                                      color: Colors.grey,
                                    ),
                                  );
                                },
                              ),
                            );
                          },
                        ),
                      ),
                      
                      Positioned(
                        top: Get.height * 0.1,
                        left: 16,
                        right: 16,
                        child: Row(
                          children: [
                            _product.images.length > 1 ? SizedBox(
                              width: 72,
                              height: Get.height * 0.5,
                              child: ListView.separated(
                                scrollDirection: Axis.vertical,
                                itemCount: _product.images.length,
                                separatorBuilder: (_, __) => const SizedBox(height: 8),
                                itemBuilder: (context, index) {
                                  final imageUrl = _resolveImageUrl(
                                    _product.images[index],
                                  );
                                  final isSelected = index == _currentImageIndex;
                                  return GestureDetector(
                                    onTap: () {
                                      _imagePageController.animateToPage(
                                        index,
                                        duration: const Duration(milliseconds: 250),
                                        curve: Curves.easeInOut,
                                      );
                                      setState(() {
                                        _currentImageIndex = index;
                                      });
                                    },
                                    child: Container(
                                      width: 72,
                                      height: 72,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: isSelected
                                              ? AppColors.green(context)
                                              : Colors.grey.shade300,
                                          width: isSelected ? 2 : 1,
                                        ),
                                      ),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(10),
                                        child: Image.network(
                                          imageUrl,
                                          fit: BoxFit.cover,
                                          errorBuilder: (context, error, stackTrace) {
                                            return Container(
                                              color: Colors.grey.shade200,
                                              child: const Icon(
                                                Icons.image_not_supported,
                                                size: 30,
                                                color: Colors.grey,
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ) : SizedBox(),
                          ],
                        ),
                      ),
                      
                    ],
                  ),
                ),
              ),
            ),

            // Top Buttons (Back, Share, Like)
            Positioned(
              top: MediaQuery.of(context).padding.top + 10,
              left: 20,
              right: 20,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  buildIconButton(
                    context,
                    Icons.arrow_back,
                    () => Navigator.pop(context),
                  ),
                  Row(
                    children: [
                      buildIconButton(context, Icons.share_outlined, () {}),
                      const SizedBox(width: 12),
                      buildIconButton(context, Icons.favorite_border, () {}),
                    ],
                  ),
                ],
              ),
            ),

            // Draggable Scrollable Sheet
            DraggableScrollableSheet(
              initialChildSize: 0.55,
              minChildSize: 0.55,
              maxChildSize: 0.95,
              builder: (context, scrollController) {
                return Container(
                  decoration: BoxDecoration(
                    color: AppColors.background(context),
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(32),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 20,
                        offset: const Offset(0, -5),
                      ),
                    ],
                  ),
                  child: SingleChildScrollView(
                    controller: scrollController,
                    padding: const EdgeInsets.fromLTRB(
                      24,
                      24,
                      24,
                      100,
                    ), // Bottom padding for button
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Handle bar
                        Center(
                          child: Container(
                            width: 40,
                            height: 4,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade300,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Title and Price
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 3,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Hero(
                                    tag: '${_product.id}_title',
                                    child: Material(
                                      color: Colors.transparent,
                                      child: Text(
                                        _product.name,
                                        style: TextStyle(
                                          fontSize: 24,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.text(context),
                                          height: 1.2,
                                        ),
                                      ),
                                    ),
                                  ),
                                  Obx(
                                    () => _isInCart.value
                                        ? Container(
                                            margin: const EdgeInsets.only(
                                              top: 8,
                                            ),
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AppColors.green(
                                                context,
                                              ).withValues(alpha: 0.1),
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                              border: Border.all(
                                                color: AppColors.green(context),
                                              ),
                                            ),
                                            child: Text(
                                              'Already in Cart',
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.bold,
                                                color: AppColors.green(context),
                                              ),
                                            ),
                                          )
                                        : const SizedBox.shrink(),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 16),
                            Flexible(
                              flex: 2,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  if (_product.hasDiscount)
                                    Text(
                                      _product.formattedOriginalPrice,
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey.shade600,
                                        decoration: TextDecoration.lineThrough,
                                      ),
                                    ),
                                  Hero(
                                    tag: '${_product.id}_price',
                                    child: Material(
                                      color: Colors.transparent,
                                      child: Text(
                                        _product.formattedPrice,
                                        style: TextStyle(
                                          fontSize: 22,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.green(context),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  if (_product.makingCharges > 0)
                                    Text(
                                      'Making: ₹${_product.makingCharges.toStringAsFixed(2)}${_product.makingChargesPercent != null ? ' (${_product.makingChargesPercent!.toStringAsFixed(0)}%)' : ''}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.grey.shade600,
                                      ),
                                      textAlign: TextAlign.right,
                                    ),
                                  if (_product.hasDiscount)
                                    Container(
                                      margin: const EdgeInsets.only(top: 4),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.red,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        '${_product.discountPercentage.toStringAsFixed(0)}% OFF',
                                        style: const TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        // Stock Status & Rating
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: _product.isInStock
                                    ? Colors.green.shade50
                                    : Colors.red.shade50,
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(
                                  color: _product.isInStock
                                      ? Colors.green
                                      : Colors.red,
                                  width: 1,
                                ),
                              ),
                              child: Text(
                                _product.isInStock
                                    ? 'In Stock (${_product.stock})'
                                    : 'Out of Stock',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: _product.isInStock
                                      ? Colors.green.shade700
                                      : Colors.red.shade700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Icon(Icons.star, color: Colors.amber, size: 18),
                            const SizedBox(width: 4),
                            Text(
                              '${_product.rating} (${_product.numReviews} reviews)',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: Colors.grey.shade700,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 16),

                        // Description
                        Text(
                          _product.description,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade600,
                            height: 1.5,
                          ),
                        ),

                        // Material & Weight Info
                        if (_product.material != null ||
                            _product.weight != null) ...[
                          const SizedBox(height: 16),
                          Wrap(
                            spacing: 12,
                            runSpacing: 8,
                            children: [
                              if (_product.material != null)
                                _buildInfoChip(
                                  context,
                                  icon: Icons.diamond_outlined,
                                  label: 'Material',
                                  value: _product.material!,
                                ),
                              if (_product.weight != null)
                                _buildInfoChip(
                                  context,
                                  icon: Icons.scale_outlined,
                                  label: 'Weight',
                                  value: '${_product.weight}g',
                                ),
                              if (_product.soldCount > 0)
                                _buildInfoChip(
                                  context,
                                  icon: Icons.shopping_bag_outlined,
                                  label: 'Sold',
                                  value: '${_product.soldCount}',
                                ),
                            ],
                          ),
                        ],

                        const SizedBox(height: 24),

                        // Size Selection (if available)
                        if (_product.sizes != null &&
                            _product.sizes!.isNotEmpty) ...[
                          Text(
                            "Available Sizes",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: AppColors.text(context),
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Size Chips
                          Wrap(
                            spacing: 12,
                            runSpacing: 12,
                            children: List.generate(_product.sizes!.length, (
                              index,
                            ) {
                              final isSelected = _selectedSizeIndex == index;
                              return GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _selectedSizeIndex = index;
                                  });
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? AppColors.green(context)
                                        : Colors.grey.shade100,
                                    borderRadius: BorderRadius.circular(8),
                                    border: isSelected
                                        ? Border.all(
                                            color: AppColors.green(context),
                                            width: 1.5,
                                          )
                                        : null,
                                  ),
                                  child: Text(
                                    _product.sizes![index],
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      color: isSelected
                                          ? Colors.white
                                          : Colors.grey.shade800,
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ),
                          const SizedBox(height: 32),
                        ],

                        // More Products Like This
                        Text(
                          "More Products Like This",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: AppColors.text(context),
                          ),
                        ),
                        const SizedBox(height: 16),
                        _isLoadingSimilar
                            ? const Center(
                                child: Padding(
                                  padding: EdgeInsets.all(20.0),
                                  child: CircularProgressIndicator(),
                                ),
                              )
                            : _similarProducts.isEmpty
                            ? Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(20.0),
                                  child: Text(
                                    'No similar products found',
                                    style: TextStyle(
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                ),
                              )
                            : SizedBox(
                                height: 200,
                                child: ListView.separated(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: _similarProducts.length,
                                  separatorBuilder: (_, __) =>
                                      const SizedBox(width: 16),
                                  itemBuilder: (context, index) {
                                    return _buildSimilarProductCard(
                                      context,
                                      _similarProducts[index],
                                    );
                                  },
                                ),
                              ),

                        const SizedBox(height: 32),

                        // Reviews & Ratings
                        _buildReviewsSection(context),
                      ],
                    ),
                  ),
                );
              },
            ),

            // Bottom Buttons (Add to Cart & Buy Now)
            Positioned(
              bottom: 24,
              left: 24,
              right: 24,
              child: Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 56,
                      child: Obx(() {
                        final sizes = _product.sizes;
                        final selectedSize = sizes != null && sizes.isNotEmpty
                            ? sizes[_selectedSizeIndex.clamp(
                                0,
                                sizes.length - 1,
                              )]
                            : null;
                        final inCart = _cartController.isInCart(
                          _product,
                          size: selectedSize,
                        );

                        return OutlinedButton(
                          onPressed: _product.isInStock && !inCart
                              ? () async {
                                  await _cartController.addToCart(
                                    _product,
                                    quantity: 1,
                                    size: selectedSize,
                                  );
                                }
                              : null,
                          style: OutlinedButton.styleFrom(
                            backgroundColor: AppColors.cartColour(context),
                            side: BorderSide(
                              color: AppColors.cartTextColour(context),
                              width: 2,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: Icon(
                            inCart ? Icons.check : Icons.shopping_bag_outlined,
                            color: AppColors.cartTextColour(context),
                          ),
                        );
                      }),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 3,
                    child: SizedBox(
                      height: 56,
                      child: ElevatedButton(
                        onPressed: _product.isInStock
                            ? () {
                                Navigator.pushNamed(
                                  context,
                                  RoutesName.checkout,
                                  arguments: _product.toJson(),
                                );
                              }
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _product.isInStock
                              ? AppColors.green(context)
                              : Colors.grey,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 5,
                          shadowColor: AppColors.green(
                            context,
                          ).withValues(alpha: 0.4),
                        ),
                        child: Text(
                          _product.isInStock ? "Buy Now" : "Out of Stock",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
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
  }

  Widget _buildSimilarProductCard(BuildContext context, ProductModel product) {
    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(
          context,
          RoutesName.productDetails,
          arguments: product.toJson(),
        );
      },
      child: Container(
        width: 140,
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.light
              ? Colors.white
              : Colors.grey.shade900,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(16),
                  ),
                  image: DecorationImage(
                    image: NetworkImage(_resolveImageUrl(product.mainImage)),
                    fit: BoxFit.cover,
                  ),
                ),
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
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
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
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.green(context),
                        ),
                      ),
                      Row(
                        children: [
                          Icon(Icons.star, color: Colors.amber, size: 12),
                          const SizedBox(width: 2),
                          Text(
                            product.rating.toStringAsFixed(1),
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoChip(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.gold(context)),
          const SizedBox(width: 6),
          Text(
            '$label: ',
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.text(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewsSection(BuildContext context) {
    return Obx(() {
      final reviews = _reviews;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Reviews & Ratings",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.text(context),
                ),
              ),
              if (_hasPurchased)
                TextButton(
                  onPressed: () {},
                  child: Text(
                    "Write a Review",
                    style: TextStyle(
                      color: AppColors.green(context),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),

          // Summary
          Row(
            children: [
              Text(
                _product.rating.toStringAsFixed(1),
                style: TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  color: AppColors.text(context),
                ),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: List.generate(5, (index) {
                      return Icon(
                        index < _product.rating.floor()
                            ? Icons.star
                            : (index < _product.rating
                                  ? Icons.star_half
                                  : Icons.star_border),
                        color: Colors.amber,
                        size: 20,
                      );
                    }),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Based on ${reviews.length} reviews",
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 24),

          if (_isLoadingReviews.value)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(20.0),
                child: CircularProgressIndicator(),
              ),
            )
          else if (reviews.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Text(
                  'No reviews yet. Be the first to review!',
                  style: TextStyle(color: Colors.grey.shade600),
                ),
              ),
            )
          else
            ListView.separated(
              padding: EdgeInsets.zero,
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              itemCount: reviews.length.clamp(0, 3),
              separatorBuilder: (_, __) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                return _buildReviewItem(context, reviews[index]);
              },
            ),
        ],
      );
    });
  }

  Widget _buildReviewItem(BuildContext context, ReviewModel review) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                child: Text(
                  review.name.isNotEmpty ? review.name[0].toUpperCase() : '?',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review.name,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.text(context),
                      ),
                    ),
                    Row(
                      children: List.generate(5, (i) {
                        return Icon(
                          i < review.rating ? Icons.star : Icons.star_border,
                          color: Colors.amber,
                          size: 14,
                        );
                      }),
                    ),
                  ],
                ),
              ),
              Text(
                '${review.createdAt.toLocal()}'
                    .split('.')
                    .first, // Simple date-time display
                style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            review.comment,
            style: TextStyle(color: Colors.grey.shade700, height: 1.5),
          ),
        ],
      ),
    );
  }
}
