import 'dart:io'; // WAJIB ADA untuk File upload
import 'package:bank_sampah/Service/app_client.dart';
import 'package:dio/dio.dart';
import 'package:bank_sampah/Models/model_user.dart';
import 'package:flutter/foundation.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  // Key untuk menyimpan data user di lokal
  static const String _userCacheKey = 'cached_user_profile';

  /// ---------------------------
  /// HELPER: SIMPAN DATA USER LOKAL
  /// ---------------------------
  Future<void> _saveUserToLocal(Map<String, dynamic> json) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_userCacheKey, jsonEncode(json));
    } catch (e) {
      debugPrint("Gagal menyimpan cache user: $e");
    }
  }

  /// ---------------------------
  /// HELPER: AMBIL DATA USER LOKAL
  /// ---------------------------
  Future<UserModel?> _getUserFromLocal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? jsonString = prefs.getString(_userCacheKey);
      if (jsonString != null) {
        return UserModel.fromJson(jsonDecode(jsonString));
      }
    } catch (e) {
      debugPrint("Gagal memuat cache user: $e");
    }
    return null;
  }

  /// ---------------------------
  /// 1. REGISTER USER
  /// ---------------------------
  Future<void> register(
      String name,
      String email,
      String password,
      String timezone,
      String phoneNumber,
      ) async {
    try {
      final response = await ApiClient.dio.post(
        '/register',
        data: {
          'name': name,
          'email': email,
          'password': password,
        },
        options: Options(
          headers: {Headers.contentTypeHeader: Headers.jsonContentType},
          validateStatus: (status) => status! < 600,
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 201) return;
      
      final responseData = response.data;
      if (response.statusCode == 500) {
        final errorData = responseData?['data']?.toString().toLowerCase() ?? '';
        if (errorData.contains('duplicate') && errorData.contains('email')) {
          throw Exception('Email $email sudah terdaftar. Gunakan email lain atau silakan login.');
        }
        final serverMessage = responseData?['message']?.toString() ?? '';
        if (serverMessage.isNotEmpty && serverMessage.toLowerCase() != 'registration failed') {
          throw Exception(serverMessage);
        }
        throw Exception('Pendaftaran gagal. Silakan coba lagi nanti.');
      }
      
      if (response.statusCode == 422 || response.statusCode == 400) {
        final msg = responseData?['message']?.toString() ?? responseData?['data']?.toString() ?? 'Data tidak valid.';
        throw Exception(msg);
      }

      throw Exception(
        responseData?['message']?.toString() ?? 'Registrasi gagal. Status: ${response.statusCode}.',
      );
    } on DioException catch (e) {
      if (e.response != null && e.response!.data != null && e.response!.data is Map) {
        final statusCode = e.response!.statusCode;
        final responseData = e.response!.data as Map<String, dynamic>;
        
        if (statusCode == 500) {
          final errorData = responseData['data']?.toString().toLowerCase() ?? '';
          if (errorData.contains('duplicate') && errorData.contains('email')) {
            throw Exception('Email sudah terdaftar. Gunakan email lain atau silakan login.');
          }
        }
        throw Exception(responseData['message'] ?? 'Terjadi kesalahan pada server.');
      }
      if (e.type == DioExceptionType.connectionTimeout || e.type == DioExceptionType.receiveTimeout) {
        throw Exception('Koneksi timeout. Periksa jaringan Anda.');
      } else if (e.type == DioExceptionType.connectionError) {
        throw Exception('Tidak ada koneksi internet. Periksa jaringan Anda.');
      }
      throw Exception('Koneksi gagal. Coba lagi nanti.');
    } catch (e) {
      if (e is Exception) rethrow; 
      throw Exception('Terjadi kesalahan tidak terduga pada registrasi: ${e.runtimeType}.');
    }
  }

  /// ---------------------------
  /// 2. LOGIN USER
  /// ---------------------------
  Future<UserModel> login(String email, String password) async {
    try {
      final response = await ApiClient.dio.post(
        '/login',
        data: {
          'email': email,
          'password': password,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (response.data == null || !(response.data is Map)) {
           throw Exception('Respon API Login tidak valid atau kosong.');
        }
        final responseData = response.data as Map<String, dynamic>;
        
        if (!responseData.containsKey('data') || responseData['data'] == null || !(responseData['data'] is Map)) {
             throw Exception('Data (kunci "data") hilang dari respons login.');
        }
        
        final dataContainer = responseData['data'] as Map<String, dynamic>;
        
        final token = dataContainer['token']; 
        
        if (token == null || (token is String && token.isEmpty)) {
          throw Exception('Token tidak ditemukan dalam response. Cek struktur data.token.');
        }

        if (!dataContainer.containsKey('user') || dataContainer['user'] == null || !(dataContainer['user'] is Map)) {
            throw Exception('Data pengguna (kunci "user") hilang dari respons login.');
        }
        
        final userDataMap = dataContainer['user'] as Map<String, dynamic>;

        final tokenString = token.toString();
        await ApiClient.init(tokenString); 
        await ApiClient.saveToken(tokenString); 
        
        // Simpan data user ke lokal saat Login berhasil untuk fallback
        await _saveUserToLocal(userDataMap);

        return UserModel.fromJson(userDataMap);
        
      } 

      final errorMessage = (response.data is Map) 
          ? response.data['message']?.toString() ?? 'Login gagal. Status: ${response.statusCode}'
          : 'Login gagal. Respon tidak terstruktur. Status: ${response.statusCode}';
      throw Exception(errorMessage);
      
    } on DioException catch (e) {
      String errorMessage = 'Terjadi kesalahan jaringan. Coba lagi.';

      if (e.response != null) {
        final statusCode = e.response!.statusCode;
        if (statusCode == 401 || statusCode == 403) {
          errorMessage = 'Email atau password salah.';
        } else if (statusCode! >= 500) {
          errorMessage = 'Server sedang gangguan.';
        } else if (e.response!.data is Map) {
          errorMessage = e.response!.data['message']?.toString() ?? errorMessage;
        }
      } else if (e.type == DioExceptionType.connectionTimeout) {
        errorMessage = 'Koneksi timeout.';
      } else if (e.type == DioExceptionType.connectionError) {
        errorMessage = 'Tidak ada koneksi internet.';
      }

      throw Exception(errorMessage);
    } catch (e) {
      debugPrint ('Unexpected Error in login: ${e.runtimeType} -> $e'); 
      if (e is Exception) rethrow; 
      throw Exception('Terjadi kesalahan tidak terduga: ${e.runtimeType}.'); 
    }
  }

  /// ---------------------------
  /// 3. GET USER PROFILE 
  /// ---------------------------
  Future<UserModel?> getProfile() async {
    try {
      final response = await ApiClient.dio.get('/user/profile');

      debugPrint("📩 RESPONSE PROFILE Status: ${response.statusCode}");

      if (response.statusCode == 200 && response.data is Map) {
        var data = response.data['data'];

        if (data == null) {
          data = response.data;
        }

        if (data is Map && data.containsKey('user')) {
           data = data['user'];
        }

        if (data is! Map<String, dynamic>) {
           throw Exception("Format data profile tidak valid.");
        }

        // Perbarui cache lokal jika berhasil ambil dari API
        await _saveUserToLocal(data);
        return UserModel.fromJson(data);
      }

      throw Exception("Gagal mengambil profile. Status: ${response.statusCode}");
    } on DioException catch (e) {
      debugPrint("❌ ERROR GET PROFILE DIO: ${e.response?.statusCode}");

      if (e.response?.statusCode == 401) {
        throw Exception("Sesi habis (Unauthorized).");
      }
      
      // Jika API 404 atau Error Koneksi, gunakan CACHE LOKAL
      if (e.response?.statusCode == 404 || e.type == DioExceptionType.connectionError) {
         final cachedUser = await _getUserFromLocal();
         if (cachedUser != null) {
            debugPrint("⚠️ API Error (${e.response?.statusCode ?? 'Connection'}), menggunakan data user dari cache lokal.");
            return cachedUser;
         }

         if (e.response?.statusCode == 404) {
            throw Exception("Endpoint '/user/profile' belum ditemukan di Backend.");
         }
      }

      throw Exception(e.response?.data?['message'] ?? "Gagal memproses permintaan profile.");
    } catch (e) {
      debugPrint("❌ ERROR GET PROFILE GENERAL: $e");
      
      // Coba fallback terakhir ke cache jika error unexpected
      final cachedUser = await _getUserFromLocal();
      if (cachedUser != null) {
         return cachedUser;
      }
      
      throw Exception("Kesalahan tidak terduga: $e");
    }
  }

  /// ---------------------------
  /// 4. UPDATE PROFILE USER (BARU)
  /// ---------------------------
  Future<UserModel> updateProfile({
    required String name,        // BARU: Tambah parameter Nama
    required String email,       // BARU: Tambah parameter Email
    required String phoneNumber,
    required String address,
    File? profilePicture,
  }) async {
    try {
      debugPrint("🚀 Memulai Update Profile (Full Data)...");

      // 1. Siapkan data map (Masukkan semua data di sini)
      Map<String, dynamic> dataMap = {
        'name': name,            // Kirim Nama
        'email': email,          // Kirim Email
        'phone_number': phoneNumber,
        'address': address,
      };

      // 2. Tambahkan Gambar (Multipart)
      if (profilePicture != null) {
        String fileName = profilePicture.path.split('/').last;
        // Kompresi atau resize sebaiknya dilakukan di UI sebelum dikirim ke sini
        dataMap['profile_picture'] = await MultipartFile.fromFile(
          profilePicture.path,
          filename: fileName,
        );
      }

      // 3. Bungkus FormData
      FormData formData = FormData.fromMap(dataMap);

      // 4. Kirim Request
      final response = await ApiClient.dio.post(
        '/user/profile/update',
        data: formData,
      );

      // 5. Cek Sukses
      if (response.statusCode == 200) {
        final responseData = response.data;
        if (responseData['success'] == true && responseData['data'] != null) {
          final userData = responseData['data'];
          await _saveUserToLocal(userData);
          return UserModel.fromJson(userData);
        } else {
          throw Exception(responseData['message'] ?? 'Gagal memperbarui profil.');
        }
      }
      
      throw Exception('Gagal update profile. Status: ${response.statusCode}');

    } on DioException catch (e) {
      // LOG ERROR LENGKAP
      debugPrint("🔴 ERROR STATUS: ${e.response?.statusCode}");
      debugPrint("🔴 ERROR BODY: ${e.response?.data}");

      String errorMessage = 'Terjadi kesalahan pada server.';

      if (e.response != null) {
        final data = e.response?.data;
        if (data is Map<String, dynamic>) {
          // Cek Error Validasi (422)
          if (e.response?.statusCode == 422 && data['errors'] != null) {
            final errors = data['errors'] as Map<String, dynamic>;
            if (errors.isNotEmpty) {
              final firstFieldErrors = errors.values.first as List;
              if (firstFieldErrors.isNotEmpty) {
                errorMessage = firstFieldErrors.first.toString();
              }
            } else {
              errorMessage = data['message'] ?? "Validasi data gagal.";
            }
          } else if (data['message'] != null) {
            errorMessage = data['message'];
          }
        }
      } else if (e.type == DioExceptionType.connectionTimeout) {
        errorMessage = 'Koneksi timeout. Cek internet Anda.';
      }

      throw Exception(errorMessage);
    } catch (e) {
      debugPrint("❌ Error Update Profile General: $e");
      rethrow;
    }
  }

  /// ---------------------------
  /// 5. LOGOUT USER
  /// ---------------------------
  Future<void> logout() async {
    try {
      await ApiClient.dio.post('/logout');
    } catch (_) {
      // Abaikan error logout
    } finally {
      await ApiClient.deleteToken();
      // Hapus cache user saat logout
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_userCacheKey);
    }
  }

  /// ---------------------------
  /// 6. KIRIM ULANG KODE OTP
  /// ---------------------------
  Future<void> resendOTP(String email) async {
    try {
      debugPrint('Mengirim ulang OTP ke email: $email');

      final prefs = await SharedPreferences.getInstance();
      final tempToken = prefs.getString('temp_token');

      if (tempToken == null) {
        throw Exception('Sesi habis. Silakan registrasi ulang.');
      }

      final response = await ApiClient.dio.post(
        '/sendToken', 
        data: {'email': email},
        options: Options(
          headers: {
            'Authorization': 'Bearer $tempToken', 
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        ),
      );
      
      dynamic responseData = response.data;
      if (responseData is String) {
        try {
          responseData = jsonDecode(responseData);
        } catch (e) {
          responseData = {'message': responseData};
        }
      }

      debugPrint('Response resend OTP: $responseData');

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (responseData['data'] != null && responseData['data']['token'] != null) {
           await prefs.setString('temp_token', responseData['data']['token']);
        }
        return;
      }

      throw Exception(responseData['message'] ?? 'Gagal mengirim ulang OTP.');

    } on DioException catch (e) {
      String message = 'Terjadi kesalahan jaringan.';
      if (e.response != null) {
        dynamic errData = e.response!.data;
        if (errData is Map) {
          message = errData['message']?.toString() ?? message;
        }
      }
      debugPrint('❌ Resend OTP Error: $message');
      throw Exception(message);
    } catch (e) {
      throw Exception('Kesalahan tidak terduga: $e');
    }
  }

  /// ---------------------------
  /// 7. VERIFIKASI EMAIL
  /// ---------------------------
  Future<void> verifyEmail(String otp) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? tempToken = prefs.getString('temp_token'); 

      if (tempToken == null) {
        throw Exception('Sesi verifikasi habis. Silakan registrasi ulang.');
      }

      final response = await ApiClient.dio.post(
        '/verify/email',
        data: {'otp': otp},
        options: Options(
          headers: {
            'Authorization': 'Bearer $tempToken', 
            'Accept': 'application/json',
          },
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        await prefs.remove('temp_token'); 
        return;
      }

      throw Exception(response.data['message'] ?? 'Verifikasi email gagal.');
      
    } on DioException catch (e) {
      String message = 'Terjadi kesalahan jaringan.';
      if (e.response != null && e.response!.data is Map) {
        message = e.response!.data['message']?.toString() ?? message;
      }
      throw Exception(message);
    } catch (e) {
      throw Exception('Kesalahan: $e');
    }
  }
}