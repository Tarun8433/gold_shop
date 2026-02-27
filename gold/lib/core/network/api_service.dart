import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:get/get.dart';

class ApiService extends GetxService {
  final Map<String, String> _headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  void setToken(String token) {
    _headers['Authorization'] = 'Bearer $token';
    print('ApiService: Token set. Headers: $_headers');
  }

  Future<dynamic> post(String url, Map<String, dynamic> body) async {
    try {
      print('ApiService POST: $url');
      print('Headers: $_headers');
      final response = await http.post(
        Uri.parse(url),
        headers: _headers,
        body: jsonEncode(body),
      );
      return _processResponse(response);
    } catch (e) {
      throw Exception('Failed to connect to server: $e');
    }
  }

  Future<dynamic> get(String url) async {
    try {
      print('ApiService GET: $url');
      print('Headers: $_headers');
      final response = await http.get(
        Uri.parse(url),
        headers: _headers,
      );
      return _processResponse(response);
    } catch (e) {
      throw Exception('Failed to connect to server: $e');
    }
  }

  Future<dynamic> put(String url, Map<String, dynamic> body) async {
    try {
      print('ApiService PUT: $url');
      print('Headers: $_headers');
      final response = await http.put(
        Uri.parse(url),
        headers: _headers,
        body: jsonEncode(body),
      );
      return _processResponse(response);
    } catch (e) {
      log("message: $e");
      throw Exception('Failed to connect to server: $e');
    }
  }
  
  Future<dynamic> delete(String url) async {
    try {
      print('ApiService DELETE: $url');
      print('Headers: $_headers');
      final response = await http.delete(
        Uri.parse(url),
        headers: _headers,
      );
      return _processResponse(response);
    } catch (e) {
      throw Exception('Failed to connect to server: $e');
    }
  }

  Future<dynamic> uploadFile(String url, File file, {String fieldName = 'image'}) async {
    try {
      var request = http.MultipartRequest('POST', Uri.parse(url));
      
      // Add headers (excluding Content-Type as MultipartRequest sets it automatically)
      _headers.forEach((key, value) {
        if (key != 'Content-Type') {
          request.headers[key] = value;
        }
      });

      // Add file
      var stream = http.ByteStream(file.openRead());
      var length = await file.length();
      var multipartFile = http.MultipartFile(
        fieldName,
        stream,
        length,
        filename: file.path.split('/').last,
      );
      request.files.add(multipartFile);

      // Send request
      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);
      
      return _processResponse(response);
    } catch (e) {
      throw Exception('Failed to upload file: $e');
    }
  }

  dynamic _processResponse(http.Response response) {
    switch (response.statusCode) {
      case 200:
      case 201:
        return jsonDecode(response.body);
      case 400:
        throw Exception(jsonDecode(response.body)['message'] ?? 'Bad Request');
      case 401:
        throw Exception(jsonDecode(response.body)['message'] ?? 'Unauthorized');
      case 403:
        throw Exception(jsonDecode(response.body)['message'] ?? 'Forbidden');
      case 404:
        throw Exception(jsonDecode(response.body)['message'] ?? 'Not Found');
      case 500:
        final errorBody = jsonDecode(response.body);
        final errorMessage = errorBody['message'] ?? errorBody['error'] ?? 'Internal Server Error';
        throw Exception('Server Error: $errorMessage');
      default:
        throw Exception('Server Error: ${response.statusCode}');
    }
  }
}
