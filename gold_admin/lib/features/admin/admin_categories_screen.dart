import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../theme/app_colors.dart';
import '../../core/network/api_constants.dart';
import '../../utils/gallery/custom_gallery.dart';
import '../categories/models/category_model.dart';
import 'controllers/admin_controller.dart';

class AdminCategoriesScreen extends StatefulWidget {
  const AdminCategoriesScreen({super.key});

  @override
  State<AdminCategoriesScreen> createState() => _AdminCategoriesScreenState();
}

class _AdminCategoriesScreenState extends State<AdminCategoriesScreen> {
  late AdminController _controller;

  @override
  void initState() {
    super.initState();
    _controller = Get.find<AdminController>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_controller.categories.isEmpty) {
        _controller.loadCategories();
      }
    });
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
          'Manage Categories',
          style: TextStyle(
            color: AppColors.text(context),
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, color: AppColors.green(context)),
            onPressed: () => _controller.loadCategories(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCategoryForm(context),
        backgroundColor: AppColors.green(context),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          'Add Category',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: Obx(() {
        if (_controller.isLoadingCategories.value) {
          return Center(
            child: CircularProgressIndicator(color: AppColors.green(context)),
          );
        }

        if (_controller.categories.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.category_outlined,
                  size: 64,
                  color: Colors.grey.shade400,
                ),
                const SizedBox(height: 16),
                Text(
                  'No categories yet',
                  style: TextStyle(color: Colors.grey.shade500, fontSize: 16),
                ),
                const SizedBox(height: 8),
                Text(
                  'Add categories to organize your products',
                  style: TextStyle(color: Colors.grey.shade400, fontSize: 14),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          color: AppColors.green(context),
          onRefresh: () => _controller.loadCategories(),
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
            itemCount: _controller.categories.length,
            itemBuilder: (context, index) {
              return _buildCategoryCard(_controller.categories[index]);
            },
          ),
        );
      }),
    );
  }

  Widget _buildCategoryCard(CategoryModel category) {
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
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Category Image
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: category.image != null && category.image!.isNotEmpty
                  ? Image.network(
                      category.image!.startsWith('http')
                          ? category.image!
                          : '${ApiConstants.imageBaseUrl}${category.image}',
                      width: 70,
                      height: 70,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _buildPlaceholderImage(),
                    )
                  : _buildPlaceholderImage(),
            ),
            const SizedBox(width: 16),
            // Category Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    category.name,
                    style: TextStyle(
                      color: AppColors.text(context),
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  if (category.description != null &&
                      category.description!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      category.description!,
                      style: TextStyle(
                        color: Colors.grey.shade500,
                        fontSize: 13,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  if (category.makingChargesPercentDefault != null) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.gold(context).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'Making: ${category.makingChargesPercentDefault!.toStringAsFixed(0)}%',
                        style: TextStyle(
                          color: AppColors.gold(context),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            // Actions
            Column(
              children: [
                IconButton(
                  onPressed: () =>
                      _showCategoryForm(context, category: category),
                  icon: Icon(
                    Icons.edit_outlined,
                    color: AppColors.green(context),
                  ),
                ),
                IconButton(
                  onPressed: () => _showDeleteDialog(category),
                  icon: const Icon(Icons.delete_outlined, color: Colors.red),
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
      width: 70,
      height: 70,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        Icons.category_outlined,
        color: Colors.grey.shade400,
        size: 28,
      ),
    );
  }

  void _showDeleteDialog(CategoryModel category) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Category'),
        content: Text(
          'Are you sure you want to delete "${category.name}"?\n\nThis may affect products in this category.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await _controller.deleteCategory(category.id);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showCategoryForm(BuildContext context, {CategoryModel? category}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) =>
          _CategoryFormSheet(category: category, controller: _controller),
    );
  }
}

class _CategoryFormSheet extends StatefulWidget {
  final CategoryModel? category;
  final AdminController controller;

  const _CategoryFormSheet({this.category, required this.controller});

  @override
  State<_CategoryFormSheet> createState() => _CategoryFormSheetState();
}

class _CategoryFormSheetState extends State<_CategoryFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _makingChargesPercentController = TextEditingController();
  final _makingChargesMinController = TextEditingController();
  final _makingChargesMaxController = TextEditingController();

  String? _imageUrl;
  File? _newImage;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.category != null) {
      _nameController.text = widget.category!.name;
      _descriptionController.text = widget.category!.description ?? '';
      _makingChargesPercentController.text =
          widget.category!.makingChargesPercentDefault?.toString() ?? '';
      _makingChargesMinController.text =
          widget.category!.makingChargesMin?.toString() ?? '';
      _makingChargesMaxController.text =
          widget.category!.makingChargesMax?.toString() ?? '';
      _imageUrl = widget.category!.image;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _makingChargesPercentController.dispose();
    _makingChargesMinController.dispose();
    _makingChargesMaxController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final file = await CustomGalleryService.open(context);
    if (file != null) {
      setState(() {
        _newImage = file;
        _imageUrl = null;
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      String? uploadedUrl = _imageUrl;
      if (_newImage != null) {
        uploadedUrl = await widget.controller.uploadImage(_newImage!);
      }

      final categoryData = {
        'name': _nameController.text.trim(),
        'description': _descriptionController.text.trim(),
        'image': uploadedUrl,
        'makingChargesPercentDefault':
            _makingChargesPercentController.text.isNotEmpty
            ? double.parse(_makingChargesPercentController.text.trim())
            : null,
        'makingChargesMin': _makingChargesMinController.text.isNotEmpty
            ? double.parse(_makingChargesMinController.text.trim())
            : null,
        'makingChargesMax': _makingChargesMaxController.text.isNotEmpty
            ? double.parse(_makingChargesMaxController.text.trim())
            : null,
      };

      bool success;
      if (widget.category != null) {
        success = await widget.controller.updateCategory(
          widget.category!.id,
          categoryData,
        );
      } else {
        success = await widget.controller.createCategory(categoryData);
      }

      if (success && mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to save category: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.category != null;
    return Container(
      height: MediaQuery.of(context).size.height * 0.95,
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
                  isEdit ? 'Edit Category' : 'Add Category',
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
              padding: EdgeInsets.fromLTRB(
                16,
                16,
                16,
                MediaQuery.of(context).viewInsets.bottom + 16,
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Image Section
                    Center(
                      child: GestureDetector(
                        onTap: _pickImage,
                        child: Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            color:
                                Theme.of(context).brightness == Brightness.light
                                ? Colors.grey.shade100
                                : Colors.grey.shade800,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: AppColors.green(
                                context,
                              ).withValues(alpha: 0.3),
                            ),
                          ),
                          child: _buildImagePreview(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: Text(
                        'Tap to select image',
                        style: TextStyle(
                          color: Colors.grey.shade500,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Name
                    _buildTextField(
                      controller: _nameController,
                      label: 'Category Name',
                      hint: 'Enter category name',
                      validator: (v) => v!.isEmpty ? 'Name is required' : null,
                    ),
                    const SizedBox(height: 16),

                    // Description
                    _buildTextField(
                      controller: _descriptionController,
                      label: 'Description',
                      hint: 'Enter description (optional)',
                      maxLines: 8,
                    ),
                    const SizedBox(height: 16),

                    // Making Charges Section
                    Text(
                      'Making Charges Settings',
                      style: TextStyle(
                        color: AppColors.text(context),
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 12),

                    _buildTextField(
                      controller: _makingChargesPercentController,
                      label: 'Default Making Charges (%)',
                      hint: 'e.g., 10',
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 16),

                    Row(
                      children: [
                        Expanded(
                          child: _buildTextField(
                            controller: _makingChargesMinController,
                            label: 'Min Making Charges',
                            hint: 'Optional',
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildTextField(
                            controller: _makingChargesMaxController,
                            label: 'Max Making Charges',
                            hint: 'Optional',
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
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

  Widget _buildImagePreview() {
    if (_newImage != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Image.file(_newImage!, fit: BoxFit.cover),
      );
    }
    if (_imageUrl != null && _imageUrl!.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Image.network(
          _imageUrl!.startsWith('http')
              ? _imageUrl!
              : '${ApiConstants.imageBaseUrl}$_imageUrl',
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _buildPlaceholderIcon(),
        ),
      );
    }
    return _buildPlaceholderIcon();
  }

  Widget _buildPlaceholderIcon() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.add_photo_alternate_outlined,
          color: AppColors.green(context),
          size: 40,
        ),
        const SizedBox(height: 4),
        Text(
          'Add Image',
          style: TextStyle(color: AppColors.green(context), fontSize: 12),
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
}
