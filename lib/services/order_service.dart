import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ⚠️ Sesuaikan path import ini jika Anda menggunakan nama file yang berbeda
import '../models/order_model.dart'; 
import 'api_client.dart'; 

class OrderService {
  // Menggunakan getter Dio dari ApiClient yang sudah disiapkan
  final Dio _dio = ApiClient.dio;

  // Helper untuk memuat token dari SharedPreferences dan memperbarui ApiClient
  Future<void> _loadTokenAndInit() async {
    final prefs = await SharedPreferences.getInstance();
    final savedToken = prefs.getString("token");

    if (savedToken != null && savedToken.isNotEmpty) {
      ApiClient.token = savedToken;
      // Inisialisasi ulang Dio agar header Authorization diperbarui
      ApiClient.init(); 
    } else {
      print("Token tidak ditemukan. Melanjutkan tanpa otorisasi header.");
      // Tetap panggil init jika Dio belum diinisialisasi
      ApiClient.init(); 
    }
  }

  // 1. GET /call_service/daurulang (Ambil semua order)
  // Endpoint ini sekarang menyediakan data user yang bersarang.
  Future<List<OrderModel>> getAllRecycleOrders() async {
    try {
      await _loadTokenAndInit();

      const endpoint = "call_service/daurulang";
      final response = await _dio.get(
        endpoint,
        options: Options(validateStatus: (status) => status! < 500),
      );

      if (response.statusCode == 200) {
        // Asumsi respons Postman Anda memiliki key 'data' yang berisi List
        final List data = response.data['data']; 
        
        // 1. Parsing semua data
        final List<OrderModel> allRequests = 
            data.map((json) => OrderModel.fromJson(json)).toList();
        
        // 2. 🎯 FILTER: Hanya kembalikan yang statusnya 'pending'
        return allRequests
            .where((order) => order.status.toLowerCase() == 'pending')
            .toList();

      } else {
        throw Exception("Gagal memuat data permintaan. Status: ${response.statusCode}. Pesan: ${response.data['message'] ?? 'Error Server'}");
      }
    } on DioException catch (e) {
      throw Exception("Kesalahan jaringan: ${e.message}");
    } catch (e) {
      throw Exception("Terjadi kesalahan umum: $e");
    }
  }

  // 2. PUT /call_service/confirm/{id} (Konfirmasi Order)
  // Menggunakan data: {"status": "confirmed"}
  Future<bool> confirmOrder({required int orderId}) async {
    try {
      await _loadTokenAndInit();

      final endpoint = "call_service/confirm/$orderId";
      final response = await _dio.put(
        endpoint,
        data: {
          "status": "confirmed", // Body sesuai API
        },
        options: Options(validateStatus: (status) => status! < 500),
      );

      print("✅ RESPONSE $endpoint: ${response.data}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        return true;
      } else {
        // Melempar DioException untuk ditangani di Provider
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
          error: response.data['message'] ?? "Konfirmasi Gagal. Status Code: ${response.statusCode}",
        );
      }
    } on DioException catch (e) {
      print("❌ DIO ERROR CONFIRM Order: ${e.message}");
      throw Exception("Gagal mengkonfirmasi order: ${e.message}");
    } catch (e) {
      print("❌ ERROR CONFIRM Order: $e");
      throw Exception("Terjadi kesalahan umum saat konfirmasi: $e");
    }
  }

  Future<List<OrderModel>> getTakeTrashRequests() async {
    try {
      // await _loadToken(); // Panggil jika otentikasi diperlukan

      const endpoint = "call_service/angkutsampah";
      
      final response = await _dio.get(
        endpoint,
        options: Options(validateStatus: (status) => status! < 500),
      );

      if (response.statusCode == 200) {
        // Asumsi respons Postman Anda memiliki key 'data' yang berisi List
        final List data = response.data['data']; 
        
        // 1. Parsing semua data
        final List<OrderModel> allRequests = 
            data.map((json) => OrderModel.fromJson(json)).toList();
        
        // 2. 🎯 FILTER: Hanya kembalikan yang statusnya 'pending'
        return allRequests
            .where((order) => order.status.toLowerCase() == 'pending')
            .toList();

      } else {
        throw Exception("Gagal memuat data permintaan. Status: ${response.statusCode}. Pesan: ${response.data['message'] ?? 'Error Server'}");
      }
    } on DioException catch (e) {
      throw Exception("Kesalahan jaringan: ${e.message}");
    } catch (e) {
      throw Exception("Terjadi kesalahan umum: $e");
    }
}
}