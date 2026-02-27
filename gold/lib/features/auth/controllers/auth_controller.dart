import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/user_model.dart';
import '../repositories/auth_repository.dart';
import '../../../routes/routes_name.dart';
import '../../../core/storage/storage_manager.dart';
import '../../../core/utils/validators.dart';

class AuthController extends GetxController {
  final AuthRepository _authRepository = AuthRepository();
  final StorageManager _storageManager = StorageManager.instance;

  final RxBool isLoading = false.obs;
  final Rx<UserModel?> user = Rx<UserModel?>(null);

  // Form Controllers
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailOrPhoneController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    loadUserFromStorage();
  }

  // Load user data from storage on app startup
  Future<void> loadUserFromStorage() async {
    try {
      if (_storageManager.isLoggedIn()) {
        final userData = _storageManager.getUserData();
        if (userData != null) {
          user.value = UserModel.fromJson(userData);
          final token = _storageManager.getToken();
          if (token != null) {
            _authRepository.setToken(token);
          }
        }
      }
    } catch (e) {
      print('Error loading user from storage: $e');
    }
  }

  // Save user data to storage
  Future<void> _saveUserToStorage(UserModel userModel) async {
    await _storageManager.saveUserData(userModel.toJson());
    await _storageManager.setLoggedIn(true);
  }

  Future<void> loginWithEmail() async {
    if (emailOrPhoneController.text.isEmpty || passwordController.text.isEmpty) {
      Get.snackbar("Error", "Please provide email or phone and password");
      return;
    }

    try {
      isLoading.value = true;

      // Auto-detect if input is email or phone
      final input = emailOrPhoneController.text.trim();
      final inputType = Validators.detectInputType(input);

      String? email;
      String? phone;

      if (inputType == 'email') {
        email = input;
      } else if (inputType == 'phone') {
        phone = Validators.cleanPhoneNumber(input);
      } else {
        Get.snackbar("Error", "Please enter a valid email or phone number");
        isLoading.value = false;
        return;
      }

      final userModel = await _authRepository.login(
        email: email,
        phone: phone,
        password: passwordController.text,
      );
      user.value = userModel;

      // Save user data to storage (token is already saved by repository)
      await _saveUserToStorage(userModel);

      Get.offNamed(RoutesName.home);
    } catch (e) {
      print("Login Error: $e");
      Get.snackbar("Error", e.toString().replaceAll("Exception: ", ""));
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> registerWithEmail() async {
    if (nameController.text.isEmpty ||
        emailOrPhoneController.text.isEmpty ||
        passwordController.text.isEmpty) {
      Get.snackbar("Error", "Please fill all fields");
      return;
    }

    try {
      isLoading.value = true;

      // Auto-detect if input is email or phone
      final input = emailOrPhoneController.text.trim();
      final inputType = Validators.detectInputType(input);

      String? email;
      String? phone;

      if (inputType == 'email') {
        email = input;
      } else if (inputType == 'phone') {
        phone = Validators.cleanPhoneNumber(input);
      } else {
        Get.snackbar("Error", "Please enter a valid email or phone number");
        isLoading.value = false;
        return;
      }

      final userModel = await _authRepository.register(
        name: nameController.text,
        email: email,
        phone: phone,
        password: passwordController.text,
      );
      user.value = userModel;

      // Save user data to storage (token is already saved by repository)
      await _saveUserToStorage(userModel);

      Get.offNamed(RoutesName.home);
    } catch (e) {
      print("Register Error: $e");
      Get.snackbar("Error", e.toString().replaceAll("Exception: ", ""));
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateProfile({
    String? name,
    String? email,
    String? phone,
    String? avatar,
    String? address,
    String? password,
  }) async {
    try {
      isLoading.value = true;
      final userModel = await _authRepository.updateProfile(
        name: name,
        email: email,
        phone: phone,
        avatar: avatar,
        address: address,
        password: password,
      );
      user.value = userModel;

      // Update user data in storage
      await _saveUserToStorage(userModel);

      Get.snackbar("Success", "Profile updated successfully");
    } catch (e) {
      print("Update Profile Error: $e");
      Get.snackbar("Error", e.toString().replaceAll("Exception: ", ""));
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loginWithGoogle() async {
    try {
      isLoading.value = true;
      final userModel = await _authRepository.loginWithGoogle();
      user.value = userModel;
      Get.offNamed(RoutesName.home);
    } catch (e) {
      Get.snackbar("Error", "Google Login failed");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loginWithApple() async {
    try {
      isLoading.value = true;
      final userModel = await _authRepository.loginWithApple();
      user.value = userModel;
      Get.offNamed(RoutesName.home);
    } catch (e) {
      Get.snackbar("Error", "Apple Login failed");
    } finally {
      isLoading.value = false;
    }
  }

  void navigateToSignIn() {
    Get.toNamed(RoutesName.home);
  }

  // Logout user
  Future<void> logout() async {
    try {
      await _storageManager.clearAll();
      user.value = null;
      Get.offAllNamed(RoutesName.auth);
    } catch (e) {
      print('Error during logout: $e');
      Get.snackbar("Error", "Failed to logout");
    }
  }

  @override
  void onClose() {
    nameController.dispose();
    emailOrPhoneController.dispose();
    addressController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}
