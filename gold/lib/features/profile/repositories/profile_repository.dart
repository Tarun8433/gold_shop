import 'dart:developer';
import 'dart:io';
import 'package:get/get.dart';
import '../../../core/network/api_constants.dart';
import '../../../core/network/api_service.dart';
import '../../../core/storage/storage_manager.dart';
import '../../auth/models/user_model.dart';
import '../models/address_model.dart';

class ProfileRepository {
  final ApiService _apiService = Get.find<ApiService>();
  final StorageManager _storageManager = StorageManager.instance;

  Future<UserModel> updateProfile({
    String? name,
    String? email,
    String? phone,
    String? avatar,
    String? address,
  }) async {
    final Map<String, dynamic> body = {};

    if (name != null) body['name'] = name;
    if (email != null) body['email'] = email;
    if (phone != null) body['phone'] = phone;
    if (avatar != null) body['avatar'] = avatar;
    if (address != null) body['address'] = address;

    final response = await _apiService.put(ApiConstants.profile, body);

    // Update token if provided
    if (response['token'] != null) {
      _apiService.setToken(response['token']);
      await _storageManager.saveToken(response['token']);
    }

    // Save user data to storage
    final userModel = UserModel.fromJson(response);
    await _storageManager.saveUserData(userModel.toJson());

    return userModel;
  }

  Future<UserModel> getProfile() async {
    final response = await _apiService.get(ApiConstants.profile);
    log("Profile Response: $response");
    return UserModel.fromJson(response);
  }

  Future<String> uploadFile(File file) async {
    final response = await _apiService.uploadFile(ApiConstants.upload, file);
    return response['file']; // Assuming backend returns { "message": "...", "file": "/uploads/..." }
  }

  Future<List<Map<String, dynamic>>> getPaymentMethods() async {
    final response = await _apiService.get(ApiConstants.paymentMethods);
    final List<dynamic> methodsJson = response as List<dynamic>;
    return methodsJson
        .map((json) => json as Map<String, dynamic>)
        .toList();
  }

  Future<List<Map<String, dynamic>>> addPaymentMethod({
    String? type,
    required String brand,
    required String last4,
    required int expMonth,
    required int expYear,
    bool isDefault = false,
  }) async {
    final body = <String, dynamic>{
      'brand': brand,
      'last4': last4,
      'expMonth': expMonth,
      'expYear': expYear,
      'isDefault': isDefault,
    };

    if (type != null && type.isNotEmpty) {
      body['type'] = type;
    }

    final response =
        await _apiService.post(ApiConstants.paymentMethods, body);
    final List<dynamic> methodsJson = response as List<dynamic>;
    return methodsJson
        .map((json) => json as Map<String, dynamic>)
        .toList();
  }

  Future<List<Map<String, dynamic>>> deletePaymentMethod(String id) async {
    final response =
        await _apiService.delete(ApiConstants.paymentMethodById(id));
    final List<dynamic> methodsJson = response as List<dynamic>;
    return methodsJson
        .map((json) => json as Map<String, dynamic>)
        .toList();
  }

  Future<void> registerNotificationToken(
    String token, {
    String? platform,
  }) async {
    final body = <String, dynamic>{
      'token': token,
    };

    if (platform != null && platform.isNotEmpty) {
      body['platform'] = platform;
    }

    await _apiService.post(
      ApiConstants.registerNotificationToken,
      body,
    );
  }

  // Addresses APIs
  Future<List<AddressModel>> getAddresses() async {
    final response = await _apiService.get(ApiConstants.addresses);
    final List<dynamic> addressesJson = response as List<dynamic>;
    return addressesJson
        .map((json) => AddressModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<List<AddressModel>> addAddress(AddressModel address) async {
    final response = await _apiService.post(
      ApiConstants.addresses,
      {
        'label': address.label,
        'fullName': address.fullName,
        'phone': address.phone,
        'addressLine1': address.addressLine1,
        'addressLine2': address.addressLine2,
        'city': address.city,
        'state': address.state,
        'postalCode': address.postalCode,
        'country': address.country,
        'isDefault': address.isDefault,
      },
    );
    final List<dynamic> addressesJson = response as List<dynamic>;
    return addressesJson
        .map((json) => AddressModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<List<AddressModel>> updateAddress(AddressModel address) async {
    final response = await _apiService.put(
      ApiConstants.addressById(address.id),
      {
        'label': address.label,
        'fullName': address.fullName,
        'phone': address.phone,
        'addressLine1': address.addressLine1,
        'addressLine2': address.addressLine2,
        'city': address.city,
        'state': address.state,
        'postalCode': address.postalCode,
        'country': address.country,
        'isDefault': address.isDefault,
      },
    );
    final List<dynamic> addressesJson = response as List<dynamic>;
    return addressesJson
        .map((json) => AddressModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<List<AddressModel>> deleteAddress(String id) async {
    final response = await _apiService.delete(ApiConstants.addressById(id));
    final List<dynamic> addressesJson = response as List<dynamic>;
    return addressesJson
        .map((json) => AddressModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<List<AddressModel>> setDefaultAddress(String id) async {
    final response =
        await _apiService.put(ApiConstants.defaultAddress(id), {});
    final List<dynamic> addressesJson = response as List<dynamic>;
    return addressesJson
        .map((json) => AddressModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }
}
