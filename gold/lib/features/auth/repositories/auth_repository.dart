import 'dart:developer';

import 'package:get/get.dart';
import '../../../core/network/api_constants.dart';
import '../../../core/network/api_service.dart';
import '../../../core/storage/storage_manager.dart';
import '../models/user_model.dart';

class AuthRepository {
  final ApiService _apiService = Get.find<ApiService>();
  final StorageManager _storageManager = StorageManager.instance;

  Future<UserModel> login({String? email, String? phone, required String password}) async {
    final Map<String, dynamic> body = {
      'password': password,
    };

    if (email != null && email.isNotEmpty) {
      body['email'] = email;
    }
    if (phone != null && phone.isNotEmpty) {
      body['phone'] = phone;
    }

    final response = await _apiService.post(ApiConstants.login, body);
    log("Login: => ${response}");
    // Save token
    if (response['token'] != null) {
      _apiService.setToken(response['token']);
      await _storageManager.saveToken(response['token']);
    }

    return UserModel.fromJson(response);
  }

  Future<UserModel> register({
    required String name,
    String? email,
    String? phone,
    required String password,
  }) async {
    final Map<String, dynamic> body = {
      'name': name,
      'password': password,
    };

    if (email != null && email.isNotEmpty) {
      body['email'] = email;
    }
    if (phone != null && phone.isNotEmpty) {
      body['phone'] = phone;
    }

    final response = await _apiService.post(ApiConstants.register, body);

    // Save token
    if (response['token'] != null) {
      _apiService.setToken(response['token']);
      await _storageManager.saveToken(response['token']);
    }

    return UserModel.fromJson(response);
  }

  Future<UserModel> updateProfile({
    String? name,
    String? email,
    String? phone,
    String? avatar,
    String? address,
    String? password,
  }) async {
    final Map<String, dynamic> body = {};

    if (name != null) body['name'] = name;
    if (email != null) body['email'] = email;
    if (phone != null) body['phone'] = phone;
    if (avatar != null) body['avatar'] = avatar;
    if (address != null) body['address'] = address;
    if (password != null) body['password'] = password;

    final response = await _apiService.put(ApiConstants.profile, body);

    // Update token if provided
    if (response['token'] != null) {
      _apiService.setToken(response['token']);
      await _storageManager.saveToken(response['token']);
    }

    return UserModel.fromJson(response);
  }

  // Placeholder for Google/Apple login until backend supports it or firebase is integrated
  Future<UserModel> loginWithGoogle() async {
    await Future.delayed(const Duration(seconds: 2));
    return UserModel(
      id: '2',
      name: 'Google User',
      email: 'google@example.com',
    );
  }

  Future<UserModel> loginWithApple() async {
    await Future.delayed(const Duration(seconds: 2));
    return UserModel(
      id: '3',
      name: 'Apple User',
      email: 'apple@example.com',
    );
  }

  // Set token for API calls
  void setToken(String token) {
    _apiService.setToken(token);
  }
}
