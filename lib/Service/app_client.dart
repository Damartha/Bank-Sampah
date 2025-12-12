import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class ApiClient {
  static late SharedPreferences _prefs;
  static String? _token; // simpan token di memori

  // ==================== DIO INSTANCE ====================
  static final Dio dio = Dio(
    BaseOptions(
      baseUrl: 'https://apibumdespereankauh.ikya.my.id/api',
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      validateStatus: (status) {
        return status != null && status < 500;
      },
    ),
  );

  // ==================== INIT API CLIENT ====================
  static Future<void> init([String? token]) async {
    _prefs = await SharedPreferences.getInstance();
    _token = token ?? _prefs.getString('auth_token'); // ambil token lama jika ada

    dio.interceptors.clear(); // pastikan tidak dobel interceptor
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Tambahkan token kalau ada
          if (_token != null && _token!.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $_token';
          }
          return handler.next(options);
        },
        onResponse: (response, handler) {
          // Parse jika response berupa string JSON
          if (response.data is String) {
            final dataStr = (response.data as String).trim();
            if (dataStr.startsWith('{') || dataStr.startsWith('[')) {
              try {
                response.data = jsonDecode(dataStr);
              } catch (_) {}
            }
          }
          return handler.next(response);
        },
        onError: (error, handler) => handler.next(error),
      ),
    );
  }

  // ==================== TOKEN STORAGE ====================
  static Future<void> saveToken(String token) async {
    _token = token;
    await _prefs.setString('auth_token', token);
  }

  static String? getToken() => _token;

  static Future<void> deleteToken() async {
    _token = null;
    await _prefs.remove('auth_token');
  }
}
