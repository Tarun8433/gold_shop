import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:gold_admin/widgets/elevated_circuler_btn.dart';
import '../../routes/routes_name.dart';
import '../../theme/app_colors.dart';
import '../../utils/drawer_main/flutter_zoom_drawer.dart';
import '../auth/controllers/auth_controller.dart';

class MenuScreen extends StatelessWidget {
  final ZoomDrawerController? drawerController;
  const MenuScreen({super.key, this.drawerController});

  @override
  Widget build(BuildContext context) {
    // Initialize AuthController if not already in memory
    final AuthController authController = Get.put(AuthController(), permanent: true);

    return Scaffold(
      backgroundColor: AppColors.background(context),
      body: SafeArea(
        child: Stack(
          children: [
            SizedBox(
              width: MediaQuery.of(context).size.width,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 80),
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 28),
                      width: MediaQuery.of(context).size.width * .6,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 20),

                          // Profile Section
                          GestureDetector(
                            onTap: () {
                              if (drawerController != null) {
                                drawerController!.toggle?.call();
                              }
                              Navigator.pushNamed(context, RoutesName.editProfile);
                            },
                            child: Obx(() {
                              final user = authController.user.value;
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: AppColors.green(context),
                                        width: 2,
                                      ),
                                    ),
                                    padding: const EdgeInsets.all(4),
                                    child: CircleAvatar(
                                      radius: 50,
                                      backgroundImage: user?.avatar != null
                                          ? NetworkImage(user!.avatar!)
                                          : const NetworkImage(
                                              'https://picsum.photos/200',
                                            ),
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    user?.name ?? "Guest User",
                                    style: TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.text(context),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    user?.displayContact ?? "guest@example.com",
                                    style: const TextStyle(fontSize: 14, color: Colors.grey),
                                  ),
                                ],
                              );
                            }),
                          ),

                          const SizedBox(height: 40),

                          // Menu Items
                          _buildMenuItem(
                            context,
                            Icons.shopping_cart_outlined,
                            "My Order",
                            onTap: () {
                              if (drawerController != null) {
                                drawerController!.toggle?.call();
                              }
                              Navigator.pushNamed(context, RoutesName.order);
                            },
                          ),
                          _buildMenuItem(
                            context,
                            Icons.favorite_border,
                            "Wishlist",
                            onTap: () {
                              if (drawerController != null) {
                                drawerController!.toggle?.call();
                              }
                              Navigator.pushNamed(context, RoutesName.wishlist);
                            },
                          ),
                          _buildMenuItem(
                            context,
                            Icons.storefront_outlined,
                            "Store",
                            onTap: () {
                              if (drawerController != null) {
                                drawerController!.toggle?.call();
                              }
                              Navigator.pushNamed(context, RoutesName.store);
                            },
                          ),
                          _buildMenuItem(
                            context,
                            Icons.confirmation_number_outlined,
                            "Voucher",
                            trailingText: "10 vouchers",
                            onTap: () {
                              if (drawerController != null) {
                                drawerController!.toggle?.call();
                              }
                              Navigator.pushNamed(context, RoutesName.voucher);
                            },
                          ),
                          _buildMenuItem(
                            context,
                            Icons.local_offer_outlined,
                            "Followed Store",
                            onTap: () {
                              if (drawerController != null) {
                                drawerController!.toggle?.call();
                              }
                              Navigator.pushNamed(context, RoutesName.followedStore);
                            },
                          ),
                          _buildMenuItem(
                            context,
                            Icons.settings_outlined,
                            "Settings",
                            onTap: () {
                              if (drawerController != null) {
                                drawerController!.toggle?.call();
                              }
                              Navigator.pushNamed(context, RoutesName.settings);
                            },
                          ),
                          _buildMenuItem(
                            context,
                            Icons.privacy_tip_outlined,
                            "Privacy Policy",
                          ),
                          _buildMenuItem(
                            context,
                            Icons.help_outline,
                            "Get Help",
                          ),
                          _buildMenuItem(
                            context,
                            Icons.logout,
                            "Logout",
                            onTap: () {
                              authController.logout();
                            },
                          ),

                          const SizedBox(height: 30),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Header
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    buildIconButton(context, Icons.arrow_back, () {
                      if (drawerController != null) {
                        drawerController!.close?.call();
                      } else {
                        Navigator.pop(context);
                      }
                    }),

                    Row(
                      children: [
                        buildIconButton(
                          context,
                          Icons.notifications_outlined,
                          () {
                              Navigator.pushNamed(context, RoutesName.notification);
                          },
                        ),
                        const SizedBox(width: 12),
                        buildIconButton(
                          context,
                          Icons.edit_outlined,
                          () {
                            if (drawerController != null) {
                              drawerController!.toggle?.call();
                            }
                            Navigator.pushNamed(context, RoutesName.editProfile);
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  

  Widget _buildMenuItem(
    BuildContext context,
    IconData icon,
    String title, {
    String? trailingText,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap ?? () {},
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 16),
        child: Row(
          children: [
            Icon(icon, size: 26, color: AppColors.text(context)),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: AppColors.text(context),
                ),
              ),
            ),
            if (trailingText != null)
              Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: Text(
                  trailingText,
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.text(context).withOpacity(0.6),
                  ),
                ),
              ),
            Icon(
              Icons.chevron_right,
              color: AppColors.text(context).withOpacity(0.5),
              size: 24,
            ),
          ],
        ),
      ),
    );
  }
}
