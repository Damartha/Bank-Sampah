import 'package:dio/dio.dart';
import '../Models/model_trash_sold.dart'; // Sesuaikan path model
import '../Service/app_client.dart'; // Sesuaikan path ApiClient

class TrashSoldService {
  // Menggunakan instance static dari ApiClient
  final Dio _dio = ApiClient.dio;

  // -------------------------------------------------------------------------
  // 1. GET MY TRASH SOLD
  // -------------------------------------------------------------------------
Future<List<TrashSoldModel>> getMyTrashSold() async {
    try {
      final response = await _dio.get('/trash_sold/myTrashSold');

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseBody = response.data;

        if (responseBody['success'] == true) {
          var content = responseBody['data'];

          // --- LOGIKA UTAMA PERBAIKAN ---
          
          // KASUS A: Jika datanya berupa LIST (Banyak data)
          if (content is List) {
             return content.map((item) => TrashSoldModel.fromJson(item)).toList();
          } 
          
          // KASUS B: Jika datanya berupa MAP/OBJECT (Cuma 1 data seperti JSON Anda)
          else if (content is Map<String, dynamic>) {
             // Cek apakah ini Pagination (ada key 'data' lagi di dalamnya)
             if (content.containsKey('data') && content['data'] is List) {
                List<dynamic> listData = content['data'];
                return listData.map((item) => TrashSoldModel.fromJson(item)).toList();
             } 
             
             // Jika BUKAN pagination, berarti ini adalah SINGLE TRANSACTION
             // Kita "bungkus" object ini ke dalam List [] agar UI tetap jalan
             return [TrashSoldModel.fromJson(content)];
          }
        }
      }
      return [];
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? 'Gagal memuat data sampah');
    } catch (e) {
      rethrow;
    }
  }

  // -------------------------------------------------------------------------
  // 2. GET LEADERBOARD
  // -------------------------------------------------------------------------
  Future<List<LeaderboardModel>> getLeaderboard() async {
    try {
      final response = await _dio.get('/trash_sold/leaderboard');

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = response.data;
        
        if (data['success'] == true) {
          List<dynamic> listData = data['data'];
          return listData.map((item) => LeaderboardModel.fromJson(item)).toList();
        } else {
          throw Exception(data['message'] ?? 'Gagal memuat leaderboard');
        }
      } else {
        throw Exception('Gagal memuat leaderboard: ${response.statusCode}');
      }
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? 'Terjadi kesalahan koneksi');
    } catch (e) {
      rethrow;
    }
  }
}