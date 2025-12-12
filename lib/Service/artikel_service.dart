import 'package:dio/dio.dart';
import '../Models/model_artikel.dart';
import '../Service/app_client.dart'; // Sesuaikan path ApiClient kamu

class ArticleService {
  final Dio _dio = ApiClient.dio;

  // -------------------------------------------------------------------------
  // 1. GET ALL ARTICLES (Menangani Pagination)
  // -------------------------------------------------------------------------
  Future<List<ArticleModel>> getAllArticles() async {
    try {
      // Endpoint sesuai Postman Image 2
      final response = await _dio.get('/article/get');

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseBody = response.data;

        if (responseBody['success'] == true) {
          // ⚠️ PERHATIKAN INI (Solusi Error Screenshot 3):
          // Structure JSON kamu:
          // {
          //    "data": {            <-- Ini Map (Pagination Info)
          //        "current_page": 1,
          //        "data": [ ... ]  <-- Ini List Artikel yang asli
          //    }
          // }
          
          var content = responseBody['data'];
          List<dynamic> listData = [];

          if (content is Map<String, dynamic> && content.containsKey('data')) {
            // Jika formatnya Pagination, ambil list di dalam key 'data'
            listData = content['data'];
          } else if (content is List) {
            // Jaga-jaga jika format API berubah jadi list langsung
            listData = content;
          }

          return listData.map((item) => ArticleModel.fromJson(item)).toList();
        }
      }
      return [];
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? 'Gagal memuat artikel');
    } catch (e) {
      rethrow;
    }
  }

  // -------------------------------------------------------------------------
  // 2. GET DETAIL ARTICLE
  // -------------------------------------------------------------------------
  Future<ArticleModel> getDetailArticle(int id) async {
    try {
      // Endpoint sesuai Postman Image 1
      final response = await _dio.get('/article/detail/$id');

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseBody = response.data;

        if (responseBody['success'] == true) {
          // Untuk Detail, datanya langsung Object, bukan List
          return ArticleModel.fromJson(responseBody['data']);
        } else {
          throw Exception(responseBody['message']);
        }
      } else {
        throw Exception("Gagal mengambil detail artikel");
      }
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? 'Terjadi kesalahan');
    } catch (e) {
      rethrow;
    }
  }
}