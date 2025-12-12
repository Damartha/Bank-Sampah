// file: lib/services/auth_service.dart

import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart'; // Import ini dibutuhkan
import '../models/user_model.dart';
import 'api_client.dart';

class AuthService {
  final Dio _dio = ApiClient.dio;

  Future<UserModel> login(String email, String password) async {
    try {
      final response = await _dio.post(
        "login",
        data: {
          "email": email,
          "password": password,
        },
      );

      final data = response.data['data'];
      if (data == null) throw Exception("Response kosong");

      final userData = data['user'];
      final token = data['token'];
      final userId = userData['id']; // Ambil ID pengguna

      // 🔥 SET TOKEN DAN SIMPAN DI SHARED PREFERENCES
      ApiClient.token = token;
      
      final prefs = await SharedPreferences.getInstance();
      
      // ➡️ 1. SIMPAN TOKEN (Wajib untuk _loadToken)
      await prefs.setString('token', token); 
      
      // ➡️ 2. SIMPAN ID PENGGUNA SEBAGAI OFFICER ID (Wajib untuk _getOfficerId)
      await prefs.setInt('officer_id', userId); 

      return UserModel.fromJson({
        "id": userId,
        "name": userData['name'],
        "email": userData['email'],
        "profile_picture": userData['profile_picture'],
        "phone_number": userData['phone_number'],
        "role": userData['role'],
        "token": token,
      });

    } catch (e) {
      throw Exception("Login gagal: $e");
    }
  }
}