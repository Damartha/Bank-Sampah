// file: lib/services/trash_service.dart

import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/trash_model.dart';
import 'api_client.dart';

class TrashService {
  final Dio _dio = ApiClient.dio;

  // Helper untuk memuat token
  Future<void> _loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    final savedToken = prefs.getString("token");

    if (savedToken != null && savedToken.isNotEmpty) {
      ApiClient.token = savedToken;
      ApiClient.init();
    } else {
      throw Exception("Token tidak ditemukan. Mohon login ulang.");
    }
  }
  
  // ➡️ IMPLEMENTASI: Fungsi Asinkron untuk mendapatkan ID Petugas
  // Fungsi ini membaca ID petugas dari storage lokal (SharedPreferences)
  Future<int?> _getOfficerId() async {
    final prefs = await SharedPreferences.getInstance();
    // Membaca ID yang disimpan oleh AuthService dengan key 'officer_id'
    final int? officerId = prefs.getInt('officer_id'); 
    
    return officerId;
  }

  // 1. GET /trash_sold/get 
  Future<List<TrashModel>> getAllTrashSold() async {
    try {
      await _loadToken();
      const endpoint = "trash_sold/get"; 

      final response = await _dio.get(
        endpoint,
        options: Options(validateStatus: (status) => status! < 500), 
      );

      print("RAW RESPONSE TRASH: ${response.data}");

      if (response.statusCode != 200) {
          throw DioException(
           requestOptions: response.requestOptions,
           response: response,
           type: DioExceptionType.badResponse,
           error: "Gagal memuat data. Status Code: ${response.statusCode}",
         );
      }

      if (response.data == null || response.data["data"] == null || response.data["data"] is! List) {
        throw Exception("Struktur data API tidak valid.");
      }

      List list = response.data["data"];

      return list
          .map((item) => TrashModel.fromJson(item))
          .toList();
    } on DioException catch (e) {
      print("❌ DIO ERROR GET TRASH: $e");
      throw Exception("Gagal memuat data sampah: ${e.message}");
    } catch (e) {
      print("❌ ERROR GET TRASH: $e");
      throw Exception("Gagal memuat data sampah: $e");
    }
  }

Future<Map<String, dynamic>> createTrashSold({
    required String trashType,
    required int weight, // 🎯 Sudah INT
    required String email,
  }) async {
    try {
      await _loadToken();

      // ➡️ Mendapatkan ID petugas dari SharedPreferences
      final int? officerId = await _getOfficerId();

      if (officerId == null) {
        throw Exception("ID Petugas tidak ditemukan. Mohon login ulang.");
      }

      // Validasi: Berat harus lebih dari 0
      if (weight <= 0) {
        throw Exception("Berat sampah tidak valid. Berat harus lebih dari 0.");
      }

      const endpoint = "trash_sold/store";

      final data = {
        "trash_type": trashType,
        "weight": weight, // Dikirim sebagai INTEGER
        "email": email,
        "officer": officerId, // Menambahkan officer_id ke payload
      };

      final response = await _dio.post(
        endpoint,
        data: data,
        options: Options(validateStatus: (status) => status! < 500),
      );

      print("✅ RESPONSE $endpoint: ${response.data}");

      if (response.statusCode == 201 || response.statusCode == 200) {
        return response.data;
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
          error:
              "Unggah Gagal. Status Code: ${response.statusCode}. Pesan: ${response.data['message'] ?? 'Error Server'}",
        );
      }
    } on DioException catch (e) {
      print("❌ DIO ERROR CREATE TRASH: ${e.message}");
      throw Exception("Gagal mengunggah data sampah: ${e.message}");
    } catch (e) {
      print("❌ ERROR CREATE TRASH: $e");
      throw Exception("Terjadi kesalahan umum: $e");
    }
  }

  Future<List<TrashModel>> getTrashSoldByUserId(int userId) async {
    final allTrash = await getAllTrashSold(); // Memuat SEMUA data

    // Filter data yang userId-nya cocok
    return allTrash.where((trash) => trash.userId == userId).toList();
  }
}