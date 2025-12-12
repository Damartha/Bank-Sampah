import 'package:bank_sampah/Service/app_client.dart';
import 'package:bank_sampah/Models/model_member.dart';
import 'package:bank_sampah/Models/model_payment.dart';
import 'package:dio/dio.dart';

class MembershipService {
  final Dio _dio = ApiClient.dio;

  /// ============================
  /// CREATE MEMBERSHIP
  /// ============================
  Future<Membership?> createMembership(String paket) async {
    try {
      final response = await _dio.post('/membership/store', data: {'type': paket});

      if (response.statusCode == 200 && response.data is Map<String, dynamic>) {
        final data = response.data['data'];

        if (data != null && data is List && data.isNotEmpty) {
          final membershipJson = data[0] as Map<String, dynamic>;
          return Membership.fromJson(membershipJson);
        }
      }
      return null;
    } catch (e) {
      print('Error createMembership: $e');
      return null;
    }
  }

  /// ============================
  /// GET USER MEMBERSHIP
  /// ============================
  Future<Membership?> getMembership() async {
    try {
      final response = await _dio.get('/get');

      if (response.statusCode == 200 && response.data is Map<String, dynamic>) {
        final data = response.data['data'];

        if (data != null && data is List && data.isNotEmpty) {
          final membershipJson = data[0] as Map<String, dynamic>;
          return Membership.fromJson(membershipJson);
        }
      }
      return null;
    } catch (e) {
      print('Error getMembership: $e');
      return null;
    }
  }

  /// ============================
  /// CREATE PAYMENT MEMBERSHIP
  /// ============================
  Future<Payment?> createPayment(int membershipId) async {
    try {
      // Pastikan path ini benar (coba hapus /api jika base url sudah ada /api)
      print("Mengirim request ke: /payment/membership/$membershipId"); 
      
      final response = await _dio.post('/payment/membership/$membershipId');

      // 1. Print response lengkap untuk debugging
      print("Status Code: ${response.statusCode}");
      print("Response Data: ${response.data}");

      if (response.statusCode == 200 && response.data != null) {
        // Cek struktur JSON dari Postman: {"payment_url": "..."}
        // Pastikan Model Payment kamu bisa menerima map langsung ini
        return Payment.fromJson(response.data); 
      } else {
        print('Gagal memanggil API payment: ${response.statusCode}');
        return null;
      }
    } on DioException catch (e) {
      // 2. Print error Dio yang lebih detail (penting!)
      print('Dio Error: ${e.response?.statusCode} - ${e.response?.statusMessage}');
      print('Dio Response Data: ${e.response?.data}');
      return null;
    } catch (e) {
      print('General Error createPayment: $e');
      return null;
    }
  }
}
