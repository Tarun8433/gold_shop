import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../theme/app_colors.dart';
import '../../core/network/api_constants.dart';
import 'controllers/profile_controller.dart';

class EditProfileScreen extends GetView<ProfileController> {
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Initialize ProfileController
    Get.lazyPut(() => ProfileController());

    return Scaffold(
      backgroundColor: AppColors.background(context),
      body: Obx(() => Stack(
        children: [
          CustomScrollView(
            slivers: [
              SliverAppBar(
                backgroundColor: AppColors.background(context),
                floating: true,
                pinned: true,
                elevation: 0,
                leading: IconButton(
                  icon: Icon(Icons.arrow_back, color: AppColors.text(context)),
                  onPressed: () => Get.back(),
                ),
                title: Text(
                  "Edit Profile",
                  style: TextStyle(
                    color: AppColors.text(context),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                centerTitle: true,
                actions: [
                  TextButton(
                    onPressed: () => controller.updateProfile(),
                    child: Text(
                      "Save",
                      style: TextStyle(
                        color: AppColors.green(context),
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ],
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      // Profile Image
                      GestureDetector(
                        onTap: () => controller.uploadAvatar(),
                        child: Stack(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.green(context),
                                  width: 2,
                                ),
                              ),
                              child: CircleAvatar(
                                radius: 60,
                                backgroundImage: controller.currentUser?.avatar != null
                                    ? NetworkImage(controller.currentUser!.avatar!.startsWith('http')
                                        ? controller.currentUser!.avatar!
                                        : '${ApiConstants.imageBaseUrl}${controller.currentUser!.avatar!}')
                                    : const NetworkImage('https://picsum.photos/200'),
                              ),
                            ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: AppColors.green(context),
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white, width: 2),
                                ),
                                child: const Icon(
                                  Icons.camera_alt,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 40),

                      // Fields
                      _buildTextField(
                        context,
                        label: "Full Name",
                        controller: controller.nameController,
                        icon: Icons.person_outline,
                        isRequired: true,
                      ),
                      const SizedBox(height: 20),
                      _buildTextField(
                        context,
                        label: "Email (Optional if phone provided)",
                        controller: controller.emailController,
                        icon: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                        isRequired: false,
                      ),
                      const SizedBox(height: 20),
                      _buildTextField(
                        context,
                        label: "Phone Number (Optional if email provided)",
                        controller: controller.phoneController,
                        icon: Icons.phone_outlined,
                        keyboardType: TextInputType.phone,
                        isRequired: false,
                      ),
                      const SizedBox(height: 20),
                      _buildTextField(
                        context,
                        label: "Address",
                        controller: controller.addressController,
                        icon: Icons.location_on_outlined,
                        maxLines: 3,
                        isRequired: false,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // Loading Overlay
          if (controller.isLoading.value)
            Container(
              color: Colors.black.withOpacity(0.5),
              child: const Center(
                child: CircularProgressIndicator(),
              ),
            ),
        ],
      )),
    );
  }

  Widget _buildTextField(
    BuildContext context, {
    required String label,
    required TextEditingController controller,
    required IconData icon,
    TextInputType? keyboardType,
    int maxLines = 1,
    bool isRequired = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: AppColors.text(context).withValues(alpha: 0.7),
            fontWeight: FontWeight.w500,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.light
                ? Colors.white
                : Colors.grey.shade900,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            maxLines: maxLines,
            style: TextStyle(
              color: AppColors.text(context),
              fontWeight: FontWeight.w600,
            ),
            decoration: InputDecoration(
              prefixIcon: Icon(icon, color: Colors.grey),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.all(16),
              hintText: "Enter $label",
              hintStyle: TextStyle(color: Colors.grey.shade400),
            ),
            validator: (value) {
              if (isRequired && (value == null || value.isEmpty)) {
                return "Please enter $label";
              }
              return null;
            },
          ),
        ),
      ],
    );
  }
}
