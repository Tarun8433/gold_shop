import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:get/get.dart';

class StorageManager extends GetxService {
  static StorageManager get instance => Get.find<StorageManager>();

  late SharedPreferences _prefs;

  // Storage Keys
  static const String _keyUser = 'user_data';
  static const String _keyToken = 'auth_token';
  static const String _keyIsLoggedIn = 'is_logged_in';

  // Initialize SharedPreferences
  Future<StorageManager> init() async {
    _prefs = await SharedPreferences.getInstance();
    return this;
  }

  // Save user data as JSON
  Future<bool> saveUserData(Map<String, dynamic> userData) async {
    try {
      final String userJson = jsonEncode(userData);
      return await _prefs.setString(_keyUser, userJson);
    } catch (e) {
      print('Error saving user data: $e');
      return false;
    }
  }

  // Retrieve user data as Map
  Map<String, dynamic>? getUserData() {
    try {
      final String? userJson = _prefs.getString(_keyUser);
      if (userJson != null) {
        return jsonDecode(userJson) as Map<String, dynamic>;
      }
      return null;
    } catch (e) {
      print('Error retrieving user data: $e');
      return null;
    }
  }

  // Save authentication token
  Future<bool> saveToken(String token) async {
    return await _prefs.setString(_keyToken, token);
  }

  // Retrieve authentication token
  String? getToken() {
    return _prefs.getString(_keyToken);
  }

  // Set login status
  Future<bool> setLoggedIn(bool value) async {
    return await _prefs.setBool(_keyIsLoggedIn, value);
  }

  // Check if user is logged in
  bool isLoggedIn() {
    return _prefs.getBool(_keyIsLoggedIn) ?? false;
  }

  // Clear all stored data (for logout)
  Future<bool> clearAll() async {
    try {
      await _prefs.remove(_keyUser);
      await _prefs.remove(_keyToken);
      await _prefs.remove(_keyIsLoggedIn);
      return true;
    } catch (e) {
      print('Error clearing storage: $e');
      return false;
    }
  }

  // Clear specific key
  Future<bool> remove(String key) async {
    return await _prefs.remove(key);
  }

  // Save string value
  Future<bool> saveString(String key, String value) async {
    return await _prefs.setString(key, value);
  }

  // Get string value
  String? getString(String key) {
    return _prefs.getString(key);
  }

  // Save boolean value
  Future<bool> saveBool(String key, bool value) async {
    return await _prefs.setBool(key, value);
  }

  // Get boolean value
  bool? getBool(String key) {
    return _prefs.getBool(key);
  }

  // Save integer value
  Future<bool> saveInt(String key, int value) async {
    return await _prefs.setInt(key, value);
  }

  // Get integer value
  int? getInt(String key) {
    return _prefs.getInt(key);
  }

  // Save double value
  Future<bool> saveDouble(String key, double value) async {
    return await _prefs.setDouble(key, value);
  }

  // Get double value
  double? getDouble(String key) {
    return _prefs.getDouble(key);
  }

  // Check if key exists
  bool containsKey(String key) {
    return _prefs.containsKey(key);
  }
}
