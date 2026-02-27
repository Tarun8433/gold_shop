import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../theme/app_colors.dart';
import '../../core/network/api_constants.dart';
import '../../utils/gallery/custom_gallery.dart';
import '../home/models/banner_model.dart';
import 'controllers/admin_controller.dart';

class AdminBannersScreen extends StatefulWidget {
  const AdminBannersScreen({super.key});

  @override
  State<AdminBannersScreen> createState() => _AdminBannersScreenState();
}

class _AdminBannersScreenState extends State<AdminBannersScreen> {
  late AdminController _controller;

  @override
  void initState() {
    super.initState();
    _controller = Get.find<AdminController>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_controller.banners.isEmpty) {
        _controller.loadBanners();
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
          'Manage Banners',
          style: TextStyle(
            color: AppColors.text(context),
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, color: AppColors.green(context)),
            onPressed: () => _controller.loadBanners(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showBannerForm(context),
        backgroundColor: AppColors.green(context),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Add Banner', style: TextStyle(color: Colors.white)),
      ),
      body: Obx(() {
        if (_controller.isLoadingBanners.value) {
          return Center(
            child: CircularProgressIndicator(color: AppColors.green(context)),
          );
        }

        if (_controller.banners.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.image_outlined,
                  size: 64,
                  color: Colors.grey.shade400,
                ),
                const SizedBox(height: 16),
                Text(
                  'No banners yet',
                  style: TextStyle(color: Colors.grey.shade500, fontSize: 16),
                ),
                const SizedBox(height: 8),
                Text(
                  'Add banners to highlight promotions',
                  style: TextStyle(color: Colors.grey.shade400, fontSize: 14),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          color: AppColors.green(context),
          onRefresh: () => _controller.loadBanners(),
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
            itemCount: _controller.banners.length,
            itemBuilder: (context, index) {
              return _buildBannerCard(_controller.banners[index]);
            },
          ),
        );
      }),
    );
  }

  Widget _buildBannerCard(BannerModel banner) {
    final imageUrl = banner.image.startsWith('http')
        ? banner.image
        : '${ApiConstants.imageBaseUrl}${banner.image}';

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
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.network(
              imageUrl,
              width: 120,
              height: 80,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                width: 120,
                height: 80,
                color: Colors.grey.shade300,
                child: Icon(Icons.broken_image, color: Colors.grey.shade600),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                banner.title?.isNotEmpty == true ? banner.title! : 'Untitled Banner',
                style: TextStyle(
                  color: AppColors.text(context),
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (banner.subtitle != null && banner.subtitle!.isNotEmpty)
                    Text(
                      banner.subtitle!,
                      style: TextStyle(
                        color: Colors.grey.shade500,
                        fontSize: 13,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  if (banner.linkUrl != null && banner.linkUrl!.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        banner.linkUrl!,
                        style: TextStyle(
                          color: AppColors.green(context),
                          fontSize: 12,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
              ),
              trailing: PopupMenuButton(
                icon: Icon(Icons.more_vert, color: Colors.grey.shade500),
                itemBuilder: (context) => [
                  PopupMenuItem(
                    onTap: () => Future.delayed(
                      const Duration(milliseconds: 100),
                      () => _showBannerForm(context, banner: banner),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.edit_outlined, size: 18),
                        SizedBox(width: 8),
                        Text('Edit'),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    onTap: () => _showDeleteDialog(banner),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.delete_outlined,
                          size: 18,
                          color: Colors.red,
                        ),
                        SizedBox(width: 8),
                        Text('Delete', style: TextStyle(color: Colors.red)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showBannerForm(BuildContext context, {BannerModel? banner}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _BannerFormSheet(
        banner: banner,
        controller: _controller,
      ),
    );
  }

  void _showDeleteDialog(BannerModel banner) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Banner'),
          content: const Text('Are you sure you want to delete this banner?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(context);
                final success = await _controller.deleteBanner(banner.id);
                if (!success && mounted) {
                  Get.snackbar('Error', 'Failed to delete banner');
                }
              },
              child: const Text(
                'Delete',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _BannerFormSheet extends StatefulWidget {
  final BannerModel? banner;
  final AdminController controller;

  const _BannerFormSheet({this.banner, required this.controller});

  @override
  State<_BannerFormSheet> createState() => _BannerFormSheetState();
}

class _BannerFormSheetState extends State<_BannerFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _subtitleController = TextEditingController();
  final _linkUrlController = TextEditingController();
  File? _imageFile;
  String? _imageUrl;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.banner != null) {
      _titleController.text = widget.banner!.title ?? '';
      _subtitleController.text = widget.banner!.subtitle ?? '';
      _linkUrlController.text = widget.banner!.linkUrl ?? '';
      _imageUrl = widget.banner!.image;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _subtitleController.dispose();
    _linkUrlController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final file = await CustomGalleryService.open(context);
    if (file != null) {
      setState(() {
        _imageFile = file;
        _imageUrl = null;
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_imageFile == null && (_imageUrl == null || _imageUrl!.isEmpty)) {
      Get.snackbar('Error', 'Please select an image');
      return;
    }

    setState(() => _isLoading = true);

    try {
      String? imageUrl = _imageUrl;
      if (_imageFile != null) {
        imageUrl = await widget.controller.uploadImage(_imageFile!);
      }

      if (imageUrl == null) {
        Get.snackbar('Error', 'Failed to upload image');
        return;
      }

      final bannerData = {
        'image': imageUrl,
        'title': _titleController.text.trim(),
        'subtitle': _subtitleController.text.trim().isNotEmpty
            ? _subtitleController.text.trim()
            : null,
        'linkUrl': _linkUrlController.text.trim().isNotEmpty
            ? _linkUrlController.text.trim()
            : null,
      };

      bool success;
      if (widget.banner != null) {
        success = await widget.controller.updateBanner(
          widget.banner!.id,
          bannerData,
        );
      } else {
        success = await widget.controller.createBanner(bannerData);
      }

      if (success && mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to save banner: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.banner != null;
    final displayImageUrl = _imageUrl != null && _imageUrl!.isNotEmpty
        ? (_imageUrl!.startsWith('http')
            ? _imageUrl!
            : '${ApiConstants.imageBaseUrl}$_imageUrl')
        : null;

    return Container(
      height: MediaQuery.of(context).size.height * 0.8,
      decoration: BoxDecoration(
        color: AppColors.background(context),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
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
                  isEdit ? 'Edit Banner' : 'Add Banner',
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
                    Text(
                      'Banner Image',
                      style: TextStyle(
                        color: AppColors.text(context),
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 12),
                    GestureDetector(
                      onTap: _pickImage,
                      child: Container(
                        height: 160,
                        decoration: BoxDecoration(
                          color: AppColors.green(context).withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.green(context),
                          ),
                        ),
                        child: Center(
                          child: _imageFile != null
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Image.file(
                                    _imageFile!,
                                    width: double.infinity,
                                    height: 160,
                                    fit: BoxFit.cover,
                                  ),
                                )
                              : displayImageUrl != null
                                  ? ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: Image.network(
                                        displayImageUrl,
                                        width: double.infinity,
                                        height: 160,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) => Icon(
                                          Icons.broken_image,
                                          color: Colors.grey.shade600,
                                        ),
                                      ),
                                    )
                                  : Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.add_photo_alternate_outlined,
                                          color: AppColors.green(context),
                                          size: 32,
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          'Tap to select image',
                                          style: TextStyle(
                                            color: AppColors.green(context),
                                            fontSize: 13,
                                          ),
                                        ),
                                      ],
                                    ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    TextFormField(
                      controller: _titleController,
                      decoration: const InputDecoration(
                        labelText: 'Title',
                        hintText: 'Enter banner title',
                      ),
                      validator: (v) =>
                          v == null || v.trim().isEmpty ? 'Title is required' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _subtitleController,
                      decoration: const InputDecoration(
                        labelText: 'Subtitle (Optional)',
                        hintText: 'Enter banner subtitle',
                      ),
                      maxLines: 2,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _linkUrlController,
                      decoration: const InputDecoration(
                        labelText: 'Link URL (Optional)',
                        hintText: 'https://example.com',
                      ),
                      keyboardType: TextInputType.url,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

