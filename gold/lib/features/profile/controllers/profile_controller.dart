import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../auth/models/user_model.dart';
import '../../auth/controllers/auth_controller.dart';
import '../repositories/profile_repository.dart';
import '../models/address_model.dart';
import '../../../utils/camera/custom_camera.dart';
import '../../../utils/gallery/custom_gallery.dart';
import '../../../utils/permissions/permission_handler.dart';

class ProfileController extends GetxController {
  final ProfileRepository _profileRepository = ProfileRepository();
  final AuthController _authController = Get.find<AuthController>();
  final AppPermissionHandler _permissionHandler = AppPermissionHandler();

  final RxBool isLoading = false.obs;
  final RxList<AddressModel> addresses = <AddressModel>[].obs;

  // Form Controllers
  late TextEditingController nameController;
  late TextEditingController emailController;
  late TextEditingController phoneController;
  late TextEditingController addressController;

  @override
  void onInit() {
    super.onInit();
    _initializeControllers();
    _loadAddresses();
  }

  void _initializeControllers() {
    final user = _authController.user.value;
    nameController = TextEditingController(text: user?.name ?? "");
    emailController = TextEditingController(text: user?.email ?? "");
    phoneController = TextEditingController(text: user?.phone ?? "");
    addressController = TextEditingController(text: user?.address ?? "");
  }

  Future<void> _loadAddresses() async {
    try {
      final result = await _profileRepository.getAddresses();
      addresses.assignAll(result);
    } catch (e) {
      print('Load Addresses Error: $e');
    }
  }

  // Get current user
  UserModel? get currentUser => _authController.user.value;

  // Update profile
  Future<void> updateProfile({String? avatarUrl}) async {
    // Validate that at least email or phone is provided
    if (emailController.text.isEmpty && phoneController.text.isEmpty) {
      Get.snackbar("Error", "Please provide at least email or phone number");
      return;
    }

    if (nameController.text.isEmpty) {
      Get.snackbar("Error", "Name is required");
      return;
    }

    try {
      isLoading.value = true;

      final userModel = await _profileRepository.updateProfile(
        name: nameController.text,
        email: emailController.text.isNotEmpty ? emailController.text : null,
        phone: phoneController.text.isNotEmpty ? phoneController.text : null,
        address: addressController.text.isNotEmpty ? addressController.text : null,
        avatar: avatarUrl,
      );

      // Update user in AuthController
      _authController.user.value = userModel;

      // Save to storage
      await _authController.updateProfile(
        name: userModel.name,
        email: userModel.email,
        phone: userModel.phone,
        address: userModel.address,
        avatar: userModel.avatar,
      );

      Get.back(); // Close the screen
      Get.snackbar("Success", "Profile updated successfully");
    } catch (e) {
      print("Update Profile Error: $e");
      Get.snackbar("Error", e.toString().replaceAll("Exception: ", ""));
    } finally {
      isLoading.value = false;
    }
  }

  // Upload avatar
  Future<void> uploadAvatar() async {
    Get.bottomSheet(
      Container(
        color: Get.isDarkMode ? Colors.grey[900] : Colors.white,
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Take Photo'),
              onTap: () async {
                Get.back(); // Close bottom sheet
                _handleImageSelection(source: 'camera');
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Choose from Gallery'),
              onTap: () async {
                Get.back(); // Close bottom sheet
                _handleImageSelection(source: 'gallery');
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleImageSelection({required String source}) async {
    try {
      File? file;
      if (source == 'camera') {
        // Request camera permission using permission handler
        final hasPermission = await _permissionHandler.requestCameraPermission();
        if (hasPermission) {
          // Navigate to CustomCameraPage
          final result = await Get.to(() => const CustomCameraPage());
          if (result is File) {
            file = result;
          }
        } else {
          return; // Permission denied or permanently denied
        }
      } else {
        // Request gallery permission using permission handler
        final hasPermission = await _permissionHandler.requestGalleryPermission();

        if (hasPermission) {
          // Show CustomGalleryPage via helper
          if (Get.context != null) {
            file = await CustomGalleryService.open(Get.context!);
          }
        } else {
          return; // Permission denied or permanently denied
        }
      }

      if (file != null) {
        // Validate file type (images only)
        final ext = file.path.split('.').last.toLowerCase();
        if (!['jpg', 'jpeg', 'png', 'heic', 'webp'].contains(ext)) {
          Get.snackbar("Error", "Please select an image file");
          return;
        }

        isLoading.value = true;
        
        // Upload file
        final String fileUrl = await _profileRepository.uploadFile(file);
        
        // Update user model locally and in backend
        await updateProfile(avatarUrl: fileUrl);
      }
    } catch (e) {
      print("Upload Error: $e");
      Get.snackbar("Error", "Failed to upload image: $e");
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    addressController.dispose();
    super.onClose();
  }
}
