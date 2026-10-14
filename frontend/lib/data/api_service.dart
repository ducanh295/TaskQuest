import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

// tat ca ham la static => goi truc tiep ApiService.login() ko can tao instance
class ApiService {
  // 10.0.2.2: dia chi dac biet cua Android Emulator, tro ve may that (localhost)
  static const String baseUrl = 'http://10.0.2.2:5000/api';

  static final Dio _dio = Dio(BaseOptions(
    baseUrl: baseUrl,
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
    headers: {'Content-Type': 'application/json'},
  ));

  // === TOKEN ===
  // luu token vao SharedPreferences (bo nho dien thoai), tat app van con

  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('jwt_token', token);
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('jwt_token');
  }

  static Future<void> removeToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('jwt_token');
  }

  // gan token vao header, format: "Authorization: Bearer eyJhbGci..."
  static Future<Options> _authHeader() async {
    final token = await getToken();
    return Options(headers: {'Authorization': 'Bearer $token'});
  }

  // === AUTH API (ko can token) ===

  static Future<Response> register(String email, String password, String username) async {
    return await _dio.post('/auth/register', data: {
      'email': email,
      'password': password,
      'username': username,
    });
  }

  static Future<Response> login(String identifier, String password) async {
    return await _dio.post('/auth/login', data: {
      'identifier': identifier,
      'password': password,
    });
  }

  static Future<Response> verifyEmail(String email, String code) async {
    return await _dio.post('/auth/verify', data: {
      'email': email,
      'code': code,
    });
  }

  static Future<Response> resendVerification(String email) async {
    return await _dio.post('/auth/resend-verification', data: {'email': email});
  }

  static Future<Response> forgotPassword(String email) async {
    return await _dio.post('/auth/forgot-password', data: {'email': email});
  }

  static Future<Response> resetPassword(String email, String code, String newPassword) async {
    return await _dio.post('/auth/reset-password', data: {
      'email': email,
      'code': code,
      'newPassword': newPassword,
    });
  }

  // === USER API (can token, ko co se bi 401) ===

  static Future<Response> getProfile() async {
    return await _dio.get('/users/me', options: await _authHeader());
  }

  static Future<Response> updateProfile(Map<String, dynamic> data) async {
    return await _dio.put('/users/me', data: data, options: await _authHeader());
  }

  static Future<Response> changePassword(String currentPassword, String newPassword) async {
    return await _dio.put('/users/change-password', data: {
      'currentPassword': currentPassword,
      'newPassword': newPassword,
    }, options: await _authHeader());
  }

  // === QUEST API ===

  static Future<Response> getQuests() async {
    return await _dio.get('/quests', options: await _authHeader());
  }

  static Future<Response> createQuest(Map<String, dynamic> questData) async {
    return await _dio.post('/quests', data: questData, options: await _authHeader());
  }

  static Future<Response> updateQuest(String id, Map<String, dynamic> data) async {
    return await _dio.put('/quests/$id', data: data, options: await _authHeader());
  }

  static Future<Response> deleteQuest(String id) async {
    return await _dio.delete('/quests/$id', options: await _authHeader());
  }

  static Future<Response> completeQuest(String id) async {
    return await _dio.post('/quests/$id/complete', options: await _authHeader());
  }

  // === SHOP API ===

  static Future<Response> getShopItems() async {
    return await _dio.get('/shop/items', options: await _authHeader());
  }

  static Future<Response> buyItem(String itemId) async {
    return await _dio.post('/shop/buy/$itemId', options: await _authHeader());
  }

  static Future<Response> useItem(String itemId) async {
    return await _dio.post('/shop/use/$itemId', options: await _authHeader());
  }

  static Future<Response> getInventory() async {
    return await _dio.get('/shop/inventory', options: await _authHeader());
  }
}
