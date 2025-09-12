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

      final token = response.data['token'];
      final userId = response.data['userId'].toString();
      final uname = response.data['username'];

      // Secure Storage'a kaydet
      await _storage.write(key: "token", value: token);
      await _storage.write(key: "userId", value: userId);
      await _storage.write(key: "username", value: uname);

      return {"success": true, "token": token, "userId": userId, "username": uname};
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

      final token = response.data['token'];
      final userId = response.data['userId'].toString();
      final uname = response.data['username'];

      // Secure Storage'a kaydet
      await _storage.write(key: "token", value: token);
      await _storage.write(key: "userId", value: userId);
      await _storage.write(key: "username", value: uname);

      return {"success": true, "token": token, "userId": userId, "username": uname};
    } on DioException catch (e) {
      final message = e.response?.data['message'] ?? e.message;
      return {"success": false, "message": message};
    }
  }

  /// Update profile
  // AuthService.dart dosyasında, updateProfile metodunu güncelleyin
Future<Map<String, dynamic>> updateProfile({String? username, String? password}) async {
  try {
    final token = await getToken();
    final response = await _dio.put(
      "$baseUrl/updateProfile",
      data: {
        if (username != null) "username": username,
        if (password != null) "password": password,
      },
      options: Options(headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token"
      }),
    );

    // Yanıtın türünü kontrol edin
    // Eğer yanıt bir Map<String, dynamic> ise normal şekilde erişin
    if (response.data is Map<String, dynamic>) {
      return {"success": true, "message": response.data['message']};
    } 
    // Eğer yanıt beklenmedik bir şekilde string ise
    else if (response.data is String) {
      return {"success": true, "message": response.data};
    }
    // Diğer tüm durumlar için varsayılan bir mesaj dönün
    else {
      return {"success": true, "message": "Profile updated successfully"};
    }

  } on DioException catch (e) {
    // Hata yanıtının türünü kontrol edin
    final message = e.response?.data is Map<String, dynamic>
        ? e.response?.data['message']
        : e.response?.data is String
            ? e.response?.data
            : e.message;
    return {"success": false, "message": message ?? "An unknown error occurred"};
  }
}

// AuthService.dart dosyasına ekleyin
Future<void> setUsername(String username) async {
  await _storage.write(key: "username", value: username);
}
  /// Logout
  Future<void> logout() async {
    await _storage.delete(key: "token");
    await _storage.delete(key: "userId");
    await _storage.delete(key: "username");

  }
  /// Get current user
Future<Map<String, dynamic>> getCurrentUser() async {
  try {
    final token = await getToken();
    final response = await _dio.get(
      "$baseUrl/me",
      options: Options(headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      }),
    );
    return response.data;
  } on DioException catch (e) {
    final message = e.response?.data['message'] ?? e.message;
    return {"error": true, "message": message};
  }
}


  /// Token & UserId & Username getir
  Future<String?> getToken() async => await _storage.read(key: "token");
  Future<String?> getUserId() async => await _storage.read(key: "userId");
  Future<String?> getUsername() async => await _storage.read(key: "username");
}
