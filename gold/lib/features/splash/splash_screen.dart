import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/storage/storage_manager.dart';
import '../../routes/routes_name.dart';
import '../../theme/app_colors.dart';
import '../../widgets/slide_to_start.dart';
import '../auth/controllers/auth_controller.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final StorageManager _storageManager = StorageManager.instance;
  bool _isChecking = true;

  @override
  void initState() {
    super.initState();
    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    // Add a small delay for splash screen effect
    await Future.delayed(const Duration(seconds: 1));

    try {
      // Check if user is logged in
      final isLoggedIn = _storageManager.isLoggedIn();

      if (isLoggedIn) {
        // User is logged in, check if we have user data
        final userData = _storageManager.getUserData();

        if (userData != null) {
          // Initialize AuthController and load user data
          final authController = Get.put(AuthController(), permanent: true);
          await authController.loadUserFromStorage();

          // Navigate to home
          Get.offAllNamed(RoutesName.home);
        } else {
          // No user data, show splash screen
          setState(() {
            _isChecking = false;
          });
        }
      } else {
        // Not logged in, show splash screen
        setState(() {
          _isChecking = false;
        });
      }
    } catch (e) {
      print('Error checking auth status: $e');
      // On error, show splash screen
      setState(() {
        _isChecking = false;
      });
    }
  }

  void _navigateToAuth() {
    Get.offAllNamed(RoutesName.auth);
  }

  @override
  Widget build(BuildContext context) {
    if (_isChecking) {
      return Scaffold(
        backgroundColor: AppColors.background(context),
        body: Center(
          child: CircularProgressIndicator(
            color: AppColors.green(context),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background(context),
      body: Column(
        children: [
          // Image Collage Section
          Expanded(
            flex: 3,
            child: Container(
              width: MediaQuery.of(context).size.width,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: Colors.white,
                image: const DecorationImage(
                  image: AssetImage('assets/images/splash1.png'),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),

          // Text and Control Section
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Column(
                    children: [
                      Text(
                        "Begin Your Jewel\nJourney",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: AppColors.text(context),
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        "Explore luxury at your fingertips. offers curated collections of exquisite jewelry.",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),

                  // Indicators
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildIndicator(true, context),
                      _buildIndicator(false, context),
                      _buildIndicator(false, context),
                    ],
                  ),

                  // Slide to Start
                  SizedBox(
                    height: 60,
                    child: SlideToStart(
                      onSlide: _navigateToAuth,
                      text: "Get Started",
                      textStyle: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                      backgroundColor: AppColors.green(context),
                      slideButtonColor: Colors.white,
                      iconColor: AppColors.green(context),
                      shimmerBaseColor: Colors.white,
                      shimmerHighLightColor: Colors.white.withOpacity(0.5),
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

  Widget _buildIndicator(bool isActive, BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      width: isActive ? 24 : 8,
      height: 8,
      decoration: BoxDecoration(
        color: isActive ? AppColors.green(context) : Colors.grey.shade300,
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}
