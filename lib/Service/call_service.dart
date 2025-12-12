import 'package:dio/dio.dart';
import 'package:flutter/material.dart'; // Import untuk debugPrint
import 'package:bank_sampah/Service/app_client.dart';
import '../Models/model_call_service.dart';

class CallServiceApi {
  // Menggunakan instance Dio dari ApiClient yang sudah kita setup
  final Dio _dio = ApiClient.dio;

  Future<CallServiceModel?> createCallService({
    required String type,           // BARU: Tipe layanan (angkutsampah/daurulang)
    required String takeLocation,
    required String additionalNote,
    required int userId,
  }) async {
    try {
      debugPrint("🚀 Mengirim Request Call Service...");
      debugPrint("Type: $type, Loc: $takeLocation, User: $userId");

      final response = await _dio.post(
        "/call_service/store", // Pastikan endpoint ini sesuai dengan backend Anda
        data: {
          "type": type,                     // BARU: Kirim tipe ke backend
          "take_location": takeLocation,
          "additional_note": additionalNote,
          "user_id": userId,
        },
      );

      // Cek Status 200 (OK) atau 201 (Created)
      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = response.data;
        
        // Pastikan response sukses dan ada datanya
        if (responseData['success'] == true && responseData['data'] != null) {
           debugPrint("✅ Berhasil membuat service!");
           return CallServiceModel.fromJson(responseData['data']);
        }
      }
      
      return null;

    } on DioException catch (e) {
      // LOG ERROR LENGKAP (Agar mudah debugging)
      debugPrint("🔴 ERROR STATUS: ${e.response?.statusCode}");
      debugPrint("🔴 ERROR BODY: ${e.response?.data}");
      
      // Opsional: Anda bisa melempar exception jika ingin menampilkan Snackbar di UI
      // throw Exception(e.response?.data['message'] ?? "Gagal request service");
      return null;
      
    } catch (e) {
      debugPrint("❌ Error create service general: $e");
      return null;
    }
  }
}