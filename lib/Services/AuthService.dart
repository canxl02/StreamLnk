// lib/Services/AuthService.dart
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthService {
  final Dio _dio = Dio();
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  final String baseUrl = "http://10.1.192.180:3000"; // Backend IP

  /// Login
  Future<Map<String, dynamic>> login(String username, String password) async {
    try {
      final response = await _dio.post(
        "$baseUrl/login",
        data: {"username": username, "password": password},
        options: Options(headers: {"Content-Type": "application/json"}),
      );

      print("Login response: ${response.data}"); // Debug için

      final token = response.data['token'];
      final userId = response.data['userId'].toString(); // kesin string

      // Secure Storage'a kaydet
      await _storage.write(key: "token", value: token);
      await _storage.write(key: "userId", value: userId);

      return {"success": true, "token": token, "userId": userId};
    } on DioException catch (e) {
      final message = e.response?.data['message'] ?? e.message;
      return {"success": false, "message": message};
    }
  }

  /// Register
  Future<Map<String, dynamic>> register(String username, String password) async {
    try {
      final response = await _dio.post(
        "$baseUrl/register",
        data: {"username": username, "password": password},
        options: Options(headers: {"Content-Type": "application/json"}),
      );

      print("Register response: ${response.data}"); // Debug için

      final token = response.data['token'];
      final userId = response.data['userId'].toString(); // kesin string

      // Secure Storage'a kaydet
      await _storage.write(key: "token", value: token);
      await _storage.write(key: "userId", value: userId);

      return {"success": true, "token": token, "userId": userId};
    } on DioException catch (e) {
      final message = e.response?.data['message'] ?? e.message;
      return {"success": false, "message": message};
    }
  }

  /// Logout
  Future<void> logout() async {
    await _storage.delete(key: "token");
    await _storage.delete(key: "userId");
  }

  /// Token & UserId getir
  Future<String?> getToken() async => await _storage.read(key: "token");
  Future<String?> getUserId() async => await _storage.read(key: "userId");
}
