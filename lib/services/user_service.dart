import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../services/api_client.dart';

class UserService {
  final Dio _dio = ApiClient.dio;

  // =====================================================
  // PASTIKAN TOKEN TERSETTING (PAKAI YANG DISIMPAN DI LOCAL)
  // =====================================================
  Future<void> _ensureToken() async {
    if (ApiClient.token != null && ApiClient.token!.isNotEmpty) return;

    final prefs = await SharedPreferences.getInstance();
    final savedToken = prefs.getString("token");

    if (savedToken == null || savedToken.isEmpty) {
      throw Exception("Token tidak ditemukan. Silakan login ulang.");
    }

    ApiClient.token = savedToken;
    ApiClient.init();
  }

  // =====================================================
  // GET PROFILE
  // =====================================================
  Future<UserModel> getProfile() async {
    try {
      await _ensureToken();

      final response = await _dio.get(
        "user/profile",
        options: Options(validateStatus: (_) => true),
      );

      print("RAW PROFILE RESPONSE → ${response.data}");

      final data = response.data["data"];
      if (data == null || data is! Map) {
        throw Exception("Format respon tidak valid: ${response.data}");
      }

      return UserModel.fromJson(Map<String, dynamic>.from(data));
    } catch (e) {
      print("❌ ERROR PROFILE: $e");
      throw Exception("Gagal memuat profil: $e");
    }
  }

  // =====================================================
  // GET SEMUA MASYARAKAT
  // =====================================================
  Future<List<UserModel>> getMasyarakat() async {
    try {
      await _ensureToken();

      final response = await _dio.get(
        "user/getMasyarakat",
        options: Options(validateStatus: (_) => true),
      );

      print("RAW MASYARAKAT RESPONSE → ${response.data}");
      
      // Cek status code, pastikan 200 OK (jika API Anda tidak selalu mengembalikan 200)
      if (response.statusCode != 200) {
           throw Exception("Gagal memuat data masyarakat. Status: ${response.statusCode}");
      }


      final data = response.data["data"];

      if (data == null) {
        // Jika API mengembalikan 200 OK tapi data null, kembalikan list kosong
        return []; 
      }

      List<dynamic> rawList = [];

      // ✨ Jika data berupa LIST
      if (data is List) {
        rawList = data;
      } 
      // ✨ Jika data hanya 1 OBJECT, bungkus dalam List
      else if (data is Map) {
        rawList = [data];
      } else {
        throw Exception("Format data tidak dikenali: $data");
      }

      // Mapping List<dynamic> ke List<UserModel>
      return rawList
          .map((e) => UserModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();

    } catch (e) {
      print("❌ ERROR GET MASYARAKAT: $e");
      // Mengambil pesan error yang lebih bersih jika tersedia
      final errorMessage = e.toString().replaceFirst("Exception: ", "");
      throw Exception("Gagal memuat data masyarakat: $errorMessage");
    }
}

  // =====================================================
  // GET DETAIL MASYARAKAT (FIXED)
  // =====================================================
  Future<UserModel> getDetailMasyarakat(int userId) async {
    try {
      await _ensureToken();

      // Endpoint API yang diasumsikan: user/detail/{userId}
      final response = await _dio.get(
        "user/show/$userId",
        options: Options(validateStatus: (_) => true),
      );

      print("DETAIL RESPONSE → ${response.data}");

      if (response.statusCode != 200) {
        throw Exception("Server mengembalikan status ${response.statusCode}");
      }

      final data = response.data["data"];

      if (data == null || data is! Map) {
        throw Exception("Format detail tidak valid: ${response.data}");
      }

      return UserModel.fromJson(Map<String, dynamic>.from(data));
    } catch (e) {
      print("❌ ERROR DETAIL MASYARAKAT: $e");
      throw Exception("Gagal memuat detail masyarakat: $e");
    }
  }

  Future<List<UserModel>> getLeaderboardPoin() async {
    try {
      await _ensureToken();

      final response = await _dio.get(
        "user/getMasyarakat", 
        options: Options(validateStatus: (_) => true),
      );

      print("RAW LEADERBOARD RESPONSE → ${response.data}");

      if (response.statusCode != 200) {
        throw Exception("Server mengembalikan status ${response.statusCode}. Pesan: ${response.data['message'] ?? 'Error Server'}");
      }

      final data = response.data["data"];

      if (data == null || data is! List) {
        throw Exception("Format data leaderboard tidak valid (diharapkan List).");
      }

      // 1. Memetakan List<Map> menjadi List<UserModel>
      List<UserModel> users = data
          .map((e) => UserModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();

      // 🎯 REVISI KRUSIAL: Menyortir data berdasarkan poin secara menurun
      // Asumsi: Properti 'point' di UserModel adalah num/int.
      users.sort((a, b) {
        // Menggunakan ?? 0 untuk menangani poin yang mungkin null/kosong dengan aman
        final int pointA = (a.point ?? 0).toInt();
        final int pointB = (b.point ?? 0).toInt();
        
        // Urutan menurun (b ke a)
        return pointB.compareTo(pointA); 
      });

      return users;
        
    } catch (e) {
      print("❌ ERROR GET LEADERBOARD: $e");
      // Mengganti exception agar lebih bersih di UI
      throw Exception("Gagal memuat data poin nasabah: ${e.toString().replaceFirst("Exception: ", "")}");
    }
}
}