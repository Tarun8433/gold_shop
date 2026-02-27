import 'package:flutter/material.dart';
import 'dart:ui';
import '../../theme/app_colors.dart';
import '../../routes/routes_name.dart';
import '../home/models/product_model.dart';

class ProductShowcaseScreen extends StatefulWidget {
  final List<ProductModel> products;
  final int initialIndex;
  final String heroPrefix;

  const ProductShowcaseScreen({
    super.key,
    required this.products,
    required this.initialIndex,
    this.heroPrefix = '',
  });

  @override
  State<ProductShowcaseScreen> createState() => _ProductShowcaseScreenState();
}

class _ProductShowcaseScreenState extends State<ProductShowcaseScreen> {
  // Adjust this value to increase or decrease the background blur
  static const double _blurAmount = 4; 
  
  late PageController _pageController;
  late int _currentIndex;
  late List<ProductModel> _products;

  @override
  void initState() {
    super.initState();
    
    // Deduplicate products to prevent Hero tag conflicts
    // Multiple instances of the same product ID in the PageView will cause
    // "Multiple heroes that share the same tag" exception.
    final seen = <String>{};
    _products = widget.products.where((p) => seen.add(p.id)).toList();

    // Find the correct initial index in the deduplicated list
    if (widget.initialIndex < widget.products.length) {
      final targetId = widget.products[widget.initialIndex].id;
      _currentIndex = _products.indexWhere((p) => p.id == targetId);
    } else {
      _currentIndex = 0;
    }
    
    if (_currentIndex == -1) _currentIndex = 0;

    _pageController = PageController(
      initialPage: _currentIndex,
      viewportFraction: 0.8,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _navigateToDetails(ProductModel product) {
    Navigator.pushNamed(
      context,
      RoutesName.productDetails,
      arguments: {
        ...product.toJson(),
        'heroPrefix': widget.heroPrefix,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SizedBox(
        height: MediaQuery.of(context).size.height,
        child: Stack(
          children: [
            // Parallax Background
            AnimatedBuilder(
              animation: _pageController,
              builder: (context, child) {
                double page = 0;
                if (_pageController.hasClients && _pageController.position.haveDimensions) {
                  page = _pageController.page ?? _currentIndex.toDouble();
                } else {
                  page = _currentIndex.toDouble();
                }
                
                return Stack(
                  children: [
                    for (int i = 0; i < _products.length; i++)
                      if ((i - page).abs() <= 1.5) // Only render visible + adjacent
                        Positioned.fill(
                          child: Transform.translate(
                            offset: Offset(
                              (page - i) * MediaQuery.of(context).size.width, // Inverse slide
                              0,
                            ),
                            child: Image.network(
                              _products[i].mainImage,
                              fit: BoxFit.cover,
                              errorBuilder: (c, e, s) => Container(color: Colors.black),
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
                color: Colors.black.withValues(alpha: 0), // Dark overlay for readability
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
                    // Scale effect for current item vs others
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
                            height: scale * MediaQuery.of(context).size.height * 0.6,
                            width: scale * 400, // Max width constraint
                            child: child,
                          ),
                        );
                      },
                      child: GestureDetector(
                        onTap: () => _navigateToDetails(product),
                        onVerticalDragEnd: (details) {
                          if (details.primaryVelocity! < -500) {
                            // Swipe Up
                            _navigateToDetails(product);
                          } else if (details.primaryVelocity! > 500) {
                            // Swipe Down to close showcase
                            Navigator.pop(context);
                          }
                        },
                        child: _buildShowcaseCard(product, index),
                      ),
                    );
                  },
                ),
            ),
            
            // Close button
            Positioned(
              top: 50,
              right: 20,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white, size: 30),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShowcaseCard(ProductModel product, int index) {
    final prefix = widget.heroPrefix;
    return AnimatedBuilder(
      animation: _pageController,
      builder: (context, child) {
        double page = 0;
        if (_pageController.hasClients && _pageController.position.haveDimensions) {
          page = _pageController.page ?? _currentIndex.toDouble();
        } else {
          page = _currentIndex.toDouble();
        }

        // Parallax alignment for inner image
        // As page moves 0->1 (left swipe), alignment should shift to create parallax
        // We want "opposite" direction.
        // Card moves Left. Image should move Right?
        // (page - index) goes 0->1.
        // Alignment( (page-index), 0 ) moves image content view?
        // Let's restrict the range.
        double parallaxValue = (page - index).clamp(-1.0, 1.0);

        return Stack(
          children: [
            Positioned.fill(
              child: Hero(
                tag: '$prefix${product.id}_bg',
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
                      tag: '$prefix${product.id}_image',
                      child: Material(
                        type: MaterialType.transparency,
                        child: Image.network(
                          product.mainImage,
                          fit: BoxFit.cover,
                          alignment: Alignment(parallaxValue * 0.5, 0), // Parallax effect
                          width: double.infinity,
                        ),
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
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.star, color: AppColors.gold(context), size: 16),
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
