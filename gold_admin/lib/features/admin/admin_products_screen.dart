import 'dart:developer';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../theme/app_colors.dart';
import '../../core/network/api_constants.dart';
import '../../utils/gallery/custom_gallery.dart';
import '../home/models/product_model.dart';
import '../categories/models/category_model.dart';
import 'controllers/admin_controller.dart';

class AdminProductsScreen extends StatefulWidget {
  const AdminProductsScreen({super.key});

  @override
  State<AdminProductsScreen> createState() => _AdminProductsScreenState();
}

class _AdminProductsScreenState extends State<AdminProductsScreen> {
  late AdminController _controller;
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _controller = Get.find<AdminController>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_controller.products.isEmpty) {
        _controller.loadProducts();
      }
      if (_controller.categories.isEmpty) {
        _controller.loadCategories();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<ProductModel> get filteredProducts {
    if (_searchQuery.isEmpty) return _controller.products;
    return _controller.products.where((p) {
      return p.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          p.description.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();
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
          'Manage Products',
          style: TextStyle(
            color: AppColors.text(context),
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, color: AppColors.green(context)),
            onPressed: () => _controller.loadProducts(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showProductForm(context),
        backgroundColor: AppColors.green(context),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Add Product', style: TextStyle(color: Colors.white)),
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _searchQuery = value),
              decoration: InputDecoration(
                hintText: 'Search products...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
                filled: true,
                fillColor: Theme.of(context).brightness == Brightness.light
                    ? Colors.grey.shade100
                    : Colors.grey.shade900,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          // Products List
          Expanded(
            child: Obx(() {
              if (_controller.isLoadingProducts.value) {
                return Center(
                  child: CircularProgressIndicator(
                    color: AppColors.green(context),
                  ),
                );
              }

              final products = filteredProducts;
              if (products.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.inventory_2_outlined,
                        size: 64,
                        color: Colors.grey.shade400,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _searchQuery.isEmpty
                            ? 'No products yet'
                            : 'No products found',
                        style: TextStyle(
                          color: Colors.grey.shade500,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                color: AppColors.green(context),
                onRefresh: () => _controller.loadProducts(),
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    return _buildProductCard(products[index]);
                  },
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildProductCard(ProductModel product) {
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
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            // Product Image
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: product.mainImage.isNotEmpty
                  ? Image.network(
                      product.mainImage.startsWith('http')
                          ? product.mainImage
                          : '${ApiConstants.imageBaseUrl}${product.mainImage}',
                      width: 80,
                      height: 80,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _buildPlaceholderImage(),
                    )
                  : _buildPlaceholderImage(),
            ),
            const SizedBox(width: 12),
            // Product Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: TextStyle(
                      color: AppColors.text(context),
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '₹${product.price.toStringAsFixed(2)}',
                    style: TextStyle(
                      color: AppColors.green(context),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: product.stock > 0
                              ? Colors.green.withValues(alpha: 0.1)
                              : Colors.red.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          product.stock > 0
                              ? 'In Stock (${product.stock})'
                              : 'Out of Stock',
                          style: TextStyle(
                            color:
                                product.stock > 0 ? Colors.green : Colors.red,
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      if (product.isFeatured) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.gold(context).withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'Featured',
                            style: TextStyle(
                              color: AppColors.gold(context),
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            // Actions
            Column(
              children: [
                IconButton(
                  onPressed: () => _showProductForm(context, product: product),
                  icon: Icon(
                    Icons.edit_outlined,
                    color: AppColors.green(context),
                  ),
                ),
                IconButton(
                  onPressed: () => _showDeleteDialog(product),
                  icon: const Icon(
                    Icons.delete_outlined,
                    color: Colors.red,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholderImage() {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        Icons.image_outlined,
        color: Colors.grey.shade400,
        size: 32,
      ),
    );
  }

  void _showDeleteDialog(ProductModel product) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Product'),
        content: Text('Are you sure you want to delete "${product.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await _controller.deleteProduct(product.id);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showProductForm(BuildContext context, {ProductModel? product}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _ProductFormSheet(
        product: product,
        controller: _controller,
        categories: _controller.categories,
      ),
    );
  }
}

class _ProductFormSheet extends StatefulWidget {
  final ProductModel? product;
  final AdminController controller;
  final List<CategoryModel> categories;

  const _ProductFormSheet({
    this.product,
    required this.controller,
    required this.categories,
  });

  @override
  State<_ProductFormSheet> createState() => _ProductFormSheetState();
}

class _ProductFormSheetState extends State<_ProductFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _originalPriceController = TextEditingController();
  final _stockController = TextEditingController();
  final _weightController = TextEditingController();
  final _makingChargesController = TextEditingController();
  final _variantValueController = TextEditingController();

  String? _selectedCategory;
  String? _selectedMaterial;
  String? _selectedVariantType;
  bool _isFeatured = false;
  bool _isNewArrival = false;
  bool _isBestSeller = false;
  List<String> _imageUrls = [];
  final List<File> _newImages = [];
  List<String> _variantValues = [];
  bool _isLoading = false;

  final List<String> _materials = ['Gold', 'Silver', 'Platinum', 'Diamond', 'Pearl', 'Other'];
  final List<String> _variantTypes = ['size', 'color'];

  @override
  void initState() {
    super.initState();
    if (widget.product != null) {
      _nameController.text = widget.product!.name;
      _descriptionController.text = widget.product!.description;
      _priceController.text = widget.product!.price.toString();
      _originalPriceController.text = widget.product!.originalPrice?.toString() ?? '';
      _stockController.text = widget.product!.stock.toString();
      _weightController.text = widget.product!.weight?.toString() ?? '';
      _makingChargesController.text = widget.product!.makingCharges.toString();
      _selectedCategory = widget.product!.category;
      _selectedMaterial = widget.product!.material;
      _selectedVariantType = widget.product!.variantType;
      _variantValues = List.from(widget.product!.sizes ?? []);
      _isFeatured = widget.product!.isFeatured;
      _isNewArrival = widget.product!.isNewArrival;
      _isBestSeller = widget.product!.isBestSeller;
      _imageUrls = List.from(widget.product!.images);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _originalPriceController.dispose();
    _stockController.dispose();
    _weightController.dispose();
    _makingChargesController.dispose();
    _variantValueController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final file = await CustomGalleryService.open(context);
    if (file != null) {
      setState(() {
        _newImages.add(file);
      });
    }
  }

  void _removeImage(int index, bool isExisting) {
    setState(() {
      if (isExisting) {
        _imageUrls.removeAt(index);
      } else {
        _newImages.removeAt(index - _imageUrls.length);
      }
    });
  }

  void _addVariantValue() {
    final text = _variantValueController.text.trim();
    if (text.isEmpty) return;
    if (_variantValues.contains(text)) {
      _variantValueController.clear();
      return;
    }
    setState(() {
      _variantValues.add(text);
      _variantValueController.clear();
    });
  }

  void _removeVariantValue(int index) {
    setState(() {
      _variantValues.removeAt(index);
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_imageUrls.isEmpty && _newImages.isEmpty) {
      Get.snackbar('Error', 'Please add at least one image');
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Upload new images
      List<String> uploadedUrls = List.from(_imageUrls);
      for (final file in _newImages) {
        final url = await widget.controller.uploadImage(file);
        if (url != null) {
          uploadedUrls.add(url);
        }
      }
      log('Uploaded URLs: $uploadedUrls');

      final productData = {
        'name': _nameController.text.trim(),
        'description': _descriptionController.text.trim(),
        'price': double.parse(_priceController.text.trim()),
        'originalPrice': _originalPriceController.text.isNotEmpty
            ? double.parse(_originalPriceController.text.trim())
            : null,
        'stock': int.parse(_stockController.text.trim()),
        'images': uploadedUrls,
        'category': _selectedCategory,
        'material': _selectedMaterial,
        'weight': _weightController.text.isNotEmpty
            ? double.parse(_weightController.text.trim())
            : null,
        'makingCharges': _makingChargesController.text.isNotEmpty
            ? double.parse(_makingChargesController.text.trim())
            : 0,
        'variantType': _selectedVariantType,
        'sizes': _selectedVariantType != null && _variantValues.isNotEmpty
            ? _variantValues
            : null,
        'isFeatured': _isFeatured,
        'isNewArrival': _isNewArrival,
        'isBestSeller': _isBestSeller,
      };

      bool success;
      if (widget.product != null) {
        success = await widget.controller.updateProduct(widget.product!.id, productData);
      } else {
        success = await widget.controller.createProduct(productData);
      }

      if (success && mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to save product: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.product != null;
    return Container(
      height: MediaQuery.of(context).size.height * 0.9,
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
                  isEdit ? 'Edit Product' : 'Add Product',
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
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Images Section
                    Text(
                      'Product Images',
                      style: TextStyle(
                        color: AppColors.text(context),
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 120,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          // Existing Images
                          ..._imageUrls.asMap().entries.map((entry) {
                            return _buildImageTile(
                              imageUrl: entry.value,
                              index: entry.key,
                              isExisting: true,
                            );
                          }),
                          // New Images
                          ..._newImages.asMap().entries.map((entry) {
                            return _buildImageTile(
                              file: entry.value,
                              index: _imageUrls.length + entry.key,
                              isExisting: false,
                            );
                          }),
                          // Add Button
                          GestureDetector(
                            onTap: _pickImage,
                            child: Container(
                              width: 100,
                              height: 100,
                              margin: const EdgeInsets.only(right: 12),
                              decoration: BoxDecoration(
                                color: AppColors.green(context).withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppColors.green(context),
                                  style: BorderStyle.solid,
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.add_photo_alternate_outlined,
                                    color: AppColors.green(context),
                                    size: 32,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Add Image',
                                    style: TextStyle(
                                      color: AppColors.green(context),
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Name
                    _buildTextField(
                      controller: _nameController,
                      label: 'Product Name',
                      hint: 'Enter product name',
                      validator: (v) => v!.isEmpty ? 'Name is required' : null,
                    ),
                    const SizedBox(height: 16),

                    // Description
                    _buildTextField(
                      controller: _descriptionController,
                      label: 'Description',
                      hint: 'Enter product description',
                      maxLines: 8,
                      validator: (v) => v!.isEmpty ? 'Description is required' : null,
                    ),
                    const SizedBox(height: 16),

                    // Price Row
                    Row(
                      children: [
                        Expanded(
                          child: _buildTextField(
                            controller: _priceController,
                            label: 'Price (₹)',
                            hint: '0.00',
                            keyboardType: TextInputType.number,
                            validator: (v) => v!.isEmpty ? 'Price is required' : null,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildTextField(
                            controller: _originalPriceController,
                            label: 'Original Price (₹)',
                            hint: 'Optional',
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Stock & Weight Row
                    Row(
                      children: [
                        Expanded(
                          child: _buildTextField(
                            controller: _stockController,
                            label: 'Stock',
                            hint: '0',
                            keyboardType: TextInputType.number,
                            validator: (v) => v!.isEmpty ? 'Stock is required' : null,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildTextField(
                            controller: _weightController,
                            label: 'Weight (grams)',
                            hint: 'Optional',
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Making Charges
                    _buildTextField(
                      controller: _makingChargesController,
                      label: 'Making Charges (₹)',
                      hint: '0.00',
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 16),

                    // Variant Type (Optional)
                    Text(
                      'Variant Type (Optional)',
                      style: TextStyle(
                        color: AppColors.text(context),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: _variantTypes.contains(_selectedVariantType)
                          ? _selectedVariantType
                          : null,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Theme.of(context).brightness == Brightness.light
                            ? Colors.grey.shade100
                            : Colors.grey.shade900,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      hint: const Text('Select variant type (optional)'),
                      items: _variantTypes.map((v) {
                        final label = v == 'size' ? 'Size' : 'Color';
                        return DropdownMenuItem(value: v, child: Text(label));
                      }).toList(),
                      onChanged: (value) => setState(() => _selectedVariantType = value),
                    ),
                    const SizedBox(height: 16),

                    if (_selectedVariantType != null) ...[
                      Text(
                        _selectedVariantType == 'color' ? 'Colors' : 'Sizes',
                        style: TextStyle(
                          color: AppColors.text(context),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _variantValueController,
                              decoration: InputDecoration(
                                hintText: _selectedVariantType == 'color'
                                    ? 'e.g., Gold'
                                    : 'e.g., 6.0',
                                filled: true,
                                fillColor:
                                    Theme.of(context).brightness == Brightness.light
                                        ? Colors.grey.shade100
                                        : Colors.grey.shade900,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                              onSubmitted: (_) => _addVariantValue(),
                            ),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            onPressed: _addVariantValue,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.green(context),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 12,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text('Add'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (_variantValues.isNotEmpty)
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: List.generate(_variantValues.length, (index) {
                            final value = _variantValues[index];
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Theme.of(context).brightness == Brightness.light
                                    ? Colors.grey.shade200
                                    : Colors.grey.shade800,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    value,
                                    style: TextStyle(
                                      color: AppColors.text(context),
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  GestureDetector(
                                    onTap: () => _removeVariantValue(index),
                                    child: const Icon(
                                      Icons.close,
                                      size: 16,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                        ),
                      const SizedBox(height: 16),
                    ],

                    // Category Dropdown
                    Text(
                      'Category',
                      style: TextStyle(
                        color: AppColors.text(context),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: widget.categories.any((c) => c.id == _selectedCategory) ? _selectedCategory : null,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Theme.of(context).brightness == Brightness.light
                            ? Colors.grey.shade100
                            : Colors.grey.shade900,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      hint: const Text('Select category'),
                      items: widget.categories.map((c) {
                        return DropdownMenuItem(
                          value: c.id,
                          child: Text(c.name),
                        );
                      }).toList(),
                      onChanged: (value) => setState(() => _selectedCategory = value),
                      validator: (v) => v == null ? 'Category is required' : null,
                    ),
                    const SizedBox(height: 16),

                    // Material Dropdown
                    Text(
                      'Material',
                      style: TextStyle(
                        color: AppColors.text(context),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: _materials.contains(_selectedMaterial) ? _selectedMaterial : null,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Theme.of(context).brightness == Brightness.light
                            ? Colors.grey.shade100
                            : Colors.grey.shade900,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      hint: const Text('Select material'),
                      items: _materials.map((m) {
                        return DropdownMenuItem(value: m, child: Text(m));
                      }).toList(),
                      onChanged: (value) => setState(() => _selectedMaterial = value),
                    ),
                    const SizedBox(height: 24),

                    // Flags
                    Text(
                      'Product Flags',
                      style: TextStyle(
                        color: AppColors.text(context),
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildSwitchTile('Featured Product', _isFeatured, (v) => setState(() => _isFeatured = v)),
                    _buildSwitchTile('New Arrival', _isNewArrival, (v) => setState(() => _isNewArrival = v)),
                    _buildSwitchTile('Best Seller', _isBestSeller, (v) => setState(() => _isBestSeller = v)),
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

  Widget _buildImageTile({
    String? imageUrl,
    File? file,
    required int index,
    required bool isExisting,
  }) {
    return Stack(
      children: [
        Container(
          width: 100,
          height: 100,
          margin: const EdgeInsets.only(right: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: isExisting
                ? Image.network(
                    imageUrl!.startsWith('http')
                        ? imageUrl
                        : '${ApiConstants.imageBaseUrl}$imageUrl',
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: Colors.grey.shade200,
                      child: const Icon(Icons.broken_image),
                    ),
                  )
                : Image.file(file!, fit: BoxFit.cover),
          ),
        ),
        Positioned(
          top: 4,
          right: 16,
          child: GestureDetector(
            onTap: () => _removeImage(index, isExisting),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.close, color: Colors.white, size: 14),
            ),
          ),
        ),
        if (index == 0)
          Positioned(
            bottom: 4,
            left: 4,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.green(context),
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Text(
                'Main',
                style: TextStyle(color: Colors.white, fontSize: 10),
              ),
            ),
          ),
      ],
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

  Widget _buildSwitchTile(String title, bool value, Function(bool) onChanged) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
            title,
            style: TextStyle(color: AppColors.text(context)),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeTrackColor: AppColors.green(context).withValues(alpha: 0.5),
            activeColor: AppColors.green(context),
          ),
        ],
      ),
    );
  }
}
